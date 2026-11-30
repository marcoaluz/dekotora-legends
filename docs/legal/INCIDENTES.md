# Plano de resposta a incidentes de dados (T-535, 2026-11-30)

Interno. Proposta para o advogado conferir (LGPD art. 48 e Resolução CD/ANPD 15/2024: comunicar incidente com risco ou
dano relevante à ANPD e aos titulares em **3 dias úteis**; agentes de pequeno porte têm prazo em dobro. Conferir o texto
atual antes de usar).

Incidente: chave secreta vazada, banco acessado por quem não devia, servidor invadido, conta de desenvolvedor tomada,
dados publicados por engano.

1. **Conter (na hora):** trocar a chave secreta e as senhas no Supabase; desligar o servidor do online; revogar tokens
   do GitHub; tirar do ar o arquivo ou página afetada.
2. **Anotar:** quando, como foi descoberto, quais dados, quantas pessoas, o que foi feito (guardar por 5 anos).
3. **Avaliar o risco** (há e-mail? menores? dados de compra?) e falar com o advogado no mesmo dia.
4. **Comunicar**, se houver risco relevante: ANPD pelo formulário do gov.br e jogadores por e-mail e aviso no jogo/site:
   o que houve, quais dados, riscos, o que foi feito, o que a pessoa pode fazer, contato.
5. **Corrigir a causa** e registrar a decisão em `docs/DECISOES.md`.

Prevenção: verificação em duas etapas no Google, GitHub, Supabase, Vercel e hospedagem; chave secreta só no servidor,
nunca no jogo nem no Git (`.chaves.env`); repositório privado; cópia de segurança do banco.
