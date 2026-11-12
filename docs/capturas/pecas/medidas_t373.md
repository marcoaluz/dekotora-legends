# Medidas da auditoria das peças (T-373, gerado)

Gerado por `python -I tools/report_t373.py` a partir de `medidas_t373.json` (`godot --headless --path game -s res://tools_dev/audit_parts_t373.gd`). Não edite à mão.

## Resumo da matriz (cada peça sozinha em cada cabine; vale o PIOR caso entre as cabines)

| Situação | Peças |
| --- | --- |
| ok | 5 |
| encosta | 181 |
| enterrada_leve | 45 |
| enterrada_grave | 14 |
| cruza | 6 |
| solta | 21 |
| nao_montou | 0 |
| sem_malha | 0 |
| nao_cabe | 0 |

Combinações cabine × peça: cruza 43, encosta 1275, enterrada_grave 58, enterrada_leve 95, nao_cabe 45, ok 307, solta 81

## Por encaixe (peças pelo pior caso)

| Encaixe | Peças | ok | encosta | enterrada leve | enterrada grave | cruza | solta | não montou |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| andon | 17 | 0 | 4 | 13 | 0 | 0 | 0 | 0 |
| aux_lights | 5 | 0 | 1 | 4 | 0 | 0 | 0 | 0 |
| box_light_l | 4 | 0 | 0 | 4 | 0 | 0 | 0 | 0 |
| box_light_r | 4 | 0 | 0 | 4 | 0 | 0 | 0 | 0 |
| box_light_rear | 4 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |
| box_light_top | 4 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |
| cargo_sign | 5 | 5 | 0 | 0 | 0 | 0 | 0 | 0 |
| dump_cover | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 0 |
| exhaust_stacks | 4 | 0 | 0 | 3 | 1 | 0 | 0 | 0 |
| fenders | 5 | 0 | 0 | 5 | 0 | 0 | 0 | 0 |
| front_bumper | 18 | 0 | 5 | 0 | 2 | 0 | 11 | 0 |
| front_lip | 5 | 0 | 5 | 0 | 0 | 0 | 0 | 0 |
| front_trim | 3 | 0 | 3 | 0 | 0 | 0 | 0 | 0 |
| gate_l | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| gate_r | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| gate_rear | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| grille | 8 | 0 | 2 | 3 | 3 | 0 | 0 | 0 |
| horn | 3 | 0 | 0 | 0 | 0 | 0 | 3 | 0 |
| hubcaps | 9 | 0 | 3 | 1 | 1 | 4 | 0 | 0 |
| interior | 3 | 0 | 3 | 0 | 0 | 0 | 0 | 0 |
| ladder | 3 | 0 | 3 | 0 | 0 | 0 | 0 | 0 |
| mirror_stay | 6 | 0 | 6 | 0 | 0 | 0 | 0 | 0 |
| mural | 32 | 0 | 32 | 0 | 0 | 0 | 0 | 0 |
| plate | 4 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |
| plate_front | 4 | 0 | 4 | 0 | 0 | 0 | 0 | 0 |
| rear_bumper | 13 | 0 | 11 | 0 | 0 | 2 | 0 | 0 |
| rear_paint | 42 | 0 | 42 | 0 | 0 | 0 | 0 | 0 |
| rocket | 7 | 0 | 7 | 0 | 0 | 0 | 0 | 0 |
| roof_box | 4 | 0 | 0 | 4 | 0 | 0 | 0 | 0 |
| roof_paint | 14 | 0 | 14 | 0 | 0 | 0 | 0 | 0 |
| side_skirts | 11 | 0 | 7 | 0 | 3 | 0 | 1 | 0 |
| steps | 5 | 0 | 0 | 2 | 3 | 0 | 0 | 0 |
| underglow | 5 | 0 | 0 | 0 | 1 | 0 | 4 | 0 |
| visor | 17 | 0 | 14 | 1 | 0 | 0 | 2 | 0 |

## Peças com problema × cabine

Célula = situação na cabine (prof. = quanto entra em m; folga = distância até a lataria em m). `—` = não cabe nessa cabine (regra da loja).

