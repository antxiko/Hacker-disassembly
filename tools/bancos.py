#!/usr/bin/env python3
"""Traza el cartucho entero. Todo el codigo vive en los bancos 0 (0x4000) y 1 (0x8000): una llamada a la otra ventana va
siempre al otro de los dos, porque los bancos de datos se quitan antes de volver (tools/cartucho.py). Se repite hasta
que no aparece ninguna entrada nueva.

Uso:  bancos.py            traza y escribe work/<mod>.{blocks,trace.json} y work/<mod>.auto.entries
      bancos.py externos   los destinos fuera de la ROM (BIOS, RAM)
      bancos.py ciegos     los saltos indirectos
"""
import json
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402
import z80trace as Z  # noqa: E402


def rom():
    with open(os.path.join(RAIZ, "hacker.rom"), "rb") as f:
        return f.read()


def bytes_de(d, m):
    a, n, _ = C.MODULOS[m]
    return d[a:a + n]


def lee_entradas(ruta):
    ents, saltos, ajenos = [], {}, set()
    if not os.path.exists(ruta):
        return ents, saltos, ajenos
    for ln in open(ruta, encoding="utf-8"):
        ln = ln.split("#")[0].strip()
        if not ln:
            continue
        p = ln.split()
        if p[0].lower() == "!skip":
            saltos[int(p[1], 0)] = int(p[2], 0)
        elif p[0].lower() == "!ajeno":
            ajenos.add(int(p[1], 0))
        else:
            ents.append(int(p[0], 0))
    return ents, saltos, ajenos


def lee_nocode(ruta):
    out = []
    if os.path.exists(ruta):
        for ln in open(ruta, encoding="utf-8"):
            ln = ln.split("#")[0].strip()
            if ln:
                a, b = ln.split()[:2]
                out.append((int(a, 0), int(b, 0)))
    return out


def dueno(dst):
    """El modulo que lleva la direccion dst; None si es BIOS o RAM."""
    return "b00" if 0x4000 <= dst < 0x8000 else "b01" if 0x8000 <= dst < 0xC000 else None


def traza(d, m, extra, datos=()):
    org = C.MODULOS[m][2]
    ents, saltos, ajenos = lee_entradas(os.path.join(RAIZ, "src", "%s.entries" % m))
    nocode = lee_nocode(os.path.join(RAIZ, "src", "%s.nocode" % m)) + list(datos)
    t = Z.Tracer(bytes_de(d, m), org, nocode=nocode, saltos=saltos, ajenos=ajenos)
    t.trace(ents + sorted(extra))
    return t


def todo():
    d = rom()
    extra = {m: set() for m in C.ORDEN}
    datos = {m: set() for m in C.ORDEN}
    for m, a, n in C.TABLAS:
        datos[m].add((a, a + 2 * n))
        for i in range(n):
            o = C.MODULOS[m][0] + a - C.MODULOS[m][2] + 2 * i
            w = d[o] | d[o + 1] << 8
            if dueno(w):
                extra[dueno(w)].add(w)
    while True:
        ts = {m: traza(d, m, extra[m], datos[m]) for m in C.ORDEN}
        nuevas = 0
        for m in C.ORDEN:
            for pc, dst in ts[m].externos:
                dm = dueno(dst)
                if dm and dm != m and dst not in extra[dm]:
                    extra[dm].add(dst)
                    nuevas += 1
        if not nuevas:
            return d, ts, extra, datos


def main(argv):
    d, ts, extra, datos = todo()
    if len(argv) > 1 and argv[1] == "externos":
        for m in C.ORDEN:
            for pc, dst in sorted(ts[m].externos):
                if not 0x4000 <= dst < 0xC000:
                    print("%s:%04X -> %04X" % (m, pc, dst))
        return
    if len(argv) > 1 and argv[1] == "ciegos":
        for m in C.ORDEN:
            for a, k in ts[m].blind:
                print("%s:%04X %s" % (m, a, k))
        return
    for m in C.ORDEN:
        t = ts[m]
        pre = os.path.join(RAIZ, "work", m)
        with open(pre + ".auto.entries", "w") as f:
            for a in sorted(extra[m]):
                f.write("%#06x  # llamada desde otro modulo\n" % a)
        bl = t.blocks()
        Z.write_z80dasm_blocks(bl, pre + ".blocks")
        r = t.report()
        with open(pre + ".trace.json", "w") as f:
            json.dump(dict(report=r, entries=sorted(t.entries), blind=[[hex(a), k] for a, k in t.blind],
                           params=[[a, b2] for a, b2 in t.params], externos=[[a, b2] for a, b2 in t.externos],
                           blocks=[[k, a, b2] for k, a, b2 in bl]), f, indent=1)
        print("%-6s org %#06x  codigo %5d (%5.1f %%)  ciegos %d  entradas de fuera %d" % (
            m, C.MODULOS[m][2], r["code_bytes"], r["coverage"] * 100, r["blind_jumps"], len(extra[m])))


if __name__ == "__main__":
    main(sys.argv)
