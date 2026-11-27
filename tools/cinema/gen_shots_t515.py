import json, os
OUT = r"D:\DEV\dekotora-legends\dekotora-legends\tools\cinema\shots"
S = {}
def race(name, **k):
    d = {"name": name, "scene": "race", "hud": True, "seed": 7, "event_seed": 11, "pre_s": 0.0}
    d.update(k); S[name] = d
race("a01_noite_costa", title="Corrida noturna na costa: combo, ultrapassagens, farol alto, buzina e batida com dano",
     route="kanto_1_coast", climate="night", truck="hero", start_m=1400, start_speed=24, duration_s=32, no_events=True,
     cameras=[{"at":0,"cam":"chase"},{"at":5,"cam":"tele_rear","side":1},{"at":9,"cam":"chase"},
              {"at":13,"cam":"front_low","side":1},{"at":20,"cam":"side_low","side":1},{"at":24,"cam":"drone","side":-1,"blend":1.0},
              {"at":28,"cam":"chase","blend":0.8}],
     events=[{"at":1,"do":"horn","dur":1.0},{"at":3,"do":"lane","to":"left"},{"at":6,"do":"lane","to":"right"},
             {"at":8,"do":"lane","to":"right"},{"at":10,"do":"passing","dur":2.0},{"at":14,"do":"crash","ahead_m":70,"dur":5.5},
             {"at":23,"do":"lane","to":"left"},{"at":26,"do":"horn","dur":1.2}])
race("a02_dia_montanha", title="Dia na montanha, entrada do tunel com buzina",
     route="kanto_3_mountain", climate="day", truck="hero", start_m=450, start_speed=22, duration_s=26,
     cameras=[{"at":0,"cam":"roadside","ahead":80,"side":1,"h":1.3},{"at":6,"cam":"chase"},{"at":11,"cam":"crane","side":-1},
              {"at":15,"cam":"chase"},{"at":21,"cam":"hero","side":1}],
     events=[{"at":2,"do":"lane","to":"left"},{"at":7,"do":"lane","to":"right"},{"at":14.5,"do":"horn","dur":1.5},
             {"at":18,"do":"passing","dur":1.5}])
race("a03_entardecer_ponte", title="Entardecer na costa, ponte",
     route="kanto_1_coast", climate="dusk", truck="hero", start_m=2150, start_speed=24, duration_s=22,
     cameras=[{"at":0,"cam":"side_low","side":1},{"at":7,"cam":"drone","side":1},{"at":13,"cam":"chase"},{"at":17,"cam":"orbit","speed":1.2}],
     events=[{"at":3,"do":"lane","to":"left"},{"at":9,"do":"horn","dur":1.0}])
race("a04_chuva_viaduto_tunel", title="Noite com chuva e raios no viaduto, tunel",
     route="kanto_2_viaduct", climate="night_rain", truck="hero", start_m=650, start_speed=22, duration_s=30,
     args=["--strike-at=4.5"],
     cameras=[{"at":0,"cam":"chase"},{"at":6,"cam":"tele_rear","side":-1},{"at":11,"cam":"roadside","ahead":90,"side":-1,"h":1.4},
              {"at":16,"cam":"chase"},{"at":23,"cam":"cockpit"},{"at":27,"cam":"chase"}],
     events=[{"at":2,"do":"lane","to":"right"},{"at":8,"do":"passing","dur":1.5},{"at":15.5,"do":"horn","dur":1.2}])
race("a05_chuva_montanha_tunel", title="Noite com chuva na montanha, tunel",
     route="kanto_3_mountain", climate="night_rain", truck="hero", start_m=1800, start_speed=22, duration_s=22,
     cameras=[{"at":0,"cam":"drone","side":1},{"at":7,"cam":"chase"},{"at":12,"cam":"side_low","side":-1},{"at":18,"cam":"chase"}],
     events=[{"at":4,"do":"lane","to":"left"},{"at":10,"do":"horn","dur":1.2}])
race("a06_cabine", title="Dentro da cabine com o painel, noite no viaduto",
     route="kanto_2_viaduct", climate="night", truck="hero", start_m=300, start_speed=22, duration_s=20,
     cameras=[{"at":0,"cam":"cockpit"}],
     events=[{"at":3,"do":"lane","to":"left"},{"at":7,"do":"horn","dur":1.0},{"at":10,"do":"lane","to":"right"},{"at":14,"do":"passing","dur":1.5}])
for nm, st, title in [("a07_duelo_chefe1", "f01", "Duelo com o chefe 1 (Daigo Tanaka): abertura, guardiao, largada"),
                      ("a08_duelo_chefe5", "f05", "Duelo com o chefe 5 (Miyuki Kanzaki): abertura, guardiao, largada"),
                      ("a09_duelo_daichi", "f12", "Duelo com o chefe 7 (Daichi Shirogane): abertura, guardiao, largada")]:
    race(nm, title=title, stage=st, route=("kanto_1_coast" if st == "f05" else "kanto_3_mountain"), truck="hero", intro="full", start="open",
         duration_s=19, cameras=[{"at":0,"cam":"chase"}], events=[{"at":2,"do":"horn","dur":1.0}])
