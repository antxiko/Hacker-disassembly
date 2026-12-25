#!/usr/bin/env python3
"""Anota lo que ya esta identificado, en todas las instrucciones donde aparece:

- RUTINAS: cada `call`/`jp` a una rutina con nombre (directiva L de lo escrito a mano) lleva su nombre y la primera
  frase de lo que hace, con el banco si es de otro (b00 en 0x4000, b01 en 0x8000).
- PARAMETROS: el `ld` del registro que se le pasa a una rutina conocida (PARAMS), en las 4 instrucciones de antes.
- FICHA: cada `(ix+n)` / `(iy+n)` con el nombre del campo, en los tramos de RANGOS donde se sabe a que apunta.
- RAM: cada direccion de VARIABLES que aparece como operando.
- HL: lo que hay en (HL) cuando HL apunta a una variable conocida, y las tablas con nombre que se cargan en un registro.
- MODISMOS: secuencias que se repiten igual y hacen siempre lo mismo.

Lo escrito a mano va en src/bNN.mano; --escribe compone src/bNN.notes = src/bNN.mano + una seccion con los
automaticos. Donde ya hay un comentario a mano (una C en el .mano) no pone nada.

Uso:  anota.py           cuenta los que pondria en cada banco
      anota.py --escribe  y los escribe
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402
import variables as V  # noqa: E402
import ver  # noqa: E402

INI = "# --- AUTO (tools/anota.py): no tocar a mano, se reescribe ---"
RE_IX = re.compile(r"\((i[xy])([+-])0?([0-9a-f]+)h\)")
RE_DIR = re.compile(r"\b0?([0-9a-f]{4})h\b")
RE_LDP = re.compile(r"^ld (a|b|c|d|e|h|l|hl|de|bc|ix|iy),0?([0-9a-f]{1,4})h$")
RE_SALTO = re.compile(r"^(call|jp|jr|djnz)\s+(?:(?:n?z|n?c|p[oe]?|m),)?(\w+)$")


def notas(b):
    mano = os.path.join(RAIZ, "src", "b%02X.mano" % b)
    lineas = open(mano, encoding="utf-8").read().splitlines() if os.path.exists(mano) else []
    return os.path.join(RAIZ, "src", "b%02X.notes" % b), lineas


def nombres():
    """{(banco, dir): (nombre, primera frase)} de todas las L a mano."""
    out = {}
    for b in C.BANCOS:
        for ln in notas(b)[1]:
            p = ln.split(None, 3)
            if len(p) >= 3 and p[0] == "L":
                desc = p[3] if len(p) > 3 else ""
                out[(b, int(p[1], 0))] = (p[2], re.split(r"[:;(]", desc)[0].strip()[:70])
    return out


def campos(b, ad):
    for bb, desde, hasta, fix, fiy in V.RANGOS:
        if bb == b and desde <= ad < hasta:
            return fix, fiy
    return V.FICHA_IX.get(b), V.FICHA_IY.get(b)


def banco_destino(b, dst):
    return 0 if 0x4000 <= dst < 0x8000 else 1 if 0x8000 <= dst < 0xC000 else None


def tablas_con_nombre():
    """{direccion: "nombre: que es"} de las D de los bancos 0 y 1."""
    out = {}
    for b in (0, 1):
        for ln in notas(b)[1]:
            p = ln.split(None, 4)
            if len(p) == 5 and p[0] == "D":
                out[int(p[1], 0)] = "%s: %s" % (p[3], re.split(r"[:;(]", p[4])[0].strip()[:80])
    return out


def propuestas(b, nom):
    por_nombre = {n: (bb, a) for (bb, a), (n, _) in nom.items()}
    ruta, lineas = notas(b)
    hechos = set()
    for ln in lineas:
        p = ln.split(None, 2)
        if len(p) >= 2 and p[0] == "C":
            hechos.add(int(p[1], 0))
    lin = [x for x in ver.lineas(b) if x[0] is not None]
    out = {}
    for i, (ad, ins, _c) in enumerate(lin):
        if ad in hechos:
            continue
        txt = None
        mm = RE_SALTO.match(ins)
        if mm:
            t = mm.group(2)
            dst = bd = None
            if re.match(r"^L_[0-9A-F]{4}$", t):
                dst = int(t[2:], 16)
            elif re.match(r"^0?[0-9a-f]{4}h$", t):
                dst = int(t.rstrip("h"), 16)
            elif t in por_nombre:
                bd, dst = por_nombre[t]
            if dst is not None and bd is None:
                bd = banco_destino(b, dst)
            if dst is not None and dst in V.BIOS:
                txt = V.BIOS[dst]
            nm = nom.get((bd, dst)) if dst is not None else None
            if nm:
                txt = nm[0] + (": " + nm[1] if nm[1] else "")
                if bd != b and bd not in (0,):
                    txt = "b%02X " % bd + txt
        if txt is None:
            m = RE_IX.search(ins)
            if m:
                fix, fiy = campos(b, ad)
                dd = fix if m.group(1) == "ix" else fiy
                n = int(m.group(3), 16) * (1 if m.group(2) == "+" else -1)
                if dd and n in dd:
                    txt = "%+d %s" % (n, dd[n]) if n < 0 else "+0x%02X %s" % (n, dd[n])
        if txt is None:
            locales = {}
            for bb, desde, hasta, dic in V.VARIABLES_TRAMO:
                if bb == b and desde <= ad < hasta:
                    locales = dic
                    break
            for m in RE_DIR.finditer(ins):
                v = int(m.group(1), 16)
                nombre = locales.get(v, V.VARIABLES.get(v))
                if nombre and not ins.startswith(("jp", "call", "jr", "djnz")):
                    txt = "0x%04X %s" % (v, nombre)
                    break
        if txt:
            out[ad] = txt
    # bits de las variables de marcas
    hl = va = None
    for ad, ins, _c in lin:
        g = re.match(r"^(bit|set|res) ([0-7]),(\(hl\)|a)$", ins)
        if g:
            v = hl if g.group(3) == "(hl)" else va
            bs = V.BITS.get(v, ())
            n = int(g.group(2))
            if n < len(bs) and bs[n] and ad not in hechos and ad not in out:
                out[ad] = ("%s" if g.group(1) != "res" else "ya no: %s") % bs[n]
            continue
        g = re.match(r"^ld (hl|a),\(?0?([0-9a-f]{4})h\)?$", ins)
        if g and (g.group(1) == "a") == ("(" in ins):
            if g.group(1) == "hl":
                hl = int(g.group(2), 16)
            else:
                va = int(g.group(2), 16)
            continue
        if ins == "ld a,(hl)":
            va = hl
        elif re.match(r"^(inc|dec|add|pop) hl|^ld [hl],|^ex ", ins):
            hl = None
        elif re.match(r"^(call|jp|jr|ret)$|^call|^(xor|sub|add|adc|sbc|rlca|rrca|rla|sla|srl|inc a|dec a|cp|pop af)", ins):
            if not ins.startswith("cp"):
                va = None
            if ins.startswith("call"):
                hl = None
    # lo que apunta HL a una variable conocida, mientras no se pierda la cuenta; y las direcciones de las tablas con nombre
    tablas = tablas_con_nombre()
    hl = None
    for ad, ins, _c in ver.lineas(b):
        if ad is None:
            if ver.RE_ETI.match(ins):
                hl = None
            continue
        g = re.match(r"^ld (hl|de|bc|ix),0?([0-9a-f]{4})h$", ins)
        if g:
            v = int(g.group(2), 16)
            if g.group(1) == "hl":
                hl = v if v in V.VARIABLES else None
            if v in tablas and ad not in hechos and ad not in out:
                out[ad] = tablas[v]
            continue
        if hl and re.search(r"\(hl\)", ins) and ad not in hechos and ad not in out:
            out[ad] = "0x%04X %s" % (hl, V.VARIABLES[hl])
        if ins in ("inc hl", "dec hl"):
            hl = hl and (hl + (1 if ins[0] == "i" else -1))
            hl = hl if hl in V.VARIABLES else None
        elif re.match(r"^(ld [hl],|ld hl|add hl|adc hl|sbc hl|pop hl|ex |call|jp|ret$|ldir|exx)", ins):
            hl = None
    # modismos
    i = 0
    while i < len(lin):
        for pat in V.MODISMOS:
            if i + len(pat) > len(lin):
                continue
            if all(re.fullmatch(rx, lin[i + k][1]) for k, (rx, _) in enumerate(pat)):
                for k, (_, com) in enumerate(pat):
                    a2 = lin[i + k][0]
                    if com and a2 not in hechos and a2 not in out:
                        g = re.fullmatch(pat[k][0], lin[i + k][1])
                        out[a2] = com.format(*g.groups()) if g.groups() else com
                i += len(pat) - 1
                break
        i += 1
    # parametros
    for i, (ad, ins, _c) in enumerate(lin):
        m = re.match(r"^call (?:(?:n?z|n?c),)?(\w+)$", ins)
        if not m:
            continue
        quien = m.group(1)
        g = re.fullmatch(r"0?([0-9a-f]{4})h", quien)
        if g:
            quien = V.PARAMS_DIR.get(int(g.group(1), 16), quien)
        for reg, fmt in V.PARAMS.get(quien, ()):
            for k in range(i - 1, max(-1, i - 5), -1):
                a2, ins2, _ = lin[k]
                if re.match(r"^(call|jp|jr|ret|djnz)", ins2):
                    break
                mm = RE_LDP.match(ins2)
                if mm and mm.group(1) == reg:
                    v = int(mm.group(2), 16)
                    if a2 not in hechos:
                        n = fmt.count("%")
                        out[a2] = fmt % (v >> 8, v & 0xFF) if n == 2 else (fmt % v if n else fmt)
                    break
    return ruta, lineas, out


def main(argv):
    nom = nombres()
    total = 0
    for b in C.BANCOS:
        ruta, lineas, out = propuestas(b, nom)
        total += len(out)
        if out or "--escribe" in argv:
            print("b%02X: %d comentarios automaticos" % (b, len(out)))
        if "--escribe" in argv:
            with open(ruta, "w", encoding="utf-8", newline="\n") as f:
                f.write("\n".join(lineas + [INI] + ["C %#06x %s" % (a, t) for a, t in sorted(out.items())]) + "\n")
    print("total %d" % total)


if __name__ == "__main__":
    main(sys.argv)
