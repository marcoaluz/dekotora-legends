-- =====================================================================================
-- T-542 (2026-12-01): APAGA DE VERDADE as contas cujo pedido de exclusão passou de 7 dias.
--
-- Por quê: o botão "Excluir conta" do jogo chama request_account_deletion('app') (supabase_schema.sql, seção 4),
-- que só REGISTRA o pedido. Faltava quem apagasse depois do prazo (auditoria T-568, seção 3). Esta migração cria:
--   1. private.purge_deleted_accounts(): pega os pedidos 'pending' com o prazo vencido, marca cada um como feito
--      (public.srv_mark_deletion_done) e apaga o usuário de auth.users. O apagamento leva junto, em cascata:
--      player_profiles, player_saves, entitlements, gem_ledger e as identidades/sessões do Supabase Auth.
--      Ficam SEM DONO (user_id vira NULL): purchases (lei fiscal), account_deletion_requests (prova do pedido) e
--      audit_log (sem dado pessoal). Um erro numa conta não trava as outras (fica no audit_log e tenta de novo).
--   2. private.accounts_due_for_deletion(): só LÊ (para conferir antes, ou no roteiro manual).
--   3. Se a extensão pg_cron estiver ligada: o agendamento DE HORA EM HORA (minuto 17) e uma limpeza semanal do
--      histórico do cron. Sem pg_cron, as funções são criadas do mesmo jeito e o arquivo avisa (NOTICE);
--      use então o roteiro manual docs/conta/roteiro_exclusao_manual.sql.
--
-- Por que de hora em hora (e não 1 vez por dia): a política promete "apagada em até 7 dias". Com uma rodada por dia,
-- um pedido feito às 10h seria apagado só no dia seguinte ao 7º (até 7 dias e 23 horas). De hora em hora, com a
-- margem de 1 hora abaixo, a conta sai entre 6 dias e 23 horas e 7 dias depois do pedido. A consulta usa o índice
-- adr_pending_idx (só pedidos pendentes): custo desprezível. Para 1 vez por dia, troque '17 * * * *' por '17 6 * * *'
-- (06:17 UTC = 03:17 em Brasília) e a margem de '1 hour' por '1 day'.
--
-- COMO APLICAR (passo a passo em docs/conta/README.md, seção "Exclusão automática"):
--   1. Painel do Supabase > Integrations > Cron > Enable (liga a extensão pg_cron).
--   2. SQL Editor > New query > colar ESTE ARQUIVO INTEIRO > Run.
--   3. O resultado final deve listar o job 'apagar-contas-7-dias' com active = true.
-- Pode rodar de novo: "create or replace" e cron.schedule com o mesmo nome atualiza o job (não duplica).
-- Roda numa transação: se der erro, nada fica pela metade.
-- =====================================================================================

begin;

-- Pedidos com o prazo vencido (só leitura). p_margin: quanto antes do fim do prazo a rotina já pode apagar.
create or replace function private.accounts_due_for_deletion(p_margin interval default interval '1 hour')
returns table (request_id bigint, user_id uuid, via text, requested_at timestamptz, delete_after timestamptz)
language sql
stable
set search_path = ''
as $$
  select r.request_id, r.user_id, r.via, r.requested_at,
         r.requested_at + make_interval(days => coalesce(
           (private.config('account.deletion', '{}'::jsonb) ->> 'grace_days')::int, 7)) as delete_after
    from public.account_deletion_requests r
   where r.status = 'pending'
     and r.requested_at + make_interval(days => coalesce(
           (private.config('account.deletion', '{}'::jsonb) ->> 'grace_days')::int, 7)) <= now() + p_margin
   order by r.requested_at
$$;

