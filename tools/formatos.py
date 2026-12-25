"""Los formatos de Hacker, leidos de la ROM: transcripcion de las rutinas que los usan. Sin PIL ni numpy.

  - dibujos comprimidos: b01:8D77 (n y un byte repetido; 0x80 + n y n bytes; 0 acaba), tablas b01:8E4C y b01:8E5E
  - decorados y fotogramas: 256 x 56 puntos, 4 bits por punto (SCREEN 5), el nibble alto a la izquierda
  - letras: b01:8774, 8 x 8; las del documento, b01:AB06; las de la noticia, b01:B78E
  - paletas: rojo y azul en un byte, verde en el otro (0 a 7)
"""
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def rom():
    with open(os.path.join(RAIZ, "hacker.rom"), "rb") as f:
        return f.read()


D = rom()


def by(b, a):
    """El byte de la direccion a del banco b."""
    return D[b * 0x4000 + a - (0x8000 if b == 1 else 0x4000)]


def pal(b, a):
    return by(b, a) | by(b, a + 1) << 8


def trozo(b, a, n):
    o = b * 0x4000 + a - (0x8000 if b == 1 else 0x4000)
    return D[o:o + n]


def c1(a):
    """Bancos 0 y 1, los de casa."""
    return D[a - 0x4000]


def p1(a):
    return c1(a) | c1(a + 1) << 8


def abre(b, a):
    """(bytes, direccion del final) del dibujo comprimido: b01:8D77."""
    out = bytearray()
    while True:
        n = by(b, a)
        a += 1
        if n == 0:
            return bytes(out), a
        if n & 0x80:
            out += trozo(b, a, n & 0x7F)
            a += n & 0x7F
        else:
            out += bytes([by(b, a)]) * n
            a += 1


BANCO_DIBUJO = [c1(0x8E4C + i) for i in range(18)]
DONDE_DIBUJO = [p1(0x8E5E + 2 * i) for i in range(18)]
QUE_DIBUJO = {0: "tunel", 1: "pared", 2: "sitio 0", 3: "sitio 1", 4: "sitio 2", 5: "sitio 3", 6: "sitio 4", 7: "sitio 5",
              8: "sitio 7", 9: "sitio 8", 0x0A: "sitio 9", 0x0B: "sitio A", 0x0C: "sitio B", 0x0D: "panel", 0x0E: "laser",
              0x0F: "cruce", 0x10: "charla", 0x11: "portada"}


def dibujo(i):
    return abre(BANCO_DIBUJO[i], DONDE_DIBUJO[i])[0]


def puntos4(bs, ancho):
    """Filas de puntos de 4 bits; ancho en puntos."""
    n = ancho // 2
    return [[v for c in bs[f:f + n] for v in (c >> 4, c & 15)] for f in range(0, len(bs) // n * n, n)]


def paleta(a, n=15):
    """Colores 1 a n (el 0 es negro), en 0 a 255."""
    cs = [(0, 0, 0)]
    for i in range(n):
        rb, g = c1(a + 2 * i), c1(a + 2 * i + 1)
        cs.append(tuple(v * 255 // 7 for v in (rb >> 4 & 7, g & 7, rb & 7)))
    return cs


PALETA, PALETA_PORTADA = paleta(0x84CC), paleta(0x6D55)


def decorado(sitio):
    """La calle del sitio: 256 x 56 puntos."""
    return puntos4(dibujo(sitio + 2 - (1 if sitio > 6 else 0)), 256)


# --- el mapa ---------------------------------------------------------------------------------------------------------
def casilla(i):
    """La casilla i del mapa del mundo, 4 x 8 puntos: b01:BFA9."""
    a = 0x6560 + (i // 40) * 640 + (i % 40) * 2
    return [[v for c in trozo(6, a + 80 * f, 2) for v in (c >> 4, c & 15)] for f in range(8)]


def mapamundi():
    """Las 9 x 40 casillas: 160 x 72 puntos."""
    filas = [[] for _ in range(72)]
    for f in range(9):
        for c in range(40):
            q = casilla(f * 40 + c)
            for k in range(8):
                filas[f * 8 + k] += q[k]
    return filas


def tuneles(fila, col):
    """Bits de la casilla (fila 1 a 8): 1 norte, 2 sur, 4 este, 8 oeste. La fila 0 cae en codigo y no se pisa."""
    return c1(0x9E40 + fila * 40 + col)


def rejilla():
    """Los tramos entre casillas vecinas que se ven pintados en el mapa (color 14), como {(fila, columna, 'E' o 'S')}."""
    m, out = mapamundi(), set()
    for f in range(1, 9):
        for c in range(40):
            x, y = 4 * c, 8 * f
            if c < 39 and any(m[y + j][x + 3] == 14 and m[y + j][x + 4] == 14 for j in range(8)):
                out.add((f, c, "E"))
            if f < 8 and any(m[y + 7][x + i] == 14 and m[y + 8][x + i] == 14 for i in range(4)):
                out.add((f, c, "S"))
    return out


def tramos():
    """Los tramos de tunel que hay de verdad, igual."""
    return {(f, c, t) for f in range(1, 9) for c in range(40) for b, t in ((4, "E"), (2, "S")) if tuneles(f, c) & b and (c < 39 or t == "S")}


SITIOS_X = [c1(0x5ADE + i) for i in range(9)]
SITIOS_Y = [c1(0x5AE7 + i) for i in range(4)]


def sitios():
    """{sitio: (fila, columna)} en casillas: b00:5AA8."""
    out = {}
    for j, y in enumerate(SITIOS_Y):
        t = p1(0x5AEB + 2 * j)
        for i, x in enumerate(SITIOS_X):
            if c1(t + i) != 0xFF:
                out[c1(t + i)] = ((y - 0x96) // 8, (x - 8) // 4)
    return out


SALIDA = divmod(p1(0x6C52) - 0xC173, 40)
PROHIBIDAS = [divmod(p1(0x6A89 + 2 * i) - 0xC173, 40) for i in range(4)]
AVISOS_CASILLAS = [c1(0x6A91 + i) for i in range(3)]
PRECIOS = [c1(0x5489 + i) for i in range(21)]
DUENOS = [c1(0x6C5B + i) for i in range(22)]


def quiere(reparto, sitio):
    """Lo que acepta el sitio en ese reparto (0 a 6); el juego usa siempre el 0."""
    a = p1(0x54C2 + 2 * reparto)
    return c1(a + sitio), c1(a + 12 + sitio)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    import texto as T
    print("salida", SALIDA, "prohibidas", PROHIBIDAS, "avisos", AVISOS_CASILLAS)
    for s, (f, c) in sorted(sitios().items()):
        print("sitio %X fila %d columna %d" % (s, f, c), [T.decodifica(T.crudo(T.objeto(o), (0x29, 0xFF))) if o != 0xFF else "-" for o in quiere(0, s)])
    for i in range(21):
        print("%02X %-30s %6d de %02X" % (i, T.decodifica(T.crudo(T.objeto(i), (0x29, 0xFF))), PRECIOS[i] * 100, DUENOS[i]))
    for f in range(9):
        print("%d " % f + "".join(" ╵╷│╶└┌├╴┘┐┤─┴┬┼"[tuneles(f, c) & 15] if f else "." for c in range(40)))
