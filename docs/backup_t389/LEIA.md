# Backup antes da T-389 (2026-11-13)

Cópia de segurança feita ANTES de tirar da loja as peças clássicas com substituta (decisão 1 do Marco, opção a).

- `game_data/parts/`: os 11 `.tres` das clássicas que saíram da loja (eles continuam no jogo, só ficaram fora da loja) e o
  `fb_basic.tres` como era (modelo clássico `fb_standard_chrome`, variante `steel`).
- `scripts/`: `retired_parts.gd` e `game_state.gd` como eram.
- Os perfis (saves) do PC ficam só na cópia em `user://backups/t389_2026-11-13/`
  (`%APPDATA%\Godot\app_userdata\Kaido Bakuso\backups\t389_2026-11-13\`: `profile.json`, `demo_profile.json`,
  `profiles/*.json` e `creator/sandbox_profile.json`), não no Git.
- Além disso, o jogo grava sozinho uma cópia de cada perfil que precisar migrar, ANTES de trocar as peças:
  `user://backups/t389/<arquivo>_<data e hora>.json` (perfil do PC, e no servidor um por jogador).

Para voltar: copie `game_data/parts/*.tres` por cima de `game/data/parts/`, `scripts/retired_parts.gd` por cima de
`game/scripts/data/retired_parts.gd` (e tire a chamada `LegacyParts` do `game_state.gd`); para o save, copie o
`profile.json` do backup por cima de `%APPDATA%\Godot\app_userdata\Kaido Bakuso\profile.json` com o jogo fechado.
Depois rode `godot --headless --path game --import`.
