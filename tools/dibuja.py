"""Las pantallas de Hacker montadas desde la ROM: lo que hacen las rutinas del juego, sin ejecutarlo. Cada funcion devuelve filas de indices de
color; tools/coteja.py las compara con la VRAM del cartucho ejecutado."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402


def lienzo(an, al, c=0):
    return [[c] * an for _ in range(al)]


def pega(d, s, x, y, trans=None):
    for j, f in enumerate(s):
        if 0 <= y + j < len(d):
            for i, v in enumerate(f):
                if v != trans and 0 <= x + i < len(d[0]):
                    d[y + j][x + i] = v
    return d


def recorta(s, x, y, an, al):
    return [f[x:x + an] for f in s[y:y + al]]


# --- letras ----------------------------------------------------------------------------------------------------------
def letra(c, tinta=1, papel=0):
    """b01:84FD: 8 x 8, guardada del reves (el bit 0 es el punto de la izquierda); los codigos de 0xA0 en adelante, 0x20 antes."""
    n = (c - 0x20) if c else 0
    if n >= 0x80:
        n -= 0x20
    return [[tinta if F.c1(0x8774 + 8 * n + j) >> i & 1 else papel for i in range(8)] for j in range(8)]


def compone(bs):
    """Los codigos que se pintan de una cadena, con las marcas sonoras ya metidas en la letra (b01:A613)."""
    out = []
    for i, c in enumerate(bs):
        s = bs[i + 1] if i + 1 < len(bs) else 0
        if c in (0xDE, 0xDF) or c >= 0xF0:
            continue
        if s == 0xDF:
            c += 0x2A
        elif s == 0xDE:
            c = (c - 5 if c >= 0xCA else c) + 0x2A
        out.append(c)
    return out


# --- el panel --------------------------------------------------------------------------------------------------------
VENTANA = (88, 22, 80, 56)


def boton(a):
    """Uno de los diez botones de b06:5C00, 30 x 16 (b01:A7D6)."""
    return [[v for c in F.trozo(6, a + 15 * j, 15) for v in (c >> 4, c & 15)] for j in range(16)]


def botones(juego):
    return [F.p1(0x8E82 + 12 * juego + 2 * i) for i in range(6)]


def flecha(n, encendida):
    """(x, y, 16 x 14): b01:954D."""
    t = 0x958F if encendida else 0x9587
    a, v = F.p1(t + 2 * n), F.p1(0x9597 + 2 * n)
    return (v & 127) * 2, v >> 7, [[p for c in F.D[a - 0x4000 + 8 * j:a - 0x4000 + 8 * j + 8] for p in (c >> 4, c & 15)] for j in range(14)]


def panel(rumbo=0, juego=0, barra=0, piloto=True):
    """El panel de arriba: b01:A130, con sus botones (b01:A7D6), flechas, barra (b01:A8B5) y piloto (b01:A843)."""
    d = F.puntos4(F.dibujo(0x0D), 256)
    for k, a in enumerate(botones(juego)[:5]):
        pega(d, boton(a), 28, 10 + 16 * k)
    for n in range(4):
        x, y, s = flecha(n, n == rumbo)
        pega(d, s, x, y)
    for j in range(43):
        for i in range(4):
            d[38 + j][66 + i] = 7 if 43 - barra // 4 >= 43 - j else 0
    a = 0xA899 if piloto else 0xA87D
    pega(d, [[p for c in F.D[a - 0x4000 + 4 * j:a - 0x4000 + 4 * j + 4] for p in (c >> 4, c & 15)] for j in range(7)], (0x295D & 127) * 2, 0x295D >> 7)
    return d


def oscura(q):
    return [[0x0C if v == 5 else v for v in f] for f in q]


def mapa(hora=0):
    """El mapa de la ventana de abajo, 160 x 72, con el dia y la noche: b00:672F."""
    d = lienzo(160, 72)
    for f in range(9):
        for c in range(40):
            q = F.casilla(f * 40 + c)
            pega(d, q if ((hora + c) % 48 - 13) & 255 < 25 else oscura(q), 4 * c, 8 * f)
    return d


def cifra_chica(c):
    """4 x 8, de color 1: b00:68AB."""
    a = 0x6909 if c == 0x20 else 0x690D if c == 0x2E else 0x6911 + 4 * (c - 0x30)
    out = []
    for j in range(4):
        v = F.c1(a + j)
        for k in (v >> 4, v & 15):
            out.append([k >> (3 - i) & 1 for i in range(4)])
    return out


def relojes(hora=0):
    """Las dos filas de encima del mapa, 160 x 16: b00:67C4."""
    d = lienzo(160, 16)
    for r, t in enumerate((0x67E7, 0x6847)):
        for c in range(40):
            pega(d, cifra_chica(F.c1(t + hora + c)), 4 * c, 8 * r)
    return d


# --- la calle --------------------------------------------------------------------------------------------------------
def infrarroja(filas, sitio):
    """b01:A39F: dos colores del sitio pasan a 0x0A y 8; el resto, a 2; el 0 se queda."""
    a, b = F.c1(0xA3B2 + 2 * sitio), F.c1(0xA3B2 + 2 * sitio + 1)
    return [[0x0A if v == a else 8 if v == b else 2 if v else 0 for v in f] for f in filas]


# --- sprites fijos ---------------------------------------------------------------------------------------------------
def montaje(n):
    """Las piezas del dibujo n (0 a 41): b01:91AA."""
    a = 0x942B + (3 * n if n < 18 else 54 + 4 * (n - 18))
    q = [F.c1(a + i) for i in range(3 if n < 18 else 4)]
    return q if n >= 18 else q + [0]


def sprite16(n):
    """Dibujo de 16 x 16 en unos y ceros: las piezas van en columnas."""
    d = lienzo(16, 16)
    for k, p in enumerate(montaje(n)):
        pega(d, [[F.c1(0x9203 + 8 * p + j) >> (7 - i) & 1 for i in range(8)] for j in range(8)], 8 * (k >> 1), 8 * (k & 1))
    return d


# --- el espia --------------------------------------------------------------------------------------------------------
def pieza_espia(p):
    return [[F.c1(0x9FC8 + 8 * p + j) >> (7 - i) & 1 for i in range(8)] for j in range(8)]


def espia(postura):
    """Los dos planos de 32 x 48 y lo que sube la postura (0 a 9): b01:9C55. Cuatro columnas de tres pares de piezas por plano."""
    a, planos = 0x9DEC if postura == 0 else 0x9DBC, [lienzo(32, 48), lienzo(32, 48)]
    for col in range(4):
        for pl in planos:
            for k in range(6):
                pega(pl, pieza_espia(F.c1(a)), 8 * col, 8 * k)
                a += 1
    return planos, F.c1(0x9DB2 + postura)


def espia_color(postura):
    """El espia coloreado; None es transparente. El plano de los colores (sprites 3 a 8) tapa al del contorno (9 a 14)."""
    (p1, p2), _ = espia(postura)
    d = [[None] * 32 for _ in range(48)]
    for j in range(48):
        c = F.c1(0x9C25 + j) & 15
        for i in range(32):
            if p2[j][i]:
                d[j][i] = c
            elif p1[j][i]:
                d[j][i] = 0x0B
    return d


def objeto_entrega(postura):
    """El maletin (sprite 2) en las posturas 4 a 8: (color por punto) o None: b01:9B48."""
    a = postura - 4
    if not 0 <= a < 5:
        return None
    if a >= 3:
        a = (~a & 255) + 7 & 255
    q = sprite16(31 + a)
    return [[(F.c1(0x9C09 + 4 * a + j) & 15) if v else None for v in f] for j, f in enumerate(q)]


def calle(sitio, camara=0, x_espia=None, postura=0, infra=False, suelo=0x5F):
    """La ventana de 80 x 56 arriba: b01:A1ED y b01:9B1D. x_espia es 0xC2FA."""
    f = F.decorado(sitio)
    if infra:
        f = infrarroja(f, sitio)
    d = recorta(f, 8 * camara, 0, 80, 56)
    if x_espia is not None:
        x = 2 * (x_espia - 4 * camara) - 24 - 88
        sube = F.c1(0x9DB2 + postura)
        y = (suelo - 0x11 + sube + 0x10 - 0x33 & 255) + 1 - 22
        pega(d, espia_color(postura), x, y)
        o = objeto_entrega(postura)
        if o:
            pega(d, o, 0x6A - 88, 0x3D + 1 - 22)
    return d


# --- el documento y la noticia ----------------------------------------------------------------------------------------
def pieza_doc(p):
    """4 puntos de 2 bits, dobles: 8 x 8 (b01:AAB9)."""
    return [[v for k in (6, 4, 2, 0) for v in [F.c1(0xAB06 + 8 * p + j) >> k & 3] * 2] for j in range(8)]


def documento(trozos):
    """Los trozos (numeros de sitio) que se tienen, en 512 x 212: b01:A9B1."""
    d = lienzo(512, 212)
    puestas = [0] * 41
    for s in range(11, -1, -1):
        if s in (9, 6) or s not in trozos:
            continue
        an, col = F.c1(0xAAA1 + 2 * s), F.c1(0xAAA1 + 2 * s + 1)
        vecino = puestas[col + an]
        puestas[col] = 1
        x, y = (0x18 + 2 * col) * 4, 0
        for f in range(25):
            a = 0xADA6 + 40 * f + col
            for k in range(an):
                pega(d, pieza_doc(F.c1(a + k)), x + 8 * k, 8 * f)
            if not vecino:
                pega(d, pieza_doc(F.c1(a + 0x22 - col)), x + 8 * an, 8 * f)
    return d


def _doble(bits, tinta):
    return [tinta if bits >> (7 - i) & 1 else 0 for i in range(8)]


def letra_noticia(c):
    """Estan guardadas del reves: el bit 0 es el punto de la izquierda (b01:B367)."""
    return [_doble(F.c1(0xB78E + 8 * (c - 0x20) + j), 3)[::-1] for j in range(8)]


def cabecera(sobra=b""):
    """40 x 5 piezas: b01:B2B8. Faltan dos bytes al final: los pone lo que hubiera en la RAM (0xCE3E), que se puede dar en sobra."""
    a, bs = 0xB39E, bytearray()
    while F.c1(a) != 0xAA:
        if F.c1(a) == 0x55:
            bs += bytes(F.c1(a + 1))
            a += 2
        else:
            bs.append(F.c1(a))
            a += 1
    bs += sobra
    d = lienzo(320, 40)
    for f in range(5):
        for c in range(40):
            pega(d, [_doble((bs + bytes(2000))[(f * 40 + c) * 8 + j], 1) for j in range(8)], 8 * c, 8 * f)
    return d


def noticia(nombre=None, sobra=b""):
    """La noticia, 512 x 212: b01:B18E. Con nombre, como habria quedado si la ROM se pudiera escribir."""
    t = bytearray(F.D[0xBA66 - 0x4000:0xBECA - 0x4000])
    if nombre:
        t[0xBA91 - 0xBA66:0xBA91 - 0xBA66 + 17] = nombre.encode().ljust(17, b"\0")
        t[0xBCF7 - 0xBA66:0xBCF7 - 0xBA66 + 17] = nombre.encode().ljust(17)
    d = lienzo(512, 212)
    pega(d, cabecera(sobra), (0x18 & 127) * 4, 0)
    a, x = 0xBECA, (0x1418 & 127) * 4
    while F.c1(a) < 0x80:
        pega(d, letra_noticia(F.c1(a)), x, 0x1418 >> 7)
        a, x = a + 1, x + 8
    i = 0
    for v in (0x1802, 0x1842):
        for f in range(20):
            for k in range(30):
                c = t[i]
                i += 1
                if c == 0xFF:
                    return d
                if c == 0x0D:
                    break
                pega(d, letra_noticia(c or 0x20), (v & 127) * 4 + 8 * k, (v >> 7) + 8 * f)
    return d


PALETA_DOC = [(73, 73, 73), (146, 146, 146), (0, 0, 0), (219, 219, 219)]
PALETA_NOTICIA = [(0, 0, 0), (146, 146, 146), (0, 0, 0), (255, 255, 255)]


# --- las portadas ----------------------------------------------------------------------------------------------------
def rotulo(d, a):
    """b01:84EA: direccion de la VRAM, modo (bit 0, doble de alta; bit 7, al reves) y cadena."""
    v, modo, x = F.p1(a), F.c1(a + 2), 0
    a += 3
    while F.c1(a):
        q = letra(F.c1(a), 1, 0)
        if modo & 1:
            q = [f for f in q for _ in (0, 1)]
        pega(d, q, (v & 127) * 2 + 8 * x, v >> 7)
        a, x = a + 1, x + 1
    return d


def creditos():
    d = lienzo(256, 212)
    for a in (0x6D73, 0x6D84, 0x6DA1, 0x6DB4):
        rotulo(d, a)
    return d


def portada():
    return F.puntos4(F.dibujo(0x11), 256)


def terminal(bs, fila=1, col=2):
    """Un texto del terminal como lo escribe b01:A59B: 32 letras por fila, 8 lineas cada una."""
    d = lienzo(256, 212)
    for c in compone(bs):
        if c == 0x0D:
            fila, col = fila + 1, 2
            continue
        if c >= 0x20 and fila < 26:
            pega(d, letra(c), 8 * col, 8 * fila)
            col += 1
            if col >= 32:
                fila, col = fila + 1, 2
    return d
