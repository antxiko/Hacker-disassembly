#!/usr/bin/env python3
"""Coteja lo que dibuja tools/dibuja.py desde la ROM con la VRAM del cartucho ejecutado (tools/maquina.c), a lo largo de la partida entera.

Uso:  coteja.py      lista cada cotejo con sus puntos distintos; sale con 1 si hay alguno
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dibuja as D  # noqa: E402
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402
import texto as T  # noqa: E402

TODO = []


def vram(m, x, y, an, al, pagina=0):
    """Indices de color de 4 bits."""
    out = []
    for j in range(al):
        a = pagina * 0x8000 + (y + j) * 128
        f = [v for c in m.vram[a:a + 128] for v in (c >> 4, c & 15)]
        out.append(f[x:x + an])
    return out


def vram2(m):
    """SCREEN 6: 512 x 212, 2 bits."""
    return [[c >> k & 3 for c in m.vram[y * 128:y * 128 + 128] for k in (6, 4, 2, 0)] for y in range(212)]


def distintos(a, b):
    assert len(a) == len(b) and len(a[0]) == len(b[0]), (len(a), len(b), len(a[0]), len(b[0]))
    return sum(x != y for f, g in zip(a, b) for x, y in zip(f, g))


def di(nombre, a, b):
    n = distintos(a, b)
    TODO.append((nombre, len(a) * len(a[0]), n))
    print("%-58s %7d puntos  %5d distintos" % (nombre, len(a) * len(a[0]), n), flush=True)
    return n


def foto_indices(m, pal):
    """Lo que se ve, en colores RGB de la ventana (con sprites)."""
    im = m.foto()
    return [[im.getpixel((x, y)) for x in range(88, 168)] for y in range(22, 78)]


def portadas():
    m = M.Maquina()
    m.tecla()
    m.hasta(0x6C9E, tope=3000)
    di("creditos", D.creditos(), vram(m, 0, 0, 256, 212))
    m.hasta(0x6CC8)
    di("portada", D.portada(), vram(m, 0, 0, 256, 212))


def laser():
    j = J.Jugador()
    j.portada()
    j.escribe("PERRO")
    j.escribe("H")
    j.escribe("PERRO")
    j.hasta(lambda: j.m.b(0xC307) == 4 and j.texto_acabado(), 12000)
    j.insiste("RETURN", lambda: j.m.b(0xC307) == 5)
    j.hasta(j.texto_acabado, 6000)
    di("prueba del laser", F.puntos4(F.dibujo(0x0E), 256), vram(j.m, 0, 0, 256, 120))


def panel_quieto(m, nombre, juego=0):
    r = m.b(0xC2ED)
    a = D.panel(r, juego, m.b(0xC31E), m.b(0xC797) != 0)
    b = vram(m, 0, 0, 256, 101)
    x, y, an, al = D.VENTANA
    for q in (a, b):                                  # la ventana se mira aparte
        for j in range(y, y + al):
            q[j][x:x + an] = [0] * an
    return di(nombre, a, b)


class Partida(J.Jugador):
    """La partida de siempre, parandose a comparar."""

    def ve_a(self, sitio):
        super().ve_a(sitio)
        m = self.m
        di("panel bajo %s" % J.R.NOMBRES[sitio], *self._panel(0))
        if not m.b(0xC370):
            di("mapa y relojes, hora %d" % m.b(0xC2F2), D.relojes(m.b(0xC2F2)) , vram(m, 50, 112, 160, 16))
            a, b = D.mapa(m.b(0xC2F2)), vram(m, 50, 128, 160, 72)
            # las casillas andadas llevan una raya de color 1 en lugar de la suya
            f, c = divmod(m.w(0xC378) - 0xC173, 40)
            for q in (a, b):
                for j in range(8):
                    for i in range(4):
                        q[f * 8 + j][c * 4 + i] = 0
            di("mapa", a, b)

    def _panel(self, juego):
        m = self.m
        a, b = D.panel(m.b(0xC2ED), juego, m.b(0xC31E), m.b(0xC797) != 0), vram(m, 0, 0, 256, 101)
        x, y, an, al = D.VENTANA
        for q in (a, b):
            for j in range(y, y + al):
                q[j][x:x + an] = [0] * an
        return a, b

    def sube(self):
        super().sube()
        m, s = self.m, self.m.b(0xC329)
        self.hasta(self.frase_acabada, 4000)
        m.pinta()
        m.corre(130)                                  # la persiana de los botones: 120 pasos
        m.pinta(False)
        n = J.R.NOMBRES[s]
        noche = bool(m.b(0xC2F4) & 0x80)
        cam = m.b(0xC32A)
        di("decorado de %s%s" % (n, " de noche" if noche else ""), D.calle(s, cam, infra=noche), vram(m, 88, 22, 80, 56))
        pal = [tuple((m.pal[c] >> k & 7) * 255 // 7 for k in (3, 6, 0)) for c in range(16)]
        q = D.calle(s, cam, m.b(0xC2FA), m.b(0xC5F3), noche, m.b(0xC2FB))
        di("espia en %s" % n, [[pal[v] for v in f] for f in q], foto_indices(m, pal))
        di("panel de la charla en %s" % n, *self._panel(1))

    def da(self, objeto):
        m = self.m
        v = self.insiste

        def con_documento(k, que, *a, **b):
            if b.get("nombre") == "el documento":
                self.hasta(lambda: m.w(0xC2DC) == 0xAB06 and m.vr[1] & 0x40 and m.vr[0] & 0x0E == 8, 900, "el documento no se pinta")
                t = [s for s in range(12) if m.b(0xC361 + s) and s not in (6, 9)]
                di("documento con %d trozos" % len(t), D.documento(t), vram2(m))
            return v(k, que, *a, **b)
        self.insiste = con_documento
        super().da(objeto)
        self.insiste = v


def partida():
    j = Partida()
    j.portada()
    j.entra()
    j.rescate()
    di("noticia del final", D.noticia(sobra=j.m.trozo(0xCE3E, 2)), vram2(j.m))


def main():
    portadas()
    laser()
    partida()
    mal = sum(n for _, _, n in TODO)
    print("%d cotejos, %d puntos, %d distintos" % (len(TODO), sum(t for _, t, _ in TODO), mal))
    return 1 if mal else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
