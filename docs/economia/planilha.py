# -*- coding: utf-8 -*-
"""T-432: planilha .xlsx SEM openpyxl (o PC nao tem): o .xlsx e um zip de XML; aqui vai o minimo que o Excel e o
LibreOffice abrem (texto em linha, numeros, cabecalho em negrito, primeira linha congelada)."""
import zipfile
from xml.sax.saxutils import escape


def _col(i):
    s = ""
    i += 1
    while i:
        i, r = divmod(i - 1, 26)
        s = chr(65 + r) + s
    return s


def _sheet(rows):
    out = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
           '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">',
           '<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
           '</sheetView></sheetViews><sheetData>']
    for r, row in enumerate(rows):
        cells = []
        for c, v in enumerate(row):
            ref = f"{_col(c)}{r + 1}"
            st = ' s="1"' if r == 0 else ""
            if isinstance(v, bool):
                v = "sim" if v else "nao"
            if isinstance(v, (int, float)) and not isinstance(v, bool):
                cells.append(f'<c r="{ref}"{st}><v>{v}</v></c>')
            elif v is None or v == "":
                continue
            else:
                cells.append(f'<c r="{ref}" t="inlineStr"{st}><is><t>{escape(str(v))}</t></is></c>')
        out.append(f'<row r="{r + 1}">' + "".join(cells) + "</row>")
    out.append("</sheetData></worksheet>")
    return "".join(out)


def gravar(path, abas):
    """abas: [(nome, [linha0 = cabecalho, linha1, ...])]"""
    ct = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
          '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">',
          '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>',
          '<Default Extension="xml" ContentType="application/xml"/>',
          '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>',
          '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>']
    wb = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
          '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
          'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>']
    rels = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">']
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        for i, (nome, rows) in enumerate(abas, 1):
            z.writestr(f"xl/worksheets/sheet{i}.xml", _sheet(rows))
            ct.append(f'<Override PartName="/xl/worksheets/sheet{i}.xml" '
                      'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>')
            wb.append(f'<sheet name="{escape(nome[:31])}" sheetId="{i}" r:id="rId{i}"/>')
            rels.append(f'<Relationship Id="rId{i}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" '
                        f'Target="worksheets/sheet{i}.xml"/>')
        n = len(abas) + 1
        rels.append(f'<Relationship Id="rId{n}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>')
        z.writestr("[Content_Types].xml", "".join(ct) + "</Types>")
        z.writestr("_rels/.rels", '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                   '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
                   '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
                   'Target="xl/workbook.xml"/></Relationships>')
        z.writestr("xl/workbook.xml", "".join(wb) + "</sheets></workbook>")
        z.writestr("xl/_rels/workbook.xml.rels", "".join(rels) + "</Relationships>")
        z.writestr("xl/styles.xml", '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                   '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
                   '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
                   '<fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills>'
                   '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
                   '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
                   '<cellXfs count="2"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
                   '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs>'
                   '</styleSheet>')


def _tab(dicts):
    if not dicts:
        return [["(vazio)"]]
    keys = list(dicts[0].keys())
    return [keys] + [[d.get(k) for k in keys] for d in dicts]


def _flat(prefix, v, out):
    if isinstance(v, dict):
        for k, x in v.items():
            _flat(f"{prefix}.{k}" if prefix else k, x, out)
    else:
        out[prefix] = v if not isinstance(v, list) else ", ".join(str(a) for a in v)


def gerar(path, resumo, plano, precos, sens, series, params, med):
    par_rows = [["parametro", "hoje (atual)", "proposta"]]
    fa, fp = {}, {}
    _flat("", params["cenarios"]["atual"], fa)
    _flat("", params["cenarios"]["proposta"], fp)
    for k in fp:
        if not k.startswith("_"):
            par_rows.append([k, fa.get(k, ""), fp[k]])
    perf = [["perfil"] + list(params["perfis"]["casual"].keys())]
    for n, p in params["perfis"].items():
        perf.append([n] + list(p.values()))
    medrows = [["medida", "valor"]]
    for k, v in med.items():
        if k == "zonas":
            for z, s in v.items():
                medrows.append([f"zona {z}: chance de quebrar", round(s["p_quebra"], 3)])
                medrows.append([f"zona {z}: desgaste medio", round(s["desgaste"], 3)])
        elif isinstance(v, dict):
            for z, s in v.items():
                medrows.append([f"{k} {z}", round(s, 3)])
        else:
            medrows.append([k, round(v, 3) if isinstance(v, float) else v])
    abas = [("Marcos", _tab(plano)), ("Precos atual x proposta", _tab(precos)), ("Sensibilidade 20pct", _tab(sens)),
            ("Parametros", par_rows), ("Perfis", perf), ("Medicao Godot", medrows)]
    for (cen, pf), s in series.items():
        abas.append((f"Dia {cen} {pf}", _tab(s)))
    gravar(path, abas)