| Peça | Encaixe | chata | jac | curta | americana | flat_wide | flat_quad | canter |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `deck_art_band` | andon | encosta | encosta | encosta | leve 0.039 | encosta | encosta | encosta |
| `deck_cap_trio` | andon | encosta | encosta | encosta | leve 0.030 | encosta | encosta | encosta |
| `deck_cyan_frame` | andon | encosta | encosta | encosta | leve 0.040 | encosta | encosta | encosta |
| `deck_eyebrow` | andon | encosta | encosta | encosta | leve 0.038 | encosta | encosta | encosta |
| `deck_kanji_rail` | andon | encosta | encosta | encosta | leve 0.030 | encosta | encosta | encosta |
| `deck_lace` | andon | encosta | encosta | encosta | leve 0.037 | encosta | encosta | encosta |
| `deck_led_box` | andon | encosta | encosta | encosta | leve 0.039 | encosta | encosta | encosta |
| `deck_led_columns` | andon | encosta | encosta | encosta | leve 0.044 | encosta | encosta | encosta |
| `deck_led_cyan` | andon | encosta | encosta | encosta | leve 0.039 | encosta | encosta | encosta |
| `deck_led_panel` | andon | encosta | encosta | encosta | leve 0.039 | encosta | encosta | encosta |
| `deck_painted_wings` | andon | encosta | encosta | encosta | leve 0.038 | encosta | encosta | encosta |
| `deck_pillars` | andon | encosta | encosta | encosta | leve 0.047 | encosta | encosta | encosta |
| `deck_triple_sign` | andon | encosta | encosta | encosta | leve 0.038 | encosta | encosta | encosta |
| `aux_cannon` | aux_lights | leve 0.020 | leve 0.026 | encosta | encosta | encosta | encosta | leve 0.024 |
| `aux_led_bar` | aux_lights | encosta | leve 0.025 | encosta | encosta | encosta | encosta | encosta |
| `aux_round_lamps_pair` | aux_lights | leve 0.020 | leve 0.025 | encosta | encosta | encosta | encosta | leve 0.021 |
| `aux_square_pair` | aux_lights | leve 0.020 | leve 0.025 | encosta | encosta | encosta | encosta | leve 0.021 |
| `boxlight_block_l` | box_light_l | encosta | encosta | encosta | encosta | encosta | encosta | leve 0.021 |
| `boxlight_bulb_l` | box_light_l | encosta | encosta | encosta | encosta | encosta | encosta | leve 0.021 |
| `boxlight_dash_l` | box_light_l | encosta | encosta | encosta | encosta | encosta | encosta | leve 0.021 |
| `boxlight_neon_l` | box_light_l | encosta | encosta | encosta | encosta | encosta | encosta | leve 0.021 |
| `boxlight_block_r` | box_light_r | encosta | encosta | encosta | encosta | encosta | encosta | leve 0.021 |
| `boxlight_bulb_r` | box_light_r | encosta | encosta | encosta | encosta | encosta | encosta | leve 0.021 |
| `boxlight_dash_r` | box_light_r | encosta | encosta | encosta | encosta | encosta | encosta | leve 0.021 |
| `boxlight_neon_r` | box_light_r | encosta | encosta | encosta | encosta | encosta | encosta | leve 0.021 |
| `dump_tarp_roll` | dump_cover | encosta | leve 0.028 | leve 0.028 | encosta | encosta | encosta | — |
| `kw_exhaust_stacks` | exhaust_stacks | **GRAVE** 0.058 | leve 0.032 | cruza 17 | **GRAVE** 0.058 | **GRAVE** 0.058 | **GRAVE** 0.058 | solta 0.155 |
| `stack_j_amber` | exhaust_stacks | leve 0.046 | leve 0.040 | solta 0.302 | leve 0.046 | leve 0.046 | leve 0.046 | solta 0.226 |
| `stack_neon_twin` | exhaust_stacks | leve 0.047 | leve 0.040 | solta 0.276 | leve 0.047 | leve 0.047 | leve 0.047 | solta 0.232 |
| `stack_side_triple` | exhaust_stacks | leve 0.033 | leve 0.033 | solta 0.029 | leve 0.033 | leve 0.033 | leve 0.033 | solta 0.236 |
| `fender_checker_led` | fenders | encosta | leve 0.029 | encosta | encosta | encosta | encosta | leve 0.024 |
| `fender_chrome_ribs` | fenders | encosta | leve 0.025 | encosta | encosta | encosta | encosta | leve 0.021 |
| `fender_extension` | fenders | encosta | leve 0.027 | encosta | encosta | encosta | encosta | leve 0.022 |
| `fender_led_dots` | fenders | encosta | leve 0.029 | encosta | encosta | encosta | encosta | leve 0.024 |
| `fender_neon_line` | fenders | encosta | leve 0.027 | encosta | encosta | encosta | encosta | leve 0.022 |
| `fb_basic` | front_bumper | **GRAVE** 0.067 | **GRAVE** 0.190 Z | **GRAVE** 0.151 Z | **GRAVE** 0.055 | **GRAVE** 0.120 Z | **GRAVE** 0.120 Z | **GRAVE** 0.144 Z |
| `fb_box_amber` | front_bumper | ok | ok | ok | ok | solta >0.04 | solta >0.04 | ok |
| `fb_box_steps` | front_bumper | ok | ok | ok | ok | solta >0.04 | solta >0.04 | ok |
| `fb_deck_checker` | front_bumper | ok | ok | ok | ok | solta >0.04 | solta >0.04 | ok |
| `fb_deck_neon` | front_bumper | ok | ok | ok | ok | solta >0.04 | solta >0.04 | ok |
| `fb_fan_amber` | front_bumper | ok | ok | ok | ok | solta >0.04 | solta >0.04 | ok |
| `fb_fan_chrome` | front_bumper | ok | ok | ok | ok | solta >0.04 | solta >0.04 | ok |
| `fb_fan_gold` | front_bumper | ok | ok | ok | ok | solta >0.04 | solta >0.04 | ok |
| `fb_fan_plate` | front_bumper | ok | ok | ok | ok | solta >0.04 | solta >0.04 | ok |
| `fb_fan_red` | front_bumper | ok | ok | ok | ok | solta 0.032 | solta 0.032 | ok |
| `fb_fan_stripe` | front_bumper | ok | ok | ok | ok | solta >0.04 | solta >0.04 | ok |
| `fb_smooth_chrome` | front_bumper | ok | ok | ok | ok | solta >0.04 | solta >0.04 | ok |
| `kw_bumper` | front_bumper | **GRAVE** 0.072 | solta >0.04 Z | solta >0.04 Z | solta >0.04 | solta >0.04 Z | solta >0.04 Z | solta >0.04 Z |
| `grille_bars_led` | grille | leve 0.021 | encosta | leve 0.024 | — | — | — | leve 0.026 |
| `grille_frame_chrome` | grille | **GRAVE** 0.056 Z | leve 0.022 Z | encosta Z | — | — | — | encosta Z |
| `grille_honey_sun` | grille | leve 0.021 | leve 0.038 | leve 0.045 | — | — | — | leve 0.026 |
| `grille_rad_chrome` | grille | — | — | — | **GRAVE** 0.148 | — | — | — |
| `grille_slats_neon` | grille | encosta | leve 0.043 | leve 0.045 | — | — | — | encosta |
| `kw_grille` | grille | — | — | — | **GRAVE** 0.067 | — | — | — |
| `horn_ship` | horn | encosta | solta 0.036 | solta 0.037 | — | ok | ok | solta >0.04 |
| `horn_triple` | horn | encosta | solta 0.036 | solta 0.036 | — | ok | ok | solta >0.04 |
| `horn_twin_long` | horn | encosta | solta 0.036 | solta 0.036 | — | ok | ok | solta >0.04 |
| `fumi_sport_rims` (*) | hubcaps | leve 0.040 | leve 0.040 | leve 0.040 | leve 0.040 | leve 0.040 | leve 0.040 | leve 0.036 |
| `hub_chrome` (*) | hubcaps | cruza 3420 | cruza 2264 | cruza 3420 | cruza 2264 | cruza 3420 | cruza 3420 | cruza 1928 |
| `hub_chrome_pink` (*) | hubcaps | cruza 3420 | cruza 2264 | cruza 3420 | cruza 2264 | cruza 3420 | cruza 3420 | cruza 1928 |
| `hub_gold` (*) | hubcaps | cruza 3420 | cruza 2264 | cruza 3420 | cruza 2264 | cruza 3420 | cruza 3420 | cruza 1928 |
| `hub_steel_cyan` (*) | hubcaps | cruza 3420 | cruza 2264 | cruza 3420 | cruza 2264 | cruza 3420 | cruza 3420 | cruza 1928 |
| `jac_steel_rims` (*) | hubcaps | **GRAVE** 0.058 | **GRAVE** 0.051 | **GRAVE** 0.058 | **GRAVE** 0.051 | **GRAVE** 0.058 | **GRAVE** 0.058 | **GRAVE** 0.056 |
| `rb_double_deck` | rear_bumper | cruza 22 | cruza 22 | cruza 22 | cruza 22 | cruza 22 | cruza 22 | encosta |
| `rb_square_row` | rear_bumper | cruza 16 | cruza 16 | cruza 16 | cruza 16 | cruza 16 | cruza 16 | encosta |
| `roofbox_chrome` | roof_box | encosta | encosta | encosta | leve 0.047 | encosta | encosta | encosta |
| `roofbox_led` | roof_box | encosta | encosta | encosta | leve 0.034 | encosta | encosta | encosta |
| `roofcyl_chrome` | roof_box | encosta | encosta | encosta | leve 0.033 | encosta | encosta | encosta |
| `roofcyl_twin_led` | roof_box | encosta | encosta | encosta | leve 0.047 | encosta | encosta | encosta |
| `side_bumper_dx` | side_skirts | **GRAVE** 0.090 | **GRAVE** 0.090 | **GRAVE** 0.090 | **GRAVE** 0.090 | **GRAVE** 0.090 | **GRAVE** 0.090 | encosta Z |
| `skirt_chrome` | side_skirts | **GRAVE** 0.068 | **GRAVE** 0.068 | **GRAVE** 0.068 | **GRAVE** 0.068 | **GRAVE** 0.068 | **GRAVE** 0.068 | leve 0.038 Z |
| `skirt_chrome_rails` | side_skirts | ok | ok | ok | ok | ok | ok | solta 0.061 |
| `skirt_light_bar` | side_skirts | **GRAVE** 0.072 | **GRAVE** 0.072 | **GRAVE** 0.072 | **GRAVE** 0.072 | **GRAVE** 0.072 | **GRAVE** 0.072 | encosta Z |
| `kw_steps` | steps | **GRAVE** 0.142 | **GRAVE** 0.096 Z | **GRAVE** 0.087 Z | **GRAVE** 0.181 Z | encosta | encosta | **GRAVE** 0.080 Z |
| `kw_steps_led` | steps | **GRAVE** 0.142 | **GRAVE** 0.096 Z | **GRAVE** 0.087 Z | **GRAVE** 0.181 Z | encosta | encosta | **GRAVE** 0.080 Z |
| `step_lit_dx` | steps | ok | ok Z | leve 0.032 Z | encosta | encosta | encosta | **GRAVE** 0.062 Z |
| `step_metal` | steps | encosta Z | leve 0.032 Z | leve 0.041 Z | ok Z | leve 0.025 Z | leve 0.025 Z | leve 0.036 Z |
| `step_metal_led` | steps | encosta Z | leve 0.032 Z | leve 0.041 Z | ok Z | leve 0.025 Z | leve 0.025 Z | leve 0.036 Z |
| `underglow_dash` | underglow | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.112 |
| `underglow_led` | underglow | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.118 |
| `underglow_neon_dx` | underglow | **GRAVE** 0.183 | **GRAVE** 0.183 | **GRAVE** 0.183 | **GRAVE** 0.183 | **GRAVE** 0.183 | **GRAVE** 0.183 | **GRAVE** 0.139 Z |
| `underglow_tube` | underglow | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.103 |
| `underglow_twin` | underglow | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.109 | solta 0.078 |
| `kw_visor` | visor | encosta | leve 0.021 | leve 0.024 | encosta | encosta | encosta | leve 0.021 |
| `visor_basic` | visor | cruza 108 | solta 0.035 | solta 0.032 | solta >0.04 | encosta | encosta | solta 0.028 |
| `visor_gold_lights` | visor | cruza 108 | solta 0.035 | solta 0.032 | solta >0.04 | encosta | encosta | solta 0.028 |

