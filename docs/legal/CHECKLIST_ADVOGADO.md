# Para o advogado: o que conferir (T-535, 2026-11-30)

Contexto: jogo independente de corrida, 13+, Android (Google Play) e Windows, desenvolvedor pessoa física no Brasil,
online por código sem chat, login opcional (Google ou convidado, via Supabase). Compras e assinatura VIP **desligadas**.
Nada foi publicado com validade: as páginas levam a faixa "MINUTA". Minutas escritas pelo assistente de IA do projeto,
que **não é advogado**.

## 1. Documentos a revisar

| Documento | Português | Inglês |
| --- | --- | --- |
| Termos de Uso (com regras da comunidade, saúde e versão de teste) | `pt/termos.md` | `en/termos.md` |
| Política de Privacidade | `pt/privacidade.md` | `en/privacidade.md` |
| Compras, reembolso, gemas, Passe e VIP | `pt/compras.md` | `en/compras.md` |
| Autorização do responsável (13 a 17) | `pt/responsavel.md` | `en/responsavel.md` |
| Excluir conta e dados | `pt/excluir-conta.md` | `en/excluir-conta.md` |
| Créditos e licenças | gerado por `tools/build_legal_pages.py` | (a mesma página) |
| Mapa de dados (registro das operações) | `MAPA_DE_DADOS.md` | — |
| Plano de incidentes | `INCIDENTES.md` | — |

## 2. Perguntas

**Idade e menores**
1. Data digitada basta como aferição de idade para um jogo 13+ com loja (ECA Digital arts. 9º a 15)?
2. Bloquear menores de 13 é correto, ou o jogo é de "acesso provável" por crianças?
3. Autorização por **PIN no aparelho** (no jogo desde a T-541; o e-mail continua como alternativa) prova o consentimento (LGPD art. 14)?
4. O art. 24 do ECA Digital se aplica? Online desligado por padrão para 13 a 17 é suficiente (art. 21)? O art. 16 da
   Lei 14.852/2024 pede o quê num online sem chat?

**Consumidor e comércio**

5. Arrependimento de 7 dias em item digital e gema (CDC art. 49): a redação de `compras.md` §2 está correta?
6. Decreto 7.962/2013: quais dados do fornecedor publicar sendo pessoa física? Vale abrir empresa (e ter endereço comercial)?
7. Cláusulas de encerramento (90 dias), mudança do jogo, limitação de responsabilidade e suspensão de conta.
8. Caminhão acima do limite de vagas bloqueado ao cancelar o VIP: é abusivo?

**Privacidade**

9. Bases legais e prazos. **Propostas a confirmar:** registros de acesso 6 meses (Marco Civil art. 15; o rascunho
   anterior dizia 30 dias), suporte e denúncias 2 anos, registros fiscais 5 anos. Precisa de encarregado?
10. Transferência internacional (Supabase, Google, Vercel, GitHub): o texto basta (Resolução CD/ANPD 19/2024)?
11. Tráfego do online sem criptografia: publicar assim com aviso, ou criptografar antes?

**Google Play e outros países**

12. Declaração de comerciante (prazo 01/02/2027) e exposição de telefone e endereço.
13. Em quais países publicar? Europa e Reino Unido pedem representante (GDPR art. 27), regras de consumo e desistência
    de conteúdo digital. Japão: lei de transações comerciais específicas e os formulários do Google.
14. Classificação etária com **personagem fumando** e as falas: aceitar a nota que sair ou tirar o cigarro?

**Propriedade intelectual** (provas que o desenvolvedor deve guardar)

15. Modelos 3D de bancos (`game/assets/LICENCAS.md`): vários **sem nome do autor** e com licença "confirmada pelo
    desenvolvedor". Reunir recibos e páginas de licença; avaliar os de risco (ex.: pacote "viatura NYPD", ônibus sem
    licença no arquivo, personagem "Homem" com esqueleto Mixamo).
16. Veículos baseados em modelos reais (Kenworth, International, JAC, Opel, Ford, Suzuki, Toyota, CAF) com logotipos
    apagados: risco de marca ou desenho industrial?
17. Músicas (Suno), vozes (ElevenLabs), retratos e peças (Meshy): conferir os termos de uso comercial da época de cada
    geração; direitos autorais sobre conteúdo gerado por IA.
