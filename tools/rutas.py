#!/usr/bin/env python3
"""El viaje mas corto que resuelve Hacker, calculado con los datos de la ROM: los tuneles (b01:9E68), los sitios (b00:5ADE), lo que quiere cada
espia (b00:54D2), los precios (b00:5489) y de quien es cada objeto (b00:6C5B).

Uso:  rutas.py     las distancias, los repartos posibles y el mejor viaje
"""
import collections
import functools
import itertools
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

PASO = ((1, -1, 0), (2, 1, 0), (4, 0, 1), (8, 0, -1))         # bit, filas, columnas: norte, sur, este, oeste
RUMBOS = "norte", "sur", "este", "oeste"
SITIOS = F.sitios()
NOMBRES = {0: "Japón", 1: "San Francisco", 2: "Nueva York", 3: "Egipto", 4: "Londres", 5: "China", 7: "India", 8: "Caribe",
           9: "Washington", 10: "Grecia", 11: "Suiza"}


def vecinos(p, prohibidas=True):
    for r, (b, df, dc) in enumerate(PASO):
        if F.tuneles(*p) & b:
            q = (p[0] + df, p[1] + dc)
            if prohibidas and q in F.PROHIBIDAS:
                continue
            if 1 <= q[0] <= 8 and 0 <= q[1] < 40:
                yield r, q


def desde(p, prohibidas=True):
    """{casilla: (distancia, anterior, rumbo)}"""
    d, cola = {p: (0, None, None)}, collections.deque([p])
    while cola:
        a = cola.popleft()
        for r, q in vecinos(a, prohibidas):
            if q not in d:
                d[q] = (d[a][0] + 1, a, r)
                cola.append(q)
    return d


def camino(p, q):
    """[(rumbo, casillas)] de p a q, el mas corto."""
    d, out = desde(p), []
    while q != p:
        _, q, r = d[q]
        out.append(r)
    return [(r, len(list(g))) for r, g in itertools.groupby(reversed(out))]


def repartos(dinero=None, cual=0):
    """[(gasto, {sitio: objeto})] con una de las siete tablas de lo que quiere cada uno (el juego usa la 0): cada objeto sirve una vez; los que se compran, a un espia que ya haya dado su trozo."""
    dinero = F.DUENOS[0] if dinero is None else dinero
    ss = [s for s in SITIOS if s != 9]
    out = []

    def prueba(i, usado, sol):
        if i == len(ss):
            # que se pueda hacer en algun orden
            hechos = set()
            while True:
                n = [s for s in ss if s not in hechos and (sol[s] == 0 or F.DUENOS[sol[s]] in hechos)]
                if not n:
                    break
                hechos |= set(n)
            if len(hechos) == len(ss):
                out.append((sum(50 if o == 0 else F.PRECIOS[o] for o in sol.values()), dict(sol)))
            return
        for o in sorted(set(F.quiere(cual, ss[i]))):
            if o not in usado:
                prueba(i + 1, usado | ({o} if o else set()), {**sol, ss[i]: o})
    prueba(0, frozenset(), {})
    return sorted(out, key=lambda t: t[0])


def viaje(sol):
    """(casillas, [sitios]) del viaje mas corto con ese reparto, acabando en Washington."""
    dist = {a: {b: desde(p)[SITIOS[b]][0] for b in SITIOS if SITIOS[b] in desde(p)} for a, p in list(SITIOS.items()) + [("s", F.SALIDA)]}
    antes = {s: (F.DUENOS[o] if o else None) for s, o in sol.items()}
    ss = frozenset(sol)

    @functools.lru_cache(None)
    def f(a, faltan):
        if not faltan:
            return dist[a][9], (9,)
        r = [(dist[a][s] + f(s, faltan - {s})[0], (s,) + f(s, faltan - {s})[1]) for s in faltan if antes[s] not in faltan and s in dist[a]]
        return min(r) if r else (10 ** 6, ())
    return f("s", ss)


def ordenes(sol):
    """{casillas: cuantos ordenes de visita distintos las gastan}, con ese reparto."""
    dist = {a: {b: desde(p)[SITIOS[b]][0] for b in SITIOS} for a, p in list(SITIOS.items()) + [("s", F.SALIDA)]}
    antes = {s: (F.DUENOS[o] if o else None) for s, o in sol.items()}

    @functools.lru_cache(None)
    def f(a, faltan):
        if not faltan:
            return collections.Counter({dist[a][9]: 1})
        c = collections.Counter()
        for s in faltan:
            if antes[s] not in faltan:
                for k, v in f(s, faltan - {s}).items():
                    c[k + dist[a][s]] += v
        return c
    return f("s", frozenset(sol))


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    import texto as T
    print("salida", F.SALIDA, "casillas a las que se llega:", len(desde(F.SALIDA)), "y sin contar las prohibidas:", len(desde(F.SALIDA, False)))
    r = repartos()
    print("repartos que se pueden hacer:", len(r), "; con el dinero que hay:", len([x for x in r if x[0] <= F.DUENOS[0]]))
    for g, s in r:
        n, v = viaje(s)
        print("%6d $  %3d casillas  %s" % (g * 100, n, " > ".join("%s (%s)" % (NOMBRES[x], T.decodifica(T.crudo(T.objeto(s[x]), (0x29, 0xFF))) if x in s else "fin") for x in v)))
    o = ordenes(r[0][1])
    print("ordenes de visita posibles: %d; los mas cortos: %s" % (sum(o.values()), sorted(o.items())[:4]))
    print("las siete tablas (solo se usa la primera):")
    for k in range(7):
        r = repartos(cual=k)
        n = [(g * 100, viaje(x)[0]) for g, x in r]
        print("  tabla %d: %s" % (k, "; ".join("%d $ y %d casillas" % x for x in n) or "no tiene solucion"))
