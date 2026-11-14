#!/usr/bin/env python
"""T-375: SKELETON voices for the 7 bosses and the bank of common rivals (game/data/voices/<id>/voz.tres).

Every voice here is a PROVISIONAL DRAFT (status "aguardando"): Marco is adjusting the audio and will say which voice
belongs to whom; only then the own lines of each voice are written. So:
  - no new Japanese line is written here: the line profile reuses the 30 lines of the bank (prompt 18; the polite
    archetype reuses the keigo texts of tools/gen_voice_data_t276.py) and the boss exclusive lines (entrada, derrota,
    vitória) stay EMPTY ("a escrever");
  - "suggested_for" is only the character the draft description was thought for, NOT an assignment (the character
    keeps its own voice_id, chosen in the editor);
  - post-processing (fx_pitch / fx_speed) never goes beyond +-10%.
The 17 voices of T-276..T-295 are the PLAYER voices (uso = "jogador", tools/gen_voice_data_t276.py) and stay as they are.

Usage (project root):  python -I tools/gen_voices_t375.py
T-394: the 7 BOSS voices are now written by tools/gen_vozes_chefes_t394.py (the real ElevenLabs voices chosen by Marco
+ their own lines): this script skips them. For the rival voices it keeps `status` and `audio_durations` of the file
already on disk (the importer writes them), so running it again never erases imported audio data.
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_voice_data_t276 as base  # noqa: E402  (PROFILES, POLITE, q, psa)

ROOT = os.path.join(HERE, "..", "game", "data", "voices")
BOSS_LINES = ["boss_intro", "boss_defeat", "boss_win"]

# id, uso, suggested_for, gender, age, band, archetype, pitch, rhythm, dialect, fx_pitch, fx_speed, taunt, chatty,
# name (pt), timbre (pt, short), design_pt (generator description in Portuguese), design_en (ElevenLabs Voice Design),
# direction (pt)
VOICES = [
    # ---------------------------------------------------------------- 7 bosses (exclusive voices)
    ("chefe_01", "chefe", "daigo_tanaka", "m", 34, "adult", "durona", "grave", "rapido", "kansai", 0.98, 1.04, "15", 1.0,
     "Chefe 1 (rascunho)", "Grave e rouco de fumante, fala rápida e alta em dialeto de Osaka, ri do peito.",
     "Homem japonês de 34 anos de Osaka, barítono grave e rouco (fumante), fala kansai-ben alto e rápido, convencido e "
     "debochado, ri do peito; dono de dekotora que desceu de Naniwa para dominar a serra. Falante nativo de Kansai.",
     "A 34-year-old Japanese man from Osaka, deep gravelly smoker's baritone, loud and fast Kansai-ben delivery, cocky "
     "and mocking, laughs from the chest, a dekotora boss who came down from Naniwa to rule the mountain road. Native "
     "Kansai speaker, natural speaking voice.",
     "arrogante e rápido, kansai-ben de verdade (-ya, -nen, -de), grito curto e rouco, risada grave"),
    ("chefe_02", "chefe", "reika_nakamura", "f", 26, "young", "yankii", "medio", "rapido", "padrao", 1.03, 1.05, "29", 1.2,
     "Chefe 2 (rascunho)", "Voz média brilhante com um rouco de fumaça, sarcástica e teatral, gíria de Tóquio.",
     "Mulher japonesa de 26 anos, voz média e brilhante com um leve rouco, sarcástica e teatral, gíria de rua de Tóquio "
     "rápida e segura; rainha de gangue que trata o viaduto como o palco dela.",
     "A 26-year-old Japanese woman, bright sharp mid-range voice with a slight smoky rasp, sarcastic and theatrical, "
     "fast confident Tokyo street slang, a gang queen who treats the elevated highway as her stage. Native Japanese, "
     "not breathy, not childish.",
     "deboche teatral, sobe no fim das frases, ri curto pelo nariz, nunca grita de verdade: provoca"),
    ("chefe_03", "chefe", "takeshi_mori", "m", 66, "old", "veterano", "grave", "lento", "padrao", 0.97, 0.94, "15", 0.7,
     "Chefe 3 (rascunho)", "Velho de 66 anos, grave e áspero, fala devagar com pausas, teimoso e bem-humorado.",
     "Homem japonês de 66 anos, voz grave e áspera de velho caminhoneiro do litoral, fala devagar com pausas, teimoso e "
     "bem-humorado, ri baixo; fala de velho (washi, -ja).",
     "A 66-year-old Japanese man, low weathered raspy voice of an old coastal truck driver, slow speech with pauses, "
     "stubborn and good-humoured, quiet chuckle, old-man speech style. Native Japanese.",
     "pausado, autoridade tranquila, frases que terminam caindo, risada curta e seca"),
    ("chefe_04", "chefe", "ren_kurogane", "m", 21, "young", "debochado", "agudo", "rapido", "padrao", 1.04, 1.06, "29", 1.3,
     "Chefe 4 (rascunho)", "Rapaz de 21 anos, tenor leve e aéreo, relaxado e zombeteiro, acelera quando provoca.",
     "Rapaz japonês de 21 anos, tenor leve e aéreo, relaxado e zombeteiro, arrasta as palavras e de repente acelera, "
     "ri fácil; piloto de drift que desce a serra de lado à noite.",
     "A 21-year-old Japanese young man, light airy tenor, laid-back and teasing, drawls then suddenly speeds up, laughs "
     "easily, a night-time drift racer who goes down the mountain sideways. Native Japanese.",
     "leve e solto, risada fácil, provocação cantada, sem peso na voz"),
    ("chefe_05", "chefe", "miyuki_kanzaki", "f", 34, "adult", "educado", "medio", "lento", "kyoto", 0.99, 0.93, "29", 0.8,
     "Chefe 5 (rascunho)", "Mulher de 34 anos, suave e elegante, sem pressa, fala de Kyoto educada e fria por trás do sorriso.",
     "Mulher japonesa de 34 anos, voz suave, elegante e sem pressa, fala educada no dialeto de Kyoto (kyō-kotoba: "
     "-dosu, -haru, -okureyasu), sorriso na voz mas fria por dentro; gueixa de ouro do litoral.",
     "A 34-year-old Japanese woman, soft elegant unhurried voice, polite Kyoto dialect (kyo-kotoba), a smile in the "
     "voice but cold underneath, refined and composed. Native Kyoto speaker, natural, not breathy, not seductive.",
     "devagar e cortês, nunca levanta a voz, a ameaça vem na doçura; kyō-kotoba revisado por nativo"),
    ("chefe_06", "chefe", "renji_kuroda", "m", 52, "old", "educado", "medio", "medio", "padrao", 1.0, 1.0, "29", 0.7,
     "Chefe 6 (rascunho)", "Executivo de 52 anos, voz média, nítida e cortante, keigo de negócios frio e preciso.",
     "Homem japonês de 52 anos, voz média, nítida e cortante, keigo de negócios frio e preciso, frases curtas, "
     "nenhuma emoção sobrando; presidente de empresa de transporte.",
     "A 52-year-old Japanese man, crisp clipped mid-range voice, cold precise business keigo, short sentences, no wasted "
     "emotion, a transport company president. Native Japanese.",
     "seco e exato, cada sílaba no lugar, desprezo educado, nunca grita"),
    ("chefe_07", "chefe", "daichi_shirogane", "m", 62, "old", "veterano", "grave", "lento", "hiroshima", 0.95, 0.92, "15", 0.6,
     "Chefe 7 (rascunho)", "Patriarca de 62 anos, o mais grave de todos, fala muito lenta e pesada; sugestão de dialeto de Hiroshima.",
     "Homem japonês de 62 anos, a voz mais grave e pesada do jogo, fala muito lenta, cada frase é uma sentença; "
     "patriarca (oyabun) da Dinastia Cromada. Sugestão: dialeto de Hiroshima (-jaken, -ken), a confirmar com o Marco.",
     "A 62-year-old Japanese man, the deepest and heaviest voice of the cast, very slow deliberate speech, every line "
     "sounds like a verdict, the patriarch of a trucking clan, Hiroshima dialect. Native Japanese.",
     "lentíssimo, quase sussurra a ameaça, nunca ri alto; dialeto de Hiroshima só se o Marco aprovar"),
    # ---------------------------------------------------------------- bank of common rivals (may be shared)
    ("rival_01", "rival", "", "m", 24, "young", "yankii", "medio", "rapido", "padrao", 1.02, 1.05, "15", 1.1,
     "Rival 1 (rascunho)", "Yankii de 24 anos do subúrbio, voz média e rasgada, fala embolada.",
     "Rapaz japonês de 24 anos do subúrbio de Saitama, voz média rasgada, fala embolada e rápida, esquentado.",
     "A 24-year-old Japanese young man from the Saitama suburbs, mid-range ragged voice, slurred fast delinquent slang, "
     "hot-headed. Native Japanese.",
     "rápido e embolado, grito curto, sem polidez"),
    ("rival_02", "rival", "", "f", 28, "adult", "durona", "grave", "medio", "padrao", 0.98, 1.0, "29", 1.0,
     "Rival 2 (rascunho)", "Mulher de 28 anos, contralto firme, manda no rádio do comboio.",
     "Mulher japonesa de 28 anos, contralto firme e projetado, caminhoneira que manda no rádio do comboio, segura e direta.",
     "A 28-year-old Japanese woman, firm projecting contralto, a truck driver who runs the convoy radio, direct and "
     "self-assured. Native Japanese, natural speaking voice.",
     "voz que manda, projeta, confiante"),
    ("rival_03", "rival", "", "m", 45, "adult", "veterano", "grave", "lento", "tohoku", 0.97, 0.95, "15", 0.8,
     "Rival 3 (rascunho)", "Caminhoneiro de 45 anos do norte, grave e calmo, sotaque de Tōhoku.",
     "Homem japonês de 45 anos do norte do Japão, voz grave e calma, fala devagar com sotaque de Tōhoku (zūzū-ben leve), "
     "caminhoneiro de longa distância.",
     "A 45-year-old Japanese man from northern Japan, low calm voice, slow speech with a light Tohoku accent, a "
     "long-haul trucker. Native Tohoku speaker.",
     "calmo e firme, sotaque leve (revisão de nativo)"),
    ("rival_04", "rival", "", "f", 19, "young", "debochado", "agudo", "rapido", "padrao", 1.05, 1.06, "29", 1.3,
     "Rival 4 (rascunho)", "Garota de 19 anos, voz aguda e rápida, ri de tudo.",
     "Garota japonesa de 19 anos, voz aguda e rápida, ri de tudo, provoca cantando.",
     "A 19-year-old Japanese girl, high quick voice, laughs at everything, sing-song teasing. Native Japanese, not "
     "childish.",
     "deboche cantado, risadinha"),
    ("rival_05", "rival", "", "m", 33, "adult", "educado", "medio", "medio", "padrao", 1.0, 0.98, "29", 0.9,
     "Rival 5 (rascunho)", "Ex-assalariado de 33 anos, voz média e limpa, keigo frio e irônico.",
     "Homem japonês de 33 anos, ex-assalariado que virou caminhoneiro, voz média e limpa, keigo frio e irônico.",
     "A 33-year-old Japanese man, former office worker turned truck driver, clean mid-range voice, cold ironic polite "
     "keigo. Native Japanese.",
     "educado na superfície, ironia no tom"),
    ("rival_06", "rival", "", "m", 55, "old", "durona", "grave", "medio", "hakata", 0.97, 1.0, "15", 1.0,
     "Rival 6 (rascunho)", "Homem de 55 anos de Fukuoka, grave e caloroso, dialeto de Hakata.",
     "Homem japonês de 55 anos de Fukuoka, voz grave e calorosa, ri alto, dialeto de Hakata (-tai, -to, -bai).",
     "A 55-year-old Japanese man from Fukuoka, deep warm voice, laughs loudly, Hakata dialect. Native Kyushu speaker.",
     "caloroso e mandão, dialeto de Hakata (revisão de nativo)"),
    ("rival_07", "rival", "", "f", 42, "adult", "veterano", "medio", "lento", "padrao", 0.99, 0.95, "15", 0.8,
     "Rival 7 (rascunho)", "Mulher de 42 anos, voz média e cansada, experiente e paciente.",
     "Mulher japonesa de 42 anos, voz média, um pouco cansada, experiente e paciente, fala pausada.",
     "A 42-year-old Japanese woman, mid-range slightly tired voice, experienced and patient, unhurried. Native Japanese.",
     "pausada, autoridade sem gritar"),
    ("rival_08", "rival", "", "m", 20, "young", "debochado", "agudo", "rapido", "kansai", 1.05, 1.06, "29", 1.3,
     "Rival 8 (rascunho)", "Rapaz de 20 anos de Osaka, agudo e piadista, kansai-ben rápido.",
     "Rapaz japonês de 20 anos de Osaka, voz aguda, piadista, fala kansai-ben muito rápido, ri das próprias piadas.",
     "A 20-year-old Japanese young man from Osaka, high voice, joker, very fast Kansai-ben, laughs at his own jokes. "
     "Native Kansai speaker.",
     "comediante rápido, kansai-ben (revisão de nativo)"),
    ("rival_09", "rival", "", "f", 23, "young", "yankii", "medio", "rapido", "nagoya", 1.02, 1.04, "15", 1.1,
     "Rival 9 (rascunho)", "Mulher de 23 anos de Nagoya, voz média e áspera, dialeto de Nagoya.",
     "Mulher japonesa de 23 anos de Nagoya, voz média e áspera, briguenta, dialeto de Nagoya (-dagaya, -mya).",
     "A 23-year-old Japanese woman from Nagoya, mid-range rough voice, quarrelsome, Nagoya dialect. Native Japanese.",
     "briguenta, dialeto de Nagoya (revisão de nativo)"),
    ("rival_10", "rival", "", "m", 72, "old", "veterano", "grave", "lento", "padrao", 0.96, 0.92, "15", 0.6,
     "Rival 10 (rascunho)", "O mais velho da estrada, 72 anos, grave e trêmulo, fala muito devagar.",
     "Homem japonês de 72 anos, o mais velho da estrada, voz grave, levemente trêmula, fala muito devagar e sábia.",
     "A 72-year-old Japanese man, the oldest driver on the road, low slightly trembling voice, very slow wise speech. "
     "Native Japanese.",
     "lento e sábio, nunca grita"),
]


def check(v):
    (vid, uso, sug, g, age, band, arch, pitch, rhythm, dialect, fxp, fxs, taunt, chatty, *_rest) = v
    assert uso in ("chefe", "rival"), vid
    assert g in ("m", "f") and band in ("young", "adult", "old"), vid
    assert arch in base.PROFILES, vid
    assert pitch in ("grave", "medio", "agudo") and rhythm in ("lento", "medio", "rapido"), vid
    assert 0.9 <= fxp <= 1.1 and 0.9 <= fxs <= 1.1, "%s: pos-processamento passa de 10%%" % vid


def main():
    for v in VOICES:
        check(v)
        (vid, uso, sug, g, age, band, arch, pitch, rhythm, dialect, fxp, fxs, taunt, chatty,
         name, timbre, design_pt, design_en, direction) = v
        if uso == "chefe":                         # T-394: tools/gen_vozes_chefes_t394.py owns the boss voices
            continue
        status, durs = "aguardando", "{}"
        old_path = os.path.join(ROOT, vid, "voz.tres")
        if os.path.exists(old_path):               # T-394: keep what the importer wrote
            old = open(old_path, encoding="utf-8").read()
            m = re.search(r'^status = "([^"]*)"', old, re.M)
            status = m.group(1) if m and m.group(1) == "pronta" else status
            m = re.search(r"^audio_durations = (\{\}|\{.*?^\})\s*$", old, re.M | re.S)
            durs = m.group(1) if m else durs
        ov = base.POLITE if arch == "educado" else {}
        ov_txt = "{}" if not ov else "{\n" + ",\n".join("%s: %s" % (base.q(k), base.q(t)) for k, t in sorted(ov.items())) + "\n}"
        excl = "{}" if uso != "chefe" else "{\n" + ",\n".join("%s: \"\"" % base.q(k) for k in BOSS_LINES) + "\n}"
        path = os.path.join(ROOT, vid, "voz.tres")
        base.write(path, "VoiceDef", "voice_def.gd", [
            "id = %s" % base.q(vid), "gender = %s" % base.q(g), "age = %d" % age, "age_band = %s" % base.q(band),
            "archetype = %s" % base.q(arch), "wave = 4", "lines = %s" % base.psa(base.PROFILES[arch]),
            "default_taunt = %s" % base.q(taunt), "chatty = %s" % chatty, "timbre_pt = %s" % base.q(timbre),
            "design_prompt = %s" % base.q(design_en), "overrides = %s" % ov_txt, "audio_durations = %s" % durs,
            "uso = %s" % base.q(uso), "status = %s" % base.q(status), "display_name = %s" % base.q(name),
            "design_pt = %s" % base.q(design_pt), "pitch = %s" % base.q(pitch), "rhythm = %s" % base.q(rhythm),
            "dialect = %s" % base.q(dialect), "fx_pitch = %s" % fxp, "fx_speed = %s" % fxs,
            "exclusive_lines = %s" % excl, "suggested_for = %s" % base.q(sug), "direction_pt = %s" % base.q(direction)])
    print("T375_VOICES chefe=%d rival=%d" % (sum(1 for v in VOICES if v[1] == "chefe"), sum(1 for v in VOICES if v[1] == "rival")))


if __name__ == "__main__":
    main()
