# Créditos do mapa da Campanha (T-313)

O mapa "Escolha a rodovia" da tela de Campanha é uma textura **nossa**, feita por código a partir de **dados públicos**.
Nada foi copiado do jogo original (nem desenho, nem cores, nem traçado de rotas).

| Uso | Dado | Origem | Licença |
| --- | --- | --- | --- |
| Contorno da costa e das ilhas | Natural Earth 1:10m Physical Vectors, "Land" (`ne_10m_land.geojson`) | naturalearthdata.com (cópia em github.com/nvkelso/natural-earth-vector) | Domínio público |
| Relevo da terra | SRTM e GMTED2010 (U.S. Geological Survey / NASA), lidos dos "Terrain Tiles" (formato terrarium) | registry.opendata.aws/terrain-tiles (Tilezen / Mapzen) | Domínio público (EUA); crédito pedido: "SRTM and GMTED2010 terrain data courtesy of the U.S. Geological Survey" |
| Profundidade do mar | ETOPO1 (NOAA) nos mesmos ladrilhos | registry.opendata.aws/terrain-tiles | Domínio público (EUA); crédito: "Global ETOPO1 terrain data U.S. National Oceanic and Atmospheric Administration" |
| Posição das cidades | coordenadas geográficas públicas (fato geográfico) | — | — |

Texto de créditos sugerido para a tela de créditos do jogo:

> Mapa: Natural Earth (domínio público). Relevo: SRTM e GMTED2010, cortesia do U.S. Geological Survey; ETOPO1,
> NOAA; ladrilhos Terrain Tiles (Tilezen/Mapzen, AWS Open Data).

## Como foi feito (reexecutável)

1. `python -I tools/fetch_map_t313.py` baixa o `.geojson` e só os ladrilhos das duas vistas para
   `blender/renders/t313_src/` (fora do Git, ~15 MB).
2. `blender -b --factory-startup -P blender/scripts/build_t313_map.py` (numpy): mosaico dos ladrilhos → altitude em
   metros, reprojeção para uma grade lon/lat (equirretangular, cos 36°), costa do Natural Earth rasterizada com
   antisserrilhado, sombreamento do relevo (luz do noroeste, exagero vertical 9× no Japão e 3,2× em Kantō), terra
   verde-marrom pela altitude com neve no alto, mar azul pela profundidade, água rasa clara na costa, linha da costa
   creme e um leve granulado. Saída `game/assets/ui/map/{japan,kanto}_relief.png` + `.json` com os limites.
3. Importação: VRAM (ETC2 no celular) + mipmaps (`bash tools/import_textures_3d.sh game/assets/ui/map`). Peso no APK:
   0,99 MB as duas.

As placas azuis das regiões (Tōhoku, Kan-etsu, Chūō, Tōmei, Kansai, Kantō) são desenhadas pelo jogo em romaji
(sem escrita japonesa na interface, T-309).