Z = toca zona protegida (ver tabela de zonas). (*) = encaixe que fica por cima/dentro de outra coisa por projeto.

## Zonas protegidas tocadas (3+ pontos da peça dentro da zona)

| Peça | Cabine | Zonas (pontos) |
| --- | --- | --- |
| `bumper_extension_lip` | chata | front_plate:103 |
| `fb_basic` | canter | headlight_l:62, headlight_r:59 |
| `fb_basic` | curta | headlight_l:62, headlight_r:59 |
| `fb_basic` | flat_quad | headlight_l:78, headlight_r:71 |
| `fb_basic` | flat_wide | headlight_l:82, headlight_r:73 |
| `fb_basic` | jac | headlight_l:46, headlight_r:46 |
| `front_trim_set` | canter | front_lamp_l:67, front_lamp_r:66 |
| `front_trim_set` | chata | front_lamp_l:142, front_lamp_r:140 |
| `front_trim_set` | curta | front_lamp_l:67, front_lamp_r:66 |
| `front_trim_set` | flat_quad | front_lamp_l:314, front_lamp_r:314 |
| `front_trim_set` | flat_wide | front_lamp_l:402, front_lamp_r:401 |
| `grille_frame_chrome` | canter | headlight_l:81, headlight_r:81, front_lamp_l:3, front_lamp_r:3 |
| `grille_frame_chrome` | chata | headlight_l:26, headlight_r:26, front_lamp_l:16, front_lamp_r:16, front_plate:18 |
| `grille_frame_chrome` | curta | headlight_l:83, headlight_r:83, front_lamp_l:3, front_lamp_r:3 |
| `grille_frame_chrome` | jac | headlight_l:114, headlight_r:114, front_lamp_l:13, front_lamp_r:13 |
| `kw_bumper` | canter | headlight_l:68, headlight_r:66 |
| `kw_bumper` | curta | headlight_l:69, headlight_r:68 |
| `kw_bumper` | flat_quad | headlight_l:117, headlight_r:104 |
| `kw_bumper` | flat_wide | headlight_l:132, headlight_r:131 |
| `kw_bumper` | jac | headlight_l:82, headlight_r:78 |
| `kw_steps` | americana | door_l:133, door_r:133 |
| `kw_steps` | canter | wheel_f_L:799, wheel_f_R:799 |
| `kw_steps` | curta | wheel_f_L:795, wheel_f_R:795 |
| `kw_steps` | jac | wheel_f_L:720, wheel_f_R:720 |
| `kw_steps_led` | americana | door_l:168, door_r:169 |
| `kw_steps_led` | canter | wheel_f_L:809, wheel_f_R:808 |
| `kw_steps_led` | curta | wheel_f_L:803, wheel_f_R:802 |
| `kw_steps_led` | jac | door_l:138, door_r:138, wheel_f_L:745, wheel_f_R:747 |
| `lip_checker_step` | chata | front_plate:161 |
| `lip_gold_bar` | chata | front_plate:230 |
| `lip_led_wing` | chata | front_plate:142 |
| `lip_neon_splitter` | chata | front_plate:103 |
| `plate_bulbs_rear` | americana | rear_plate:1346 |
| `plate_bulbs_rear` | canter | rear_lamp_l:120, rear_lamp_r:126, rear_plate:1439 |
| `plate_bulbs_rear` | chata | rear_plate:1346 |
| `plate_bulbs_rear` | curta | rear_plate:1346 |
| `plate_bulbs_rear` | flat_quad | rear_plate:1346 |
| `plate_bulbs_rear` | flat_wide | rear_plate:1346 |
| `plate_bulbs_rear` | jac | rear_plate:1346 |
| `plate_led_rear` | americana | rear_plate:944 |
| `plate_led_rear` | canter | rear_lamp_l:5, rear_lamp_r:5, rear_plate:954 |
| `plate_led_rear` | chata | rear_plate:944 |
| `plate_led_rear` | curta | rear_plate:944 |
| `plate_led_rear` | flat_quad | rear_plate:944 |
| `plate_led_rear` | flat_wide | rear_plate:944 |
| `plate_led_rear` | jac | rear_plate:944 |
| `plate_wing_rear` | americana | rear_plate:670 |
| `plate_wing_rear` | canter | rear_plate:650 |
| `plate_wing_rear` | chata | rear_plate:670 |
| `plate_wing_rear` | curta | rear_plate:670 |
| `plate_wing_rear` | flat_quad | rear_plate:670 |
| `plate_wing_rear` | flat_wide | rear_plate:670 |
| `plate_wing_rear` | jac | rear_plate:670 |
| `rear_plate_custom` | americana | rear_plate:294 |
| `rear_plate_custom` | canter | rear_plate:274 |
| `rear_plate_custom` | chata | rear_plate:294 |
| `rear_plate_custom` | curta | rear_plate:294 |
| `rear_plate_custom` | flat_quad | rear_plate:294 |
| `rear_plate_custom` | flat_wide | rear_plate:294 |
| `rear_plate_custom` | jac | rear_plate:294 |
| `side_bumper_dx` | canter | door_l:14, door_r:14, wheel_f_L:11, wheel_f_R:11 |
| `skirt_chrome` | canter | blinker_front_l:161, blinker_front_r:161, door_l:78, door_r:79, wheel_f_L:54, wheel_f_R:54 |
| `skirt_light_bar` | canter | blinker_front_l:192, blinker_front_r:192, door_l:135, door_r:135, wheel_f_L:8, wheel_f_R:8 |
| `step_lit_dx` | canter | wheel_f_L:327, wheel_f_R:327 |
| `step_lit_dx` | curta | wheel_f_L:262, wheel_f_R:262 |
| `step_lit_dx` | jac | wheel_f_L:115, wheel_f_R:115 |
| `step_metal` | americana | door_l:48, door_r:48 |
| `step_metal` | canter | door_l:6, door_r:6, wheel_f_L:235, wheel_f_R:233 |
| `step_metal` | chata | wheel_f_L:148, wheel_f_R:150 |
| `step_metal` | curta | door_l:25, door_r:25, wheel_f_L:183, wheel_f_R:182 |
| `step_metal` | flat_quad | wheel_f_L:148, wheel_f_R:150 |
| `step_metal` | flat_wide | wheel_f_L:148, wheel_f_R:150 |
| `step_metal` | jac | door_l:28, door_r:29, wheel_f_L:11, wheel_f_R:11 |
| `step_metal_led` | americana | door_l:43, door_r:43 |
| `step_metal_led` | canter | door_l:5, door_r:5, wheel_f_L:208, wheel_f_R:210 |
| `step_metal_led` | chata | wheel_f_L:127, wheel_f_R:126 |
| `step_metal_led` | curta | door_l:24, door_r:24, wheel_f_L:151, wheel_f_R:152 |
| `step_metal_led` | flat_quad | wheel_f_L:127, wheel_f_R:126 |
| `step_metal_led` | flat_wide | wheel_f_L:127, wheel_f_R:126 |
| `step_metal_led` | jac | door_l:24, door_r:26, wheel_f_L:9, wheel_f_R:9 |
| `trim_chrome_triple` | canter | front_lamp_l:67, front_lamp_r:66 |
| `trim_chrome_triple` | chata | front_lamp_l:142, front_lamp_r:140 |
| `trim_chrome_triple` | curta | front_lamp_l:67, front_lamp_r:66 |
| `trim_chrome_triple` | flat_quad | front_lamp_l:417, front_lamp_r:417 |
| `trim_chrome_triple` | flat_wide | front_lamp_l:312, front_lamp_r:314 |
| `trim_chrome_triple` | jac | front_lamp_l:35, front_lamp_r:36 |
| `trim_led_band` | chata | front_lamp_l:138, front_lamp_r:138 |
| `trim_led_band` | flat_quad | front_lamp_l:380, front_lamp_r:378 |
| `trim_led_band` | flat_wide | front_lamp_l:561, front_lamp_r:559 |
| `underglow_neon_dx` | canter | wheel_f_L:249, wheel_f_R:249 |