18. Nome "Chrome Dynasty" e logo: busca de anterioridade e registro (INPI classes 9 e 41; outros países).
19. Pinturas "do chefe Takeshi Mori" e murais fornecidos pelo desenvolvedor: origem da arte.
20. Site e trailer: só imagens do jogo; confirmar música no trailer.

**Fiscal (contador)**

21. Tributação do que o Google paga e das vendas no PC: pessoa física ou empresa (o MEI provavelmente não cobre
    desenvolvimento de jogos).
22. Vendas no PC (`docs/PUBLICACAO_E_PAGAMENTOS.md`): provedor como processador (Mercado Pago) ou revendedor oficial
    (Xsolla), o que muda nos textos, nota fiscal e reembolso.
23. Antes de ligar o bate-papo e as guildas: regras, guarda de registros, 13 a 17 anos (`docs/ONLINE_PLANO.md`).

## 3. Promessas que ainda precisam de código no jogo

Antes de publicar na loja (os textos só prometem o que existe hoje; estes itens são exigência):
- links de Termos e Privacidade no jogo e **aceite** antes de escolher o nome;
- **excluir conta** dentro do jogo (feito na T-542; falta aplicar a rotina de 7 dias no Supabase);
- **denunciar e bloquear** jogador dentro do jogo;
- tela de idade, bloqueio de menor de 13 e autorização/painel do responsável;
- aviso de luzes piscantes na 1ª abertura;
- créditos e licenças dentro do jogo (feito na T-542);
- antes de vender: Google Play Billing, restaurar compras, tela do VIP com preço, renovação e botão de cancelar.

## 3.1 O que passou a existir com a T-542 (2026-12-01) e entrou nas minutas

Mudanças em `pt/excluir-conta.md`, `en/excluir-conta.md`, `pt/privacidade.md` e `en/privacidade.md` (o resto do texto
aprovado não mudou). Conferir:
- **Botão no jogo**: Opções > Conta > Excluir conta (tampa de segurança + aviso). Novo trecho "No jogo" na página de exclusão.
- **Prazo do pedido feito no jogo**: apagado **automaticamente 7 dias depois do pedido** (rotina no banco, de hora em hora).
  O pedido por e-mail continua "em até 7 dias depois da confirmação". Dá para desistir dentro do prazo (no jogo; quem
  entrou com o Google entra de novo para desistir). **Convidado** que sai da conta depois do pedido não consegue mais
  desistir (a conta convidado não tem senha nem e-mail): o jogo avisa antes e oferece "Desistir" na hora.
- **Código de amigo** à vista em Opções > Conta, para o convidado citar num pedido por e-mail.
- **O registro do pedido** (data, origem, "feito") fica guardado **sem ligação com a pessoa**, como prova do atendimento
  (novo em "O que pode ficar" e na tabela de prazos). Prazo: sem limite hoje. **Pergunta**: precisa de prazo?
- **O registro de idade do aparelho NÃO é apagado** ao excluir a conta (senão um menor bloqueado voltaria à tela de idade só
  excluindo a conta). Sai ao desinstalar. Escrito na página de exclusão e na tabela de prazos. **Pergunta**: está certo?
- **Progresso do aparelho**: ao excluir a conta, o jogador escolhe se apaga também (padrão: não apaga).
- **Créditos e licenças dentro do jogo** (Opções > Conta > Idade e termos > Créditos e licenças), com os mesmos textos de
  `creditos.html` e do `THIRD_PARTY_NOTICES.txt`.
- **Perfis do servidor de corrida** (modo sem conta): apagados por código pelo desenvolvedor (`server/README.md`, seção 6).
- Sugestão não aplicada (pede mudança de texto aprovado): em "Dados no seu aparelho", dizer que "Apagar perfil" apaga o
  progresso e que, para apagar tudo, é preciso desinstalar (auditoria T-568, D9).

## 4. Regras anteriores e fontes

Regras de menores decididas pelo desenvolvedor e leitura das leis: `docs/TERMOS_LEGAIS.md` (seções 2, 3 e 8).
Políticas do Google de 29/10/2026: `docs/POLITICAS_PLAY_2026-10.md`.
