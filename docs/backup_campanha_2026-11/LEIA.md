# Backup da campanha antes da T-380 (2026-11-13)

Cópia de segurança feita ANTES de renomear os chefes e montar as 12 fases.

- `game_data/`: `game/data/campaign`, `stages`, `characters`, `rivals` (inclui a alteração não commitada do Marco em
  `rivals/boss_punk/rival.tres`: nome "Reika Nakamura"), os textos `i18n/pt-BR.json` e `en.json` e o
  `project.godot` com a alteração não commitada (`project.godot.uncommitted`).
- `tools/`: as fontes da campanha antiga (`campaign_story_t369.py`, `gen_t313_campaign.py`, `gen_t370_data.py`,
  `gen_t369_rivals.py`, `musicas.csv`).
- `UNCOMMITTED_DIFF.txt`: o diff das duas alterações não commitadas.
- Os perfis (saves) do PC ficam só na cópia em `user://backups/campanha_t380_2026-11-13/profiles/`
  (`%APPDATA%\Godot\app_userdata\Kaido Bakuso\backups\...`), não no Git.

Para voltar: copie as pastas de `game_data/` por cima de `game/data/` e rode `godot --headless --path game --import`.