race("a10_quatro_caminhoes", title="Corrida com 4 caminhoes (SIMULACAO com bots: o multiplayer real precisa de 2 janelas + servidor)",
     route="kanto_1_coast", climate="night", quick=True, truck="hero", pre_s=2.0, duration_s=20,
     cameras=[{"at":0,"cam":"chase"},{"at":6,"cam":"drone","side":1},{"at":12,"cam":"tele_rear","side":-1},{"at":16,"cam":"chase"}],
     events=[{"at":4,"do":"lane","to":"left"},{"at":9,"do":"passing","dur":1.5}])
race("a11_frete_corrida", title="Frete: corrida da rota r03 (prazo no HUD)", route="kanto_2_viaduct", truck="hero",
     args=["--froute=r03"], pre_s=2.0, duration_s=16,
     cameras=[{"at":0,"cam":"chase"},{"at":8,"cam":"side_low","side":1},{"at":12,"cam":"chase"}],
     events=[{"at":5,"do":"lane","to":"left"}])
race("a12_resultado", title="Tela de resultado (vitoria, recibo do frete)", route="kanto_1_coast", climate="dusk",
     truck="hero", start="open", duration_s=11, args=["--demo=result"], cameras=[])
S["m01_menu_parada"] = {"name":"m01_menu_parada","scene":"menu","title":"Menu principal: parada 24h com a camera passeando",
    "truck":"boss_geisha:2","duration_s":28,"settle_s":2.5,"args":["--no-signature"],
    "events":[{"at":1,"do":"horn"},{"at":4,"do":"focus","id":"campaign"},{"at":9,"do":"focus","id":"freight"},
              {"at":14,"do":"focus","id":"garage"},{"at":19,"do":"focus","id":"multiplayer"},{"at":24,"do":"focus","id":"quick"}]}
S["m02_mercado_fretes"] = {"name":"m02_mercado_fretes","scene":"menu","title":"Mercado de fretes (10 rotas, folha com recibo)",
    "truck":"boss_geisha:2","duration_s":10,"settle_s":3.0,"args":["--no-signature","--screen=market"],"events":[]}
S["m03_campanha_dialogo"] = {"name":"m03_campanha_dialogo","scene":"menu","title":"Campanha: dialogo antes do chefe",
    "truck":"keep","duration_s":12,"settle_s":2.5,"args":["--no-signature","--screen=campaign","--campaign-demo=chefe","--campaign-dialog=intro"],"events":[]}
S["g01_montagem"] = {"name":"g01_montagem","scene":"garage","title":"Clipe: montando um caminhao do zero na garagem",
    "truck":"factory","money":3000000,"fame":400,"duration_s":38,"settle_s":1.0,"quiet_mechanic":True,
    "events":[
      {"at":0.3,"do":"tab","tab":"model","sub":"cab"},{"at":1.4,"do":"cab","id":"flat_wide"},
      {"at":3.0,"do":"sub","sub":"body"},{"at":3.9,"do":"body","id":"longo"},
      {"at":5.4,"do":"tab","tab":"parts","sub":"paint"},{"at":6.2,"do":"paint","part":"body","hex":"#1d3f8a"},
      {"at":7.0,"do":"paint","part":"cab","hex":"#e9eef5"},
      {"at":8.2,"do":"slot","slot":"andon"},{"at":8.8,"do":"preview","id":"deck_cyan_frame"},{"at":9.6,"do":"buy","id":"deck_cyan_frame"},
      {"at":10.6,"do":"slot","slot":"visor"},{"at":11.2,"do":"preview","id":"visor_chrome_louver"},{"at":12.0,"do":"buy","id":"visor_chrome_louver"},
      {"at":13.0,"do":"slot","slot":"front_bumper"},{"at":13.6,"do":"preview","id":"fb_deck_neon"},{"at":14.4,"do":"buy","id":"fb_deck_neon"},
      {"at":15.4,"do":"slot","slot":"underglow"},{"at":16.0,"do":"preview","id":"underglow_tube"},{"at":16.8,"do":"buy","id":"underglow_tube"},
      {"at":17.8,"do":"slot","slot":"exhaust_stacks"},{"at":18.4,"do":"preview","id":"stack_neon_twin"},{"at":19.2,"do":"buy","id":"stack_neon_twin"},
      {"at":20.2,"do":"slot","slot":"mural"},{"at":20.8,"do":"preview","id":"mural_hoo"},{"at":21.6,"do":"buy","id":"mural_hoo"},
      {"at":23.0,"do":"night","on":True},{"at":24.0,"do":"view","view":"default"},{"at":25.0,"do":"ui","on":False},
      {"at":26.0,"do":"spin","speed":30.0}]}
for n, d in S.items():
    with open(os.path.join(OUT, n + ".json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(d, f, ensure_ascii=False, indent=1)
print(len(S), "roteiros")
