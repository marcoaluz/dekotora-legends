-- T-456 (2026-11-17): decisão 3 do Marco (docs/DECISOES.md, T-456): o caminhão inicial é escolhido entre o
-- baú pequeno ("leve") e o baú médio ("base"), os dois grátis. O esquema da T-441 só aceitava "leve" em
-- srv_complete_onboarding (onboarding.defaults.start_bodies). Sem esta mudança, quem escolher o baú médio no
-- cadastro recebe "O servidor ainda não aceita este caminhão inicial" ao entrar num servidor com conta.
--
-- Como aplicar: Supabase > SQL Editor > New query > colar este arquivo > Run. O certo é "Success. No rows returned"
-- (ou "UPDATE 1"). Pode rodar de novo sem problema. Só mexe nesta linha da configuração.

begin;

update public.game_config
   set value = jsonb_set(value, '{start_bodies}', '["leve", "base"]'::jsonb),
       description = 'Primeira abertura: caminhão inicial = baú pequeno (leve) ou baú médio (base), os dois grátis (T-456); 5 cabines grátis + americana (paga).',
       updated_at = now()
 where key = 'onboarding.defaults';

commit;

-- Conferir (deve mostrar ["leve", "base"]):
-- select value -> 'start_bodies' from public.game_config where key = 'onboarding.defaults';