-- Apaga as contas vencidas. Devolve {"ok": true, "deleted": n, "already_gone": n, "failed": n}.
-- p_limit: no máximo tantas por rodada (a próxima rodada continua). Só o dono do banco (postgres / o job do cron)
-- e o service_role executam; o jogo (anon/authenticated) não enxerga o schema private.
create or replace function private.purge_deleted_accounts(p_limit integer default 200,
                                                          p_margin interval default interval '1 hour')
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  r          record;
  v_deleted  integer := 0;
  v_gone     integer := 0;
  v_failed   integer := 0;
  v_state    text;
begin
  for r in
    select d.request_id, d.user_id
      from private.accounts_due_for_deletion(p_margin) d
     limit greatest(p_limit, 0)
  loop
    begin
      -- 1) marca o pedido como feito ENQUANTO o user_id ainda está lá (a cascata vai zerá-lo em seguida)
      perform public.srv_mark_deletion_done(r.request_id,
        case when r.user_id is null then 'rotina T-542: usuario ja nao existia'
             else 'rotina T-542: apagado depois do prazo' end);
      if r.user_id is null then
        v_gone := v_gone + 1;
      else
        -- 2) apaga do Supabase Auth: cascata em player_profiles e em tudo que depende dele
        delete from auth.users u where u.id = r.user_id;
        if found then
          v_deleted := v_deleted + 1;
        else
          v_gone := v_gone + 1;
        end if;
      end if;
    exception when others then
      -- desfaz só esta conta (o pedido volta a 'pending' e a próxima rodada tenta de novo) e registra o código do erro
      get stacked diagnostics v_state = returned_sqlstate;
      v_failed := v_failed + 1;
      perform private.audit(null, 'server', 'account.delete_failed',
                            jsonb_build_object('request_id', r.request_id, 'sqlstate', v_state));
    end;
  end loop;
  if v_deleted + v_gone + v_failed > 0 then
    perform private.audit(null, 'server', 'account.purge_run',
                          jsonb_build_object('deleted', v_deleted, 'already_gone', v_gone, 'failed', v_failed));
  end if;
  return jsonb_build_object('ok', true, 'deleted', v_deleted, 'already_gone', v_gone, 'failed', v_failed);
end
$$;

comment on function private.purge_deleted_accounts(integer, interval) is
  'T-542: apaga de auth.users as contas com pedido de exclusão pendente há mais de account.deletion.grace_days (7).';

revoke all on function private.accounts_due_for_deletion(interval) from public, anon, authenticated;
revoke all on function private.purge_deleted_accounts(integer, interval) from public, anon, authenticated;
grant execute on function private.accounts_due_for_deletion(interval) to service_role;
grant execute on function private.purge_deleted_accounts(integer, interval) to service_role;

-- Agendamento (só se a extensão pg_cron estiver ligada no painel: Integrations > Cron).
do $cron$
begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    perform cron.schedule('apagar-contas-7-dias', '17 * * * *',
                          $job$select private.purge_deleted_accounts()$job$);
    -- O histórico de execuções (cron.job_run_details) não se apaga sozinho: limpa o que tem mais de 30 dias.
    perform cron.schedule('limpar-historico-cron', '40 6 * * 0',
                          $job$delete from cron.job_run_details where end_time < now() - interval '30 days'$job$);
    raise notice 'T-542: rotina agendada (apagar-contas-7-dias, de hora em hora).';
  else
    raise notice 'T-542: pg_cron DESLIGADO. As funções foram criadas, mas NADA foi agendado. Ligue em Integrations > Cron e rode este arquivo de novo, ou use docs/conta/roteiro_exclusao_manual.sql.';
  end if;
end
$cron$;

commit;

-- Conferir (rode depois; o certo é 1 linha com active = true e schedule = '17 * * * *'):
-- select jobid, jobname, schedule, active from cron.job where jobname = 'apagar-contas-7-dias';
-- Últimas execuções (status 'succeeded'):
-- select status, return_message, start_time from cron.job_run_details
--  where jobid = (select jobid from cron.job where jobname = 'apagar-contas-7-dias') order by start_time desc limit 5;
-- Desligar a rotina (só se precisar): select cron.unschedule('apagar-contas-7-dias');