## Tamanho (largura ou comprimento da peça ÷ o da cabine/carga) fora da família do encaixe

Mediana do encaixe e as peças a mais de 0,15 dela (ou acima de 1,20).

| Encaixe | Mediana | Peça | Cabine | Razão |
| --- | --- | --- | --- | --- |
| andon | 0.79 | `deck_art_band` | americana | 0.64 |
| andon | 0.79 | `deck_art_band` | flat_quad | 0.96 |
| andon | 0.79 | `deck_art_band` | flat_wide | 0.96 |
| andon | 0.79 | `deck_cap_trio` | americana | 0.64 |
| andon | 0.79 | `deck_cap_trio` | flat_quad | 0.96 |
| andon | 0.79 | `deck_cap_trio` | flat_wide | 0.96 |
| andon | 0.79 | `deck_cyan_frame` | americana | 0.64 |
| andon | 0.79 | `deck_cyan_frame` | flat_quad | 0.96 |
| andon | 0.79 | `deck_cyan_frame` | flat_wide | 0.96 |
| andon | 0.79 | `deck_eyebrow` | americana | 0.64 |
| andon | 0.79 | `deck_eyebrow` | flat_quad | 0.96 |
| andon | 0.79 | `deck_eyebrow` | flat_wide | 0.96 |
| andon | 0.79 | `deck_kanji_rail` | americana | 0.64 |
| andon | 0.79 | `deck_kanji_rail` | flat_quad | 0.96 |
| andon | 0.79 | `deck_kanji_rail` | flat_wide | 0.96 |
| andon | 0.79 | `deck_lace` | americana | 0.64 |
| andon | 0.79 | `deck_lace` | flat_quad | 0.96 |
| andon | 0.79 | `deck_lace` | flat_wide | 0.96 |
| andon | 0.79 | `deck_led_box` | americana | 0.64 |
| andon | 0.79 | `deck_led_box` | flat_quad | 0.96 |
| andon | 0.79 | `deck_led_box` | flat_wide | 0.96 |
| andon | 0.79 | `deck_led_columns` | americana | 0.64 |
| andon | 0.79 | `deck_led_columns` | flat_quad | 0.96 |
| andon | 0.79 | `deck_led_columns` | flat_wide | 0.96 |
| andon | 0.79 | `deck_led_cyan` | americana | 0.64 |
| andon | 0.79 | `deck_led_cyan` | flat_quad | 0.96 |
| andon | 0.79 | `deck_led_cyan` | flat_wide | 0.96 |
| andon | 0.79 | `deck_led_panel` | americana | 0.64 |
| andon | 0.79 | `deck_led_panel` | flat_quad | 0.96 |
| andon | 0.79 | `deck_led_panel` | flat_wide | 0.96 |
| andon | 0.79 | `deck_painted_wings` | americana | 0.64 |
| andon | 0.79 | `deck_painted_wings` | flat_quad | 0.96 |
| andon | 0.79 | `deck_painted_wings` | flat_wide | 0.96 |
| andon | 0.79 | `deck_pillars` | americana | 0.64 |
| andon | 0.79 | `deck_pillars` | flat_quad | 0.96 |
| andon | 0.79 | `deck_pillars` | flat_wide | 0.96 |
| andon | 0.79 | `deck_pods_five` | americana | 0.59 |
| andon | 0.79 | `deck_pods_long` | americana | 0.44 |
| andon | 0.79 | `deck_pods_long` | canter | 0.61 |
| andon | 0.79 | `deck_pods_long` | chata | 0.56 |
| andon | 0.79 | `deck_pods_long` | curta | 0.57 |
| andon | 0.79 | `deck_pods_long` | jac | 0.56 |
| andon | 0.79 | `deck_pods_round` | americana | 0.46 |
| andon | 0.79 | `deck_pods_round` | canter | 0.63 |
| andon | 0.79 | `deck_pods_round` | chata | 0.58 |
| andon | 0.79 | `deck_pods_round` | curta | 0.59 |
| andon | 0.79 | `deck_pods_round` | jac | 0.58 |
| andon | 0.79 | `deck_pods_square` | americana | 0.45 |
| andon | 0.79 | `deck_pods_square` | canter | 0.61 |
| andon | 0.79 | `deck_pods_square` | chata | 0.56 |
| andon | 0.79 | `deck_pods_square` | curta | 0.57 |
| andon | 0.79 | `deck_pods_square` | jac | 0.56 |
| andon | 0.79 | `deck_triple_sign` | americana | 0.64 |
| andon | 0.79 | `deck_triple_sign` | flat_quad | 0.96 |
| andon | 0.79 | `deck_triple_sign` | flat_wide | 0.96 |
| cargo_sign | 0.59 | `csign_classic` | americana | 0.43 |
| cargo_sign | 0.59 | `csign_classic` | chata | 0.43 |
| cargo_sign | 0.59 | `csign_classic` | curta | 0.43 |
| cargo_sign | 0.59 | `csign_classic` | flat_quad | 0.43 |
| cargo_sign | 0.59 | `csign_classic` | flat_wide | 0.43 |
| cargo_sign | 0.59 | `csign_classic` | jac | 0.43 |
| front_bumper | 1.10 | `fb_basic` | americana | 1.24 |
| front_bumper | 1.10 | `fb_basic` | canter | 1.23 |
| front_bumper | 1.10 | `fb_basic` | chata | 1.27 |
| front_bumper | 1.10 | `fb_basic` | curta | 1.23 |
| grille | 0.59 | `grille_frame_chrome` | canter | 0.86 |
| grille | 0.59 | `grille_frame_chrome` | chata | 0.89 |
| grille | 0.59 | `grille_frame_chrome` | curta | 0.86 |
| grille | 0.59 | `grille_frame_chrome` | jac | 0.82 |
| grille | 0.59 | `grille_panel_louver` | flat_quad | 0.76 |
| grille | 0.59 | `grille_panel_louver` | flat_wide | 0.78 |
| grille | 0.59 | `grille_panel_neon` | flat_quad | 0.76 |
| grille | 0.59 | `grille_panel_neon` | flat_wide | 0.78 |
| mirror_stay | 1.40 | `mirror_stay_box` | americana | 1.21 |
| mirror_stay | 1.40 | `mirror_stay_box` | canter | 1.41 |
| mirror_stay | 1.40 | `mirror_stay_box` | chata | 1.43 |
| mirror_stay | 1.40 | `mirror_stay_box` | curta | 1.42 |
| mirror_stay | 1.40 | `mirror_stay_box` | flat_quad | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_box` | flat_wide | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_box` | jac | 1.41 |
| mirror_stay | 1.40 | `mirror_stay_chain` | americana | 1.18 |
| mirror_stay | 1.40 | `mirror_stay_chain` | canter | 1.38 |
| mirror_stay | 1.40 | `mirror_stay_chain` | chata | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_chain` | curta | 1.39 |
| mirror_stay | 1.40 | `mirror_stay_chain` | flat_quad | 1.37 |
| mirror_stay | 1.40 | `mirror_stay_chain` | flat_wide | 1.37 |
| mirror_stay | 1.40 | `mirror_stay_chain` | jac | 1.38 |
| mirror_stay | 1.40 | `mirror_stay_frame` | americana | 1.21 |
| mirror_stay | 1.40 | `mirror_stay_frame` | canter | 1.41 |
| mirror_stay | 1.40 | `mirror_stay_frame` | chata | 1.43 |
| mirror_stay | 1.40 | `mirror_stay_frame` | curta | 1.42 |
| mirror_stay | 1.40 | `mirror_stay_frame` | flat_quad | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_frame` | flat_wide | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_frame` | jac | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_grand` | americana | 1.21 |
| mirror_stay | 1.40 | `mirror_stay_grand` | canter | 1.42 |
| mirror_stay | 1.40 | `mirror_stay_grand` | chata | 1.42 |
| mirror_stay | 1.40 | `mirror_stay_grand` | curta | 1.42 |
| mirror_stay | 1.40 | `mirror_stay_grand` | flat_quad | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_grand` | flat_wide | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_grand` | jac | 1.41 |
| mirror_stay | 1.40 | `mirror_stay_l` | americana | 1.19 |
| mirror_stay | 1.40 | `mirror_stay_l` | canter | 1.39 |
| mirror_stay | 1.40 | `mirror_stay_l` | chata | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_l` | curta | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_l` | flat_quad | 1.38 |
| mirror_stay | 1.40 | `mirror_stay_l` | flat_wide | 1.38 |
| mirror_stay | 1.40 | `mirror_stay_l` | jac | 1.39 |
| mirror_stay | 1.40 | `mirror_stay_truss` | americana | 1.19 |
| mirror_stay | 1.40 | `mirror_stay_truss` | canter | 1.39 |
| mirror_stay | 1.40 | `mirror_stay_truss` | chata | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_truss` | curta | 1.40 |
| mirror_stay | 1.40 | `mirror_stay_truss` | flat_quad | 1.38 |
| mirror_stay | 1.40 | `mirror_stay_truss` | flat_wide | 1.38 |
| mirror_stay | 1.40 | `mirror_stay_truss` | jac | 1.39 |
| rear_bumper | 1.00 | `rb_basic` | americana | 0.84 |
| rear_bumper | 1.00 | `rb_basic` | chata | 0.84 |
| rear_bumper | 1.00 | `rb_basic` | curta | 0.84 |
| rear_bumper | 1.00 | `rb_basic` | flat_quad | 0.84 |
| rear_bumper | 1.00 | `rb_basic` | flat_wide | 0.84 |
| rear_bumper | 1.00 | `rb_basic` | jac | 0.84 |
| rear_bumper | 1.00 | `rb_chrome` | americana | 0.84 |
| rear_bumper | 1.00 | `rb_chrome` | chata | 0.84 |
| rear_bumper | 1.00 | `rb_chrome` | curta | 0.84 |
| rear_bumper | 1.00 | `rb_chrome` | flat_quad | 0.84 |
| rear_bumper | 1.00 | `rb_chrome` | flat_wide | 0.84 |
| rear_bumper | 1.00 | `rb_chrome` | jac | 0.84 |
| roof_box | 0.80 | `roofbox_chrome` | americana | 0.61 |
| roof_box | 0.80 | `roofbox_led` | americana | 0.61 |
| roof_box | 0.80 | `roofcyl_chrome` | americana | 0.59 |
| roof_box | 0.80 | `roofcyl_twin_led` | americana | 0.59 |
| side_skirts | 0.99 | `side_bumper_dx` | americana | 0.50 |
| side_skirts | 0.99 | `side_bumper_dx` | canter | 0.76 |
| side_skirts | 0.99 | `side_bumper_dx` | chata | 0.50 |
| side_skirts | 0.99 | `side_bumper_dx` | curta | 0.44 |
| side_skirts | 0.99 | `side_bumper_dx` | flat_quad | 0.50 |
| side_skirts | 0.99 | `side_bumper_dx` | flat_wide | 0.50 |
| side_skirts | 0.99 | `side_bumper_dx` | jac | 0.47 |
| side_skirts | 0.99 | `skirt_chrome` | americana | 0.51 |
| side_skirts | 0.99 | `skirt_chrome` | canter | 0.77 |
| side_skirts | 0.99 | `skirt_chrome` | chata | 0.51 |
| side_skirts | 0.99 | `skirt_chrome` | curta | 0.44 |
| side_skirts | 0.99 | `skirt_chrome` | flat_quad | 0.51 |
| side_skirts | 0.99 | `skirt_chrome` | flat_wide | 0.51 |
| side_skirts | 0.99 | `skirt_chrome` | jac | 0.47 |
| side_skirts | 0.99 | `skirt_light_bar` | americana | 0.51 |
| side_skirts | 0.99 | `skirt_light_bar` | canter | 0.77 |
| side_skirts | 0.99 | `skirt_light_bar` | chata | 0.51 |
| side_skirts | 0.99 | `skirt_light_bar` | curta | 0.44 |
| side_skirts | 0.99 | `skirt_light_bar` | flat_quad | 0.51 |
| side_skirts | 0.99 | `skirt_light_bar` | flat_wide | 0.51 |
| side_skirts | 0.99 | `skirt_light_bar` | jac | 0.47 |
| underglow | 1.02 | `underglow_neon_dx` | americana | 0.58 |
| underglow | 1.02 | `underglow_neon_dx` | chata | 0.58 |
| underglow | 1.02 | `underglow_neon_dx` | curta | 0.50 |
| underglow | 1.02 | `underglow_neon_dx` | flat_quad | 0.58 |
| underglow | 1.02 | `underglow_neon_dx` | flat_wide | 0.58 |
| underglow | 1.02 | `underglow_neon_dx` | jac | 0.54 |
| visor | 0.89 | `kw_visor` | flat_quad | 0.73 |
| visor | 0.89 | `kw_visor` | flat_wide | 0.73 |
| visor | 0.89 | `kw_visor` | jac | 0.73 |
| visor | 0.89 | `visor_basic` | americana | 1.12 |
| visor | 0.89 | `visor_basic` | canter | 1.11 |
| visor | 0.89 | `visor_basic` | chata | 1.14 |
| visor | 0.89 | `visor_basic` | curta | 1.10 |
| visor | 0.89 | `visor_basic` | flat_quad | 1.05 |
| visor | 0.89 | `visor_basic` | flat_wide | 1.05 |
| visor | 0.89 | `visor_basic` | jac | 1.05 |
| visor | 0.89 | `visor_gold_lights` | americana | 1.12 |
| visor | 0.89 | `visor_gold_lights` | canter | 1.11 |
| visor | 0.89 | `visor_gold_lights` | chata | 1.14 |
| visor | 0.89 | `visor_gold_lights` | curta | 1.10 |
| visor | 0.89 | `visor_gold_lights` | flat_quad | 1.05 |
| visor | 0.89 | `visor_gold_lights` | flat_wide | 1.05 |
| visor | 0.89 | `visor_gold_lights` | jac | 1.05 |

## 200 montagens aleatórias (semente 373): peça × peça

Pares que se tocam: cruza 60, encosta 606, enterrada_grave 13, enterrada_leve 57

| Encaixes | Pares enterrados (graves) | Pior | Exemplo |
| --- | --- | --- | --- |
| horn × visor | 16 (13) | 0.068 m | `visor_basic` × `horn_triple` em jac/graneleira (combo_167) |
| andon × visor | 12 (0) | 0.041 m | `deck_led_columns` × `visor_gold_lights` em flat_quad/tanker (combo_183) |
| front_bumper × grille | 7 (0) | 0.043 m | `grille_bars_led` × `fb_basic` em curta/alubox (combo_143) |
| box_light_l × side_skirts | 5 (0) | 0.034 m | `boxlight_block_l` × `skirt_chrome` em jac/base (combo_185) |
| box_light_r × side_skirts | 5 (0) | 0.033 m | `boxlight_neon_r` × `skirt_chrome` em chata/pinkbox (combo_047) |
| aux_lights × front_lip | 5 (0) | 0.023 m | `aux_led_bar` × `bumper_extension_lip` em jac/alubox (combo_019) |
| exhaust_stacks × side_skirts | 5 (0) | 0.046 m | `stack_neon_twin` × `skirt_light_bar` em canter/canter (combo_154) |
| aux_lights × front_bumper | 4 (0) | 0.024 m | `fb_fan_plate` × `aux_led_bar` em curta/base (combo_135) |
| front_lip × plate_front | 2 (0) | 0.024 m | `lip_gold_bar` × `plate_chrome_front` em chata/pinkbox (combo_096) |
| front_bumper × steps | 2 (0) | 0.024 m | `step_metal` × `fb_wrap_deck_wide` em jac/alubox (combo_064) |
| front_bumper × front_lip | 1 (0) | 0.024 m | `kw_bumper` × `bumper_extension_lip` em americana/base (combo_071) |
| hubcaps × steps | 1 (0) | 0.031 m | `kw_steps` × `fumi_sport_rims` em canter/canter (combo_178) |
| hubcaps × side_skirts | 1 (0) | 0.042 m | `hub_star_gold` × `skirt_chrome` em canter/canter (combo_191) |
| front_lip × side_skirts | 1 (0) | 0.032 m | `lip_neon_splitter` × `skirt_chrome` em canter/canter (combo_191) |
| front_bumper × side_skirts | 1 (0) | 0.032 m | `fb_basic` × `skirt_chrome` em canter/canter (combo_191) |
| side_skirts × steps | 1 (0) | 0.030 m | `side_bumper_dx` × `step_metal` em jac/leve (combo_198) |
| fenders × side_skirts | 1 (0) | 0.029 m | `skirt_light_bar` × `fender_extension` em flat_quad/longo (combo_055) |

Peça × caminhão dentro das montagens: cruza 241, encosta 1520, enterrada_grave 277, enterrada_leve 332, ok 1937

## Conferência estática (arquivos)

### Peças (.tres, nomes, slot × encaixe): 33 de 297 com aviso

- `boxlight_block_l`: arquivo do modelo boxlight_block.glb com outro nome
- `boxlight_block_r`: arquivo do modelo boxlight_block.glb com outro nome
- `boxlight_block_rear`: arquivo do modelo boxlight_block.glb com outro nome
- `boxlight_block_top`: arquivo do modelo boxlight_block.glb com outro nome
- `boxlight_bulb_l`: arquivo do modelo boxlight_bulb.glb com outro nome
- `boxlight_bulb_r`: arquivo do modelo boxlight_bulb.glb com outro nome
- `boxlight_bulb_rear`: arquivo do modelo boxlight_bulb.glb com outro nome
- `boxlight_bulb_top`: arquivo do modelo boxlight_bulb.glb com outro nome
- `boxlight_dash_l`: arquivo do modelo boxlight_dash.glb com outro nome
- `boxlight_dash_r`: arquivo do modelo boxlight_dash.glb com outro nome
- `boxlight_dash_rear`: arquivo do modelo boxlight_dash.glb com outro nome
- `boxlight_dash_top`: arquivo do modelo boxlight_dash.glb com outro nome
- `boxlight_neon_l`: arquivo do modelo boxlight_neon.glb com outro nome
- `boxlight_neon_r`: arquivo do modelo boxlight_neon.glb com outro nome
- `boxlight_neon_rear`: arquivo do modelo boxlight_neon.glb com outro nome
- `boxlight_neon_top`: arquivo do modelo boxlight_neon.glb com outro nome
- `fender_checker_led`: arquivo do modelo fender_mats.glb com outro nome
- `fender_chrome_ribs`: arquivo do modelo fender_mats.glb com outro nome
- `fender_extension`: arquivo do modelo fender_mats.glb com outro nome
- `fender_led_dots`: arquivo do modelo fender_mats.glb com outro nome
- `fender_neon_line`: arquivo do modelo fender_mats.glb com outro nome
- `plate_bulbs_front`: arquivo do modelo plate_bulbs.glb com outro nome
- `plate_bulbs_rear`: arquivo do modelo plate_bulbs.glb com outro nome
- `plate_chrome_front`: arquivo do modelo plate_chrome.glb com outro nome
- `plate_led_front`: arquivo do modelo plate_led.glb com outro nome
- `plate_led_rear`: arquivo do modelo plate_led.glb com outro nome
- `plate_wing_front`: arquivo do modelo plate_wing.glb com outro nome
- `plate_wing_rear`: arquivo do modelo plate_wing.glb com outro nome
- `rear_plate_custom`: arquivo do modelo plate_chrome.glb com outro nome
- `underglow_dash`: arquivo do modelo fender_mats.glb com outro nome; slot underglow mas encaixe do catalogo side_skirts_r
- `underglow_led`: arquivo do modelo fender_mats.glb com outro nome; slot underglow mas encaixe do catalogo side_skirts_r
- `underglow_tube`: arquivo do modelo fender_mats.glb com outro nome; slot underglow mas encaixe do catalogo side_skirts_r
- `underglow_twin`: arquivo do modelo fender_mats.glb com outro nome; slot underglow mas encaixe do catalogo side_skirts_r

### Mesma peça com outro nome (mesmo modelo e mesma variante de cor)


### Modelos com geometria idêntica e ids diferentes

- `bumper_extension_lip`, `lip_gold_bar`
- `front_trim_set`, `trim_chrome_triple`, `trim_led_band`
- `fender_extension`, `underglow_tube`, `underglow_dash`, `underglow_twin`, `underglow_led`, `fender_chrome_ribs`, `fender_led_dots`, `fender_neon_line`, `fender_checker_led`
- `rear_plate_custom`, `plate_chrome_front`
- `visor_twin_line`, `visor_split_bars`
- `visor_v_step`, `visor_v_split`
- `boxlight_dash_r`, `boxlight_dash_l`, `boxlight_dash_top`, `boxlight_dash_rear`
- `skirt_neon_twin`, `skirt_neon_dash`, `skirt_neon_arch`
- `lip_checker_step`, `lip_neon_splitter`, `lip_led_wing`
- `boxlight_bulb_r`, `boxlight_bulb_l`, `boxlight_bulb_top`, `boxlight_bulb_rear`
- `boxlight_block_r`, `boxlight_block_l`, `boxlight_block_top`, `boxlight_block_rear`
- `boxlight_neon_r`, `boxlight_neon_l`, `boxlight_neon_top`, `boxlight_neon_rear`
- `plate_led_front`, `plate_led_rear`
- `plate_bulbs_front`, `plate_bulbs_rear`
- `plate_wing_front`, `plate_wing_rear`

### Modelos (.glb): 95 de 292 com aviso

| Tipo de aviso | Modelos |
| --- | --- |
| pares de faces no mesmo plano com materiais diferentes | 60 |
| pivo fora da caixa da peca | 25 |
| faces repetidas no mesmo plano | 13 |
| triangulos com normal invertida | 6 |
| triangulos degenerados | 2 |
| triangulos sem LOD | 2 |
| triangulos 1428 | 1 |
| triangulos 1308 | 1 |
| triangulos 1340 | 1 |
| triangulos 1152 | 1 |
| triangulos 1212 | 1 |

- `andon_ichiban_dx` (5304 tri): 5304 triangulos sem LOD (orcamento 4500); 2 triangulos com normal invertida; 20 triangulos degenerados
- `antenna_decor_mount` (1880 tri): 64 triangulos com normal invertida
- `aux_twin_round` (1576 tri): 80 triangulos com normal invertida
- `deck_art_band` (658 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_cap_trio` (404 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_cyan_frame` (2534 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_eyebrow` (3766 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_kanji_rail` (938 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_lace` (2910 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_led_box` (2538 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_led_columns` (2706 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_led_cyan` (2220 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_led_panel` (2680 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_painted_wings` (2750 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_pillars` (2010 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `deck_triple_sign` (2942 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `fb_box_amber` (552 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting); 12 faces repetidas no mesmo plano
- `fb_box_steps` (992 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting); 24 faces repetidas no mesmo plano
- `fb_deck_checker` (452 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `fb_deck_neon` (368 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `fb_fan_amber` (1200 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `fb_fan_chrome` (804 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `fb_fan_gold` (960 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `fb_fan_plate` (720 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `fb_fan_red` (1164 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `fb_fan_stripe` (672 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `fb_smooth_chrome` (276 tri): 4 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `fb_standard_chrome` (2416 tri): 80 triangulos com normal invertida
- `fb_wrap_chrome` (1340 tri): triangulos 1340 (catalogo diz 1152); 4 pares de faces no mesmo plano com materiais diferentes (z-fighting); 154 faces repetidas no mesmo plano
- `fb_wrap_deck4` (1152 tri): triangulos 1152 (catalogo diz 868); 11 pares de faces no mesmo plano com materiais diferentes (z-fighting); 260 faces repetidas no mesmo plano
- `fb_wrap_deck_wide` (1212 tri): triangulos 1212 (catalogo diz 904); 12 pares de faces no mesmo plano com materiais diferentes (z-fighting); 284 faces repetidas no mesmo plano
- `fb_wrap_lamps` (1428 tri): triangulos 1428 (catalogo diz 1196); 16 pares de faces no mesmo plano com materiais diferentes (z-fighting); 200 faces repetidas no mesmo plano
- `fb_wrap_tower` (1308 tri): triangulos 1308 (catalogo diz 1008); 25 pares de faces no mesmo plano com materiais diferentes (z-fighting); 260 faces repetidas no mesmo plano
- `fender_checker_led` (72 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -4.50) da caixa)
- `fender_chrome_ribs` (72 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -4.50) da caixa)
- `fender_extension` (72 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -4.50) da caixa)
- `fender_led_dots` (72 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -4.50) da caixa)
- `fender_neon_line` (72 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -4.50) da caixa)
- `front_trim_set` (60 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -5.50) da caixa)
- `grille_frame_chrome` (1068 tri): 64 faces repetidas no mesmo plano
- `grille_honey_sun` (3584 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `grille_rad_chrome` (1352 tri): 1 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `jac_toolbox` (204 tri): pivo fora da caixa da peca (origem em (1.01, -0.39, 0.01) da caixa)
- `kw_bumper` (2398 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, 1.44) da caixa)
- `kw_steps` (1592 tri): 1 faces repetidas no mesmo plano
- `kw_steps_led` (2348 tri): 1 faces repetidas no mesmo plano
- `ladder_chrome` (988 tri): 10 pares de faces no mesmo plano com materiais diferentes (z-fighting); 13 faces repetidas no mesmo plano
- `ladder_green` (776 tri): 7 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `ladder_neon` (820 tri): 17 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `lip_checker_step` (96 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -3.30) da caixa)
- `lip_led_wing` (96 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -3.30) da caixa)
- `lip_neon_splitter` (96 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -3.30) da caixa)
- `rb_bullet` (1688 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rb_decorative` (1732 tri): 72 triangulos com normal invertida
- `rb_double_deck` (2484 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rb_grand_panel` (3896 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rb_neon_plate` (1514 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rb_neon_rows` (2174 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rb_round_grid` (2552 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rb_round_twin` (1916 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rb_square_grid` (1832 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rb_square_row` (1090 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rb_target` (2308 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rb_torpedo` (2432 tri): 6 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rear_ornament_metal` (1452 tri): 7 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rear_panel_frame` (2008 tri): 8 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `rear_tail_bar_dx` (5196 tri): 5196 triangulos sem LOD (orcamento 4500); pivo fora da caixa da peca (origem em (0.50, 0.50, -0.98) da caixa)
- `rocket_led` (376 tri): pivo fora da caixa da peca (origem em (1.07, 0.00, 1.00) da caixa)
- `rocket_neon_dash` (400 tri): pivo fora da caixa da peca (origem em (1.07, 0.00, 1.00) da caixa)
- `rocket_round` (364 tri): pivo fora da caixa da peca (origem em (1.07, 0.00, 1.00) da caixa)
- `rocket_square` (432 tri): pivo fora da caixa da peca (origem em (1.07, 0.00, 1.00) da caixa)
- `roof_sign_lightbox` (4304 tri): 306 triangulos degenerados; 7 faces repetidas no mesmo plano
- `roofbox_chrome` (948 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `roofbox_led` (3152 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `roofcyl_chrome` (2212 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `side_bumper_dx` (3292 tri): pivo fora da caixa da peca (origem em (0.30, 1.09, 1.00) da caixa)
- `side_ornament_wave` (2992 tri): 7 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `side_trim_set` (784 tri): pivo fora da caixa da peca (origem em (-0.13, 0.28, 0.99) da caixa)
- `skirt_neon_arch` (3 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `skirt_neon_arrows` (36 tri): 3 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `skirt_neon_dash` (3 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `skirt_neon_diamond` (20 tri): 3 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `skirt_neon_gems` (26 tri): 3 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `skirt_neon_green` (14 tri): 3 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `skirt_neon_twin` (3 tri): 2 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `stack_j_amber` (696 tri): 3 pares de faces no mesmo plano com materiais diferentes (z-fighting)
- `stack_neon_twin` (1528 tri): 1 pares de faces no mesmo plano com materiais diferentes (z-fighting); 6 faces repetidas no mesmo plano
- `trim_chrome_triple` (60 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -5.50) da caixa)
- `trim_led_band` (60 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -5.50) da caixa)
- `underglow_dash` (72 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -4.50) da caixa)
- `underglow_led` (72 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -4.50) da caixa)
- `underglow_neon_dx` (958 tri): pivo fora da caixa da peca (origem em (0.65, 1.58, 0.94) da caixa)
- `underglow_tube` (72 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -4.50) da caixa)
- `underglow_twin` (72 tri): pivo fora da caixa da peca (origem em (0.50, 0.50, -4.50) da caixa)
- `visor_chrome_louver` (1662 tri): 9 triangulos com normal invertida

### Peça montada (já esticada/encaixada, numa cabine): z-fighting e normais

zf = pares de faces da peça no mesmo plano com materiais diferentes; rep = faces repetidas (mesmo material); lataria = faces da peça coladas na lataria (< 1 mm, mesma frente); virados = triângulos com a luz invertida.

| Peça | Cabine | zf | rep | lataria | virados | Materiais que brigam |
| --- | --- | --- | --- | --- | --- | --- |
| `aux_twin_round` | chata | 0 | 0 | 0 | 160 |  |
| `boxlight_block_l` | chata | 39 | 0 | 0 | 0 | chrome x deco_body (39) |
| `boxlight_block_r` | chata | 39 | 0 | 0 | 0 | chrome x deco_body (39) |
| `boxlight_block_rear` | chata | 5 | 0 | 0 | 0 | chrome x deco_body (5) |
| `boxlight_block_top` | chata | 46 | 0 | 0 | 0 | chrome x deco_body (46) |
| `deck_art_band` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_cap_trio` | chata | 6 | 0 | 0 | 0 | chrome x deco_led (6) |
| `deck_cyan_frame` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_eyebrow` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_kanji_rail` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_lace` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_led_box` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_led_columns` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_led_cyan` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_led_panel` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_painted_wings` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_pillars` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `deck_triple_sign` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `dump_tarp_roll` | chata | 0 | 0 | 0 | 38 |  |
| `fb_basic` | chata | 0 | 0 | 0 | 80 |  |
| `fb_box_amber` | chata | 4 | 12 | 0 | 0 | chrome x deco_trim (4), deco_trim x deco_trim (12) |
| `fb_box_steps` | chata | 4 | 24 | 0 | 0 | chrome x deco_trim (4), deco_trim x deco_trim (24) |
| `fb_deck_checker` | chata | 4 | 0 | 0 | 0 | chrome x deco_trim (4) |
| `fb_deck_neon` | chata | 4 | 0 | 0 | 0 | deco_neon x deco_trim (4) |
| `fb_fan_amber` | chata | 4 | 0 | 0 | 0 | chrome x deco_trim (4) |
| `fb_fan_chrome` | chata | 4 | 0 | 0 | 0 | chrome x deco_trim (4) |
| `fb_fan_gold` | chata | 4 | 0 | 0 | 0 | chrome x deco_trim (4) |
| `fb_fan_plate` | chata | 4 | 0 | 0 | 0 | chrome x deco_trim (4) |
| `fb_fan_red` | chata | 4 | 0 | 0 | 0 | chrome x deco_trim (4) |
| `fb_fan_stripe` | chata | 4 | 0 | 0 | 0 | chrome x deco_trim (4) |
| `fb_smooth_chrome` | chata | 4 | 0 | 0 | 0 | chrome x deco_trim (4) |
| `fb_wrap_chrome` | chata | 5 | 0 | 0 | 24 | chrome x deco_trim (5) |
| `fb_wrap_deck4` | chata | 4 | 0 | 0 | 24 | chrome x deco_trim (4) |
| `fb_wrap_deck_wide` | chata | 4 | 0 | 0 | 24 | chrome x deco_trim (4) |
| `fb_wrap_lamps` | chata | 4 | 0 | 0 | 24 | chrome x deco_trim (4) |
| `fb_wrap_tower` | chata | 4 | 0 | 0 | 24 | chrome x deco_trim (4) |
| `grille_frame_chrome` | chata | 0 | 64 | 0 | 0 | chrome x chrome (64) |
| `grille_honey_sun` | chata | 2 | 0 | 0 | 0 | chrome x paint_gold (2) |
| `hub_led_ring` | chata | 0 | 0 | 42 | 0 |  |
| `interior_chandelier` | chata | 0 | 0 | 4 | 0 |  |
| `interior_curtain` | chata | 0 | 0 | 4 | 0 |  |
| `interior_tufted` | chata | 0 | 0 | 4 | 0 |  |
| `jac_steel_rims` | chata | 0 | 0 | 14 | 0 |  |
| `kw_grille` | americana | 0 | 0 | 2 | 0 |  |
| `kw_steps` | chata | 0 | 2 | 0 | 0 | chrome x chrome (2) |
| `kw_steps_led` | chata | 0 | 2 | 0 | 0 | chrome x chrome (2) |
| `ladder_chrome` | chata | 17 | 27 | 0 | 0 | chrome x chrome (27), chrome x deco_checker (17) |
| `ladder_green` | chata | 16 | 0 | 0 | 0 | chrome x deco_checker (14), deco_body x deco_checker (2) |
| `ladder_neon` | chata | 32 | 0 | 0 | 0 | chrome x deco_checker (26), chrome x deco_body (6) |
| `rb_basic` | chata | 0 | 0 | 0 | 72 |  |
| `rb_bullet` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), chrome x deco_trim (4) |
| `rb_chrome` | chata | 0 | 0 | 0 | 72 |  |
| `rb_double_deck` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), chrome x deco_trim (4) |
| `rb_grand_panel` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), chrome x deco_trim (4) |
| `rb_neon_plate` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), chrome x deco_trim (4) |
| `rb_neon_rows` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), deco_neon x deco_trim (4) |
| `rb_round_grid` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), chrome x deco_trim (4) |
| `rb_round_twin` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), deco_neon x deco_trim (4) |
| `rb_square_grid` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), chrome x deco_trim (4) |
| `rb_square_row` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), chrome x deco_trim (4) |
| `rb_target` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), chrome x deco_trim (4) |
| `rb_torpedo` | chata | 6 | 0 | 0 | 0 | chrome x deco_body (2), deco_neon x deco_trim (4) |
| `roofbox_chrome` | chata | 2 | 0 | 0 | 0 | deco_body x deco_trim (2) |
| `roofbox_led` | chata | 2 | 1 | 0 | 0 | deco_body x deco_trim (2), deco_trim x deco_trim (1) |
| `roofcyl_chrome` | chata | 2 | 0 | 0 | 0 | chrome x deco_body (2) |
| `stack_j_amber` | chata | 4 | 0 | 2 | 0 | chrome x deco_body (4) |
| `stack_neon_twin` | chata | 2 | 12 | 0 | 0 | chrome x deco_body (2), deco_neon x deco_neon (12) |
| `trim_led_band` | chata | 4 | 0 | 0 | 0 | deco_body x deco_led (4) |
| `visor_chrome_louver` | chata | 0 | 0 | 0 | 9 |  |

Modelos com nó de colisão (CollisionShape/StaticBody): 0. Sem textura: as peças usam cor sólida por material (decisão do pipeline), então "sem textura" só é problema quando o material deveria ter arte.
