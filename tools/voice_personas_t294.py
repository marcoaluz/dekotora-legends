#!/usr/bin/env python
"""T-294: personality of each candidate voice beyond the timbre: way of speaking (register, slang, dialect), rhythm
(speed), how much the delivery varies (stability) and the tags of the 3 sample lines (01 shout, 17 going ahead,
30 thanks: the three lines every profile has, so Marco hears the same sentence from each person).

    python tools/voice_personas_t294.py      # writes label/settings/sample_text into cfg["candidates"] (no API call)

Only candidates already added by tools/voice_library.py --add get it. Nothing in the game data changes: the wording
here becomes the game text (tools/gen_voice_data_t276.py) only if Marco approves the new voice. No real person,
character or work is named or imitated; the personas are archetypes.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from gen_voices import load_cfg, save_cfg  # noqa: E402

# voice -> (label pt-BR, speed, stability, {line: (v3/v4 text with tags, japanese, romaji, pt-BR)})
PERSONAS = {
    "yankii_m35": ("Yankii briguento, 35 (Kanto: arrasta as vogais, enrola o R, 'gorā')", 1.06, 0.4, {
        "01": ("[shouting] どけっつってんだろ、ゴラァ！", "どけっつってんだろ、ゴラァ！", "Doke ttsutten daro, gorā!", "Mandei sair, ô!"),
        "17": ("[mockingly] わりぃなぁ、お先ぃ！", "わりぃなぁ、お先ぃ！", "Warii naa, osakii!", "Foi maaal, vou na frente!"),
        "30": ("[laughs] へっ、ありがとよぉ。助かったぜ。", "へっ、ありがとよぉ。助かったぜ。", "He', arigatō yoo. Tasukatta ze.", "Heh, valeu. Ajudou."),
    }),
    "oyaji_m60": ("Veterano de 60 ('washi', fala de velho, lento e firme)", 0.88, 0.5, {
        "01": ("[firmly] どかんか、若造！", "どかんか、若造！", "Dokan ka, wakazō!", "Sai da frente, moleque!"),
        "17": ("[calmly] すまんのう、先に行かせてもらうぞ。", "すまんのう、先に行かせてもらうぞ。", "Suman nō, saki ni ikasete morau zo.", "Desculpe, vou na frente."),
        "30": ("[warmly] ありがとよ。助かったわい。", "ありがとよ。助かったわい。", "Arigatō yo. Tasukatta wai.", "Obrigado. Ajudou."),
    }),
    "reigi_m30": ("Educado frio, 30 (keigo impecável, voz de locutor, ironia)", 1.0, 0.6, {
        "01": ("[coldly] 退いていただけますか。", "退いていただけますか。", "Doite itadakemasu ka.", "Poderia sair da frente?"),
        "17": ("[politely] 失礼、お先に。", "失礼、お先に。", "Shitsurei, osaki ni.", "Com licença, vou na frente."),
        "30": ("[politely] ありがとうございます、助かりました。", "ありがとうございます、助かりました。", "Arigatō gozaimasu, tasukarimashita.", "Muito obrigado, ajudou."),
    }),
    # 1st try with [shouting]/[loudly] went up to ~190 Hz and sat next to the rookie: gruff and low instead (T-294)
    "aniki_m40": ("Caminhoneiro de Osaka, 40 (kansai-ben, voz grossa e rude, ri alto)", 1.0, 0.5, {
        "01": ("[gruffly] どかんかい、ボケェ！", "どかんかい、ボケェ！", "Dokan kai, bokē!", "Sai da frente, seu pamonha!"),
        "17": ("[chuckles] すまんな、先行かしてもらうで。", "すまんな、先行かしてもらうで。", "Suman na, saki ikashite morau de.", "Foi mal, vou na frente."),
        "30": ("[gruffly] おおきに。ほんま助かったわ。", "おおきに。ほんま助かったわ。", "Ōkini. Honma tasukatta wa.", "Valeu. Ajudou de verdade."),
    }),
    "boss_m50": ("Vilão sombrio, 50 (grave, lento, arrogante, ri com desprezo)", 0.9, 0.5, {
        "01": ("[menacingly] どけ、雑魚が。", "どけ、雑魚が。", "Doke, zako ga.", "Sai, verme."),
        "17": ("[arrogantly] ふっ…先に行かせてもらう。", "ふっ…先に行かせてもらう。", "Fu'… saki ni ikasete morau.", "Hmph... vou na frente."),
        "30": ("[coldly] 礼を言う。助かった。", "礼を言う。助かった。", "Rei o iu. Tasukatta.", "Agradeço. Ajudou."),
    }),
    "leader_m35": ("Líder frio, 35 (monótono, frases curtas, nunca grita)", 0.95, 0.75, {
        "01": ("[coldly] どけ。", "どけ。", "Doke.", "Sai."),
        "17": ("[calmly] 先に行く。", "先に行く。", "Saki ni iku.", "Vou na frente."),
        "30": ("[calmly] 感謝する。", "感謝する。", "Kansha suru.", "Agradeço."),
    }),
    "rookie_m18": ("Novato teimoso, 18 (calouro: '-ssu', 'senpai', grita com garra)", 1.12, 0.4, {
        "01": ("[shouting] どけどけーっ！", "どけどけーっ！", "Dokedoke!", "Sai, sai da frente!"),
        "17": ("[excited] すんません先輩、お先っす！", "すんません先輩、お先っす！", "Sunmasen senpai, osaki ssu!", "Foi mal, veterano, vou na frente!"),
        "30": ("[excited] あざっす！マジ助かったっす！", "あざっす！マジ助かったっす！", "Azassu! Maji tasukatta ssu!", "Valeu demais! Ajudou muito!"),
    }),
    "anego_f30": ("Durona do comboio, 30 (manda, fala de irmã mais velha, ri alto)", 1.0, 0.45, {
        "01": ("[shouting] どきなっ！", "どきなっ！", "Dokina!", "Sai da frente!"),
        "17": ("[confident] 悪いねぇ、お先に失礼するよ。", "悪いねぇ、お先に失礼するよ。", "Warui nee, osaki ni shitsurei suru yo.", "Foi mal, vou na frente."),
        "30": ("[laughs] ありがとね、助かったよ。", "ありがとね、助かったよ。", "Arigato ne, tasukatta yo.", "Valeu, ajudou."),
    }),
    "gentle_f18": ("Tímida e gentil, 18 (keigo hesitante, gaguejo leve, voz baixa)", 0.95, 0.5, {
        "01": ("[timidly] あの…どいてください…", "あの…どいてください…", "Ano… doite kudasai…", "Hã... pode sair da frente...?"),
        "17": ("[shyly] す、すみません、お先に…！", "す、すみません、お先に…！", "Su, sumimasen, osaki ni…!", "D-desculpe, vou na frente...!"),
        "30": ("[shyly] あ、ありがとうございます…！助かりました。", "あ、ありがとうございます…！助かりました。", "A, arigatō gozaimasu…! Tasukarimashita.", "O-obrigada...! Ajudou."),
    }),
    "cool_f30": ("Serena e fria, 30 (fala baixa e por igual, pouca emoção)", 0.92, 0.75, {
        "01": ("[coldly] どいて。", "どいて。", "Doite.", "Sai."),
        "17": ("[calmly] 先に行くわ。", "先に行くわ。", "Saki ni iku wa.", "Vou na frente."),
        "30": ("[calmly] ありがとう。助かったわ。", "ありがとう。助かったわ。", "Arigatō. Tasukatta wa.", "Obrigada. Ajudou."),
    }),
}


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    cfg = load_cfg()
    n = 0
    for vid, c in cfg.get("candidates", {}).items():
        if vid not in PERSONAS:
            continue
        label, speed, stab, lines = PERSONAS[vid]
        c["label_pt"] = label
        c["voice_settings"].update({"speed": speed, "stability": stab})
        c["sample_text"] = {lid: {"v3": t[0], "ja": t[1], "romaji": t[2], "pt": t[3]} for lid, t in lines.items()}
        c.pop("tag_map", None)  # the sample text carries its own tags
        n += 1
    save_cfg(cfg)
    print("personas aplicadas: %d candidatas" % n)


if __name__ == "__main__":
    main()
