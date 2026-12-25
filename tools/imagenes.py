#!/usr/bin/env python3
"""Las imagenes fijas de la web, dibujadas desde la ROM con tools/dibuja.py. Con rotulos, en dos versiones: nombre.png en espanol y nombre_en.png
en ingles; las grandes llevan al lado una reducida, _peq.

Uso: imagenes.py <carpeta> [nombre...]
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dibuja as D  # noqa: E402
import formatos as F  # noqa: E402
import rutas as R  # noqa: E402
import texto as T  # noqa: E402

FONDO, TINTA, GRIS = (24, 26, 32), (235, 235, 235), (150, 155, 165)
SITIOS = {
    0: ("Japón", "Japan"), 1: ("San Francisco", "San Francisco"), 2: ("Nueva York", "New York"), 3: ("Egipto", "Egypt"),
    4: ("Londres", "London"), 5: ("China", "China"), 7: ("India", "India"), 8: ("Caribe", "Caribbean"), 9: ("Washington", "Washington"),
    10: ("Grecia", "Greece"), 11: ("Suiza", "Switzerland")}
OBJETOS = {
    0: ("dinero", "cash"), 1: ("perla", "pearl"), 2: ("cámara", "camera"), 3: ("jarrón Ming", "Ming vase"), 4: ("jade tallado", "jade carving"),
    5: ("LP de los Beatles firmado", "signed Beatles LP"), 6: ("joyas de la corona", "crown jewels"), 7: ("pepitas de oro", "gold nuggets"),
    8: ("abono de los 49ers", "49ers season ticket"), 9: ("diamante de 3 quilates", "3 ct diamond"), 10: ("acciones y bonos", "stocks & bonds"),
    11: ("escritura del chalet suizo", "Swiss chalet deed"), 12: ("cronógrafo", "chronograph"), 13: ("objeto antiguo", "ancient artifact"),
    14: ("urna griega", "Grecian urn"), 15: ("escarabeo de esmeralda", "emerald scarab"), 16: ("estatuilla de Tutankamón", "statuette of Tut"),
    17: ("la Estrella de la India", "the Star of India"), 18: ("lámpara con joyas", "jeweled lamp"), 19: ("doblones españoles", "Spanish doubloons"),
    20: ("mapa del tesoro", "treasure map")}


def fuente(n, negra=False):
    return ImageFont.truetype("C:/Windows/Fonts/%s.ttf" % ("arialbd" if negra else "arial"), n)


def im(filas, pal, z=1, transp=FONDO):
    i = Image.new("RGB", (len(filas[0]), len(filas)))
    i.putdata([transp if v is None else pal[v] for f in filas for v in f])
    return i.resize((i.width * z, i.height * z), Image.NEAREST)


def rot(d, x, y, t, n=16, c=TINTA, negra=False, ancla="la"):
    d.text((x, y), t, font=fuente(n, negra), fill=c, anchor=ancla)


class Taller:
    def __init__(self, carpeta):
        self.d, self.n = carpeta, 0
        os.makedirs(carpeta, exist_ok=True)

    def guarda(self, i, nombre, peq=0):
        i.save(os.path.join(self.d, nombre + ".png"), optimize=True)
        self.n += 1
        if peq:
            i.resize((i.width // peq, i.height // peq), Image.BOX).save(os.path.join(self.d, nombre + "_peq.png"), optimize=True)
            self.n += 1
        print("%-34s %4d x %d" % (nombre, i.width, i.height), flush=True)

    def dos(self, f, nombre, peq=0):
        """f(k) con k = 0 en espanol y 1 en ingles."""
        for k, s in ((0, ""), (1, "_en")):
            self.guarda(f(k), nombre + s, peq)


# --- pantallas sin rotulos --------------------------------------------------------------------------------------------
def fijas(t):
    P = F.PALETA
    t.guarda(im(D.portada(), F.PALETA_PORTADA, 2), "portada")
    t.guarda(im(D.creditos(), P, 2), "creditos")
    t.guarda(im(D.documento([s for s in SITIOS if s != 9]), D.PALETA_DOC, 2), "documento", 2)
    t.guarda(im(D.noticia(), D.PALETA_NOTICIA, 2), "noticia", 2)
    t.guarda(im(D.noticia("Hacker"), D.PALETA_NOTICIA, 2), "noticia_con_nombre", 2)
    t.guarda(im(F.puntos4(F.dibujo(0x0E), 256), P, 3), "robot")
    p = im(D.panel(2), P, 3)
    q = Image.new("RGB", (768, 636))
    q.paste(p, (0, 0))
    q.paste(im(F.puntos4(F.dibujo(0x10), 256), P, 3), (0, 103 * 3))
    q.paste(im(D.relojes(0), P, 3), (150, 112 * 3))
    q.paste(im(D.mapa(0), P, 3), (150, 128 * 3))
    q.paste(im(cruce(40), P, 3), (88 * 3, 22 * 3))
    t.guarda(q, "panel_entero")


def cruce(angulo, abierto=True):
    """La vista quieta bajo tierra: b01:A51F, 20 columnas desde el angulo."""
    g = F.puntos4(F.dibujo(0x0F), 320)
    d = D.lienzo(80, 56)
    for i in range(20):
        a = (angulo + i) % 40
        if not abierto:
            a += 0x14 if a < 0x0B else 0
            a -= 0x0A if a >= 0x27 else 0
        D.pega(d, D.recorta(g, 8 * a, 0, 8, 56), 8 * i, 0)
    return d


# --- con rotulos ------------------------------------------------------------------------------------------------------
def hoja_sitios(noche):
    def f(k):
        q = Image.new("RGB", (2 * 512 + 48, 6 * 148 + 16), FONDO)
        d = ImageDraw.Draw(q)
        for n, s in enumerate(SITIOS):
            x, y = 16 + n % 2 * 528, 12 + n // 2 * 148
            g = F.decorado(s)
            q.paste(im(D.infrarroja(g, s) if noche else g, F.PALETA, 2), (x, y + 24))
            rot(d, x, y, SITIOS[s][k], 18, negra=True)
        return q
    return f


def espias(k):
    q = Image.new("RGB", (4 * 370 + 12, 3 * 218 + 8), FONDO)
    d = ImageDraw.Draw(q)
    for n, s in enumerate(SITIOS):
        x, y = 12 + n % 4 * 370, 8 + n // 4 * 218
        cam = 22 if s != 9 else 14
        q.paste(im(D.calle(s, cam, 66 + 4 * cam), F.PALETA, 3), (x, y + 44))
        rot(d, x, y, SITIOS[s][k], 17, negra=True)
        a = [o for o in F.quiere(0, s) if o != 0xFF]
        w = " / ".join(dict.fromkeys(OBJETOS[o][k] for o in a))
        rot(d, x, y + 22, (("quiere: ", "wants: ")[k] + w) if a else ("el agente del FBI", "the FBI agent")[k], 13, GRIS)
    return q


def _mapa_base(z=8, oscuro=True):
    m = im(F.mapamundi(), F.PALETA, z)
    return Image.blend(m, Image.new("RGB", m.size), 0.45) if oscuro else m


def _centro(f, c, z=8):
    return c * 4 * z + z + z // 2, f * 8 * z + 5 * z + z // 2


def _tuneles(d, z=8, color=(120, 200, 255), an=5):
    for f in range(1, 9):
        for c in range(40):
            b = F.tuneles(f, c)
            x, y = _centro(f, c, z)
            if b & 4:
                d.line((x, y, x + 4 * z, y), fill=color, width=an)
            if b & 2:
                d.line((x, y, x, y + 8 * z), fill=color, width=an)


def _cartel(d, x, y, t, n=17, c=(255, 255, 255), fondo=(150, 0, 0), ancla="mm"):
    b = d.textbbox((x, y), t, font=fuente(n, True), anchor=ancla)
    d.rectangle((b[0] - 4, b[1] - 3, b[2] + 4, b[3] + 3), fill=fondo)
    d.text((x, y), t, font=fuente(n, True), fill=c, anchor=ancla)


# a donde va el cartel de cada sitio, para que no se tapen
CARTEL = {0: (0, -26), 1: (70, -26), 2: (62, -26), 3: (-46, 26), 4: (-20, -26), 5: (0, -26), 7: (-22, 27), 8: (78, 0), 9: (-72, 20), 10: (44, -26), 11: (-52, -4)}


def mapa_tuneles(k):
    m = _mapa_base()
    q = Image.new("RGB", (m.width, m.height + 74), FONDO)
    q.paste(m, (0, 0))
    d = ImageDraw.Draw(q)
    _tuneles(d)
    for f, c in F.PROHIBIDAS:
        x, y = _centro(f, c)
        d.rectangle((x - 12, y - 12, x + 12, y + 12), fill=(220, 0, 0))
        d.line((x - 8, y - 8, x + 8, y + 8), fill=(255, 255, 255), width=4)
        d.line((x - 8, y + 8, x + 8, y - 8), fill=(255, 255, 255), width=4)
    x, y = _centro(*F.SALIDA)
    d.ellipse((x - 12, y - 12, x + 12, y + 12), fill=(255, 230, 0))
    _cartel(d, x, y - 28, ("Salida", "Start")[k], fondo=(120, 100, 0))
    for s, (f, c) in F.sitios().items():
        x, y = _centro(f, c)
        d.ellipse((x - 9, y - 9, x + 9, y + 9), fill=(255, 255, 255), outline=(0, 0, 0))
        dx, dy = CARTEL[s]
        _cartel(d, min(max(x + dx, 40), m.width - 44), y + dy, SITIOS[s][k])
    y = m.height + 12
    rot(d, 12, y, ("En claro, los túneles que hay de verdad; en oscuro, la rejilla que pinta el juego. Aspas rojas: casillas prohibidas; entrar en una acaba la partida.",
                   "Bright lines: the tunnels that really exist; dark ones: the grid the game draws. Red crosses: forbidden squares; entering one ends the game.")[k], 18)
    rot(d, 12, y + 28, ("40 columnas y 8 filas de casillas (la de arriba no se usa). Cada casilla andada gasta uno de los 173 pasos que se permiten.",
                        "40 columns by 8 rows of squares (the top one is unused). Every square travelled uses one of the 173 steps allowed.")[k], 16, GRIS)
    return q


def _viaje():
    sol = R.repartos()[0][1]
    p, out = F.SALIDA, []
    for s in R.viaje(sol)[1]:
        c = [p]
        for r, n in R.camino(p, R.SITIOS[s]):
            for _ in range(n):
                _, df, dc = R.PASO[r]
                c.append((c[-1][0] + df, c[-1][1] + dc))
        out.append((s, c))
        p = R.SITIOS[s]
    return sol, out


COLORES = [(255, 90, 90), (255, 170, 60), (255, 240, 80), (150, 240, 90), (70, 220, 170), (80, 200, 255), (120, 140, 255), (190, 120, 255),
           (255, 120, 230), (255, 170, 170), (255, 255, 255)]


def mapa_viaje(k):
    sol, v = _viaje()
    m = _mapa_base()
    q = Image.new("RGB", (m.width, m.height + 330), FONDO)
    q.paste(m, (0, 0))
    d = ImageDraw.Draw(q)
    _tuneles(d, color=(60, 80, 120), an=3)
    for n, (s, c) in enumerate(v):
        o = (n % 5 - 2) * 5
        d.line([(x + o, y + o) for x, y in (_centro(*p) for p in c)], fill=COLORES[n], width=4)
    x, y = _centro(*F.SALIDA)
    d.ellipse((x - 12, y - 12, x + 12, y + 12), fill=(255, 230, 0))
    _cartel(d, x, y - 28, ("Salida", "Start")[k], fondo=(120, 100, 0))
    for n, (s, _) in enumerate(v):
        x, y = _centro(*R.SITIOS[s])
        d.ellipse((x - 15, y - 15, x + 15, y + 15), fill=COLORES[n], outline=(0, 0, 0), width=2)
        d.text((x, y), str(n + 1), font=fuente(18, True), fill=(0, 0, 0), anchor="mm")
    y0, total, dinero = m.height + 12, 0, F.DUENOS[0]
    rot(d, 12, y0, ("El viaje entero: 173 casillas, las justas", "The whole trip: 173 squares, exactly the limit")[k], 20, negra=True)
    for n, (s, c) in enumerate(v):
        total += len(c) - 1
        y = y0 + 34 + n * 25
        d.ellipse((14, y, 34, y + 20), fill=COLORES[n])
        d.text((24, y + 10), str(n + 1), font=fuente(14, True), fill=(0, 0, 0), anchor="mm")
        rot(d, 46, y, SITIOS[s][k], 16, negra=True)
        rot(d, 190, y, ("%d casillas (van %d)", "%d squares (%d so far)")[k] % (len(c) - 1, total), 16, GRIS)
        if s == 9:
            rot(d, 420, y, ("con los diez trozos: el final", "with all ten pieces: the ending")[k], 16)
            continue
        x = sol[s]
        if x == 0:
            dinero -= 50
        t = ("dar ", "give ")[k] + (("5.000 $", "$5,000")[k] if x == 0 else OBJETOS[x][k])
        c2 = [o for o in sol.values() if o and F.DUENOS[o] == s]
        if c2:
            dinero -= sum(F.PRECIOS[o] for o in c2)
            t += ("; comprar ", "; buy ")[k] + ", ".join(("%s (%d $)", "%s ($%d)")[k] % (OBJETOS[o][k], F.PRECIOS[o] * 100) for o in c2)
        rot(d, 420, y, t, 16)
        rot(d, 1262, y, ("quedan %d $", "$%d left")[k] % (dinero * 100), 16, GRIS, ancla="ra")
    return q


def panel_rotulado(k):
    q = Image.new("RGB", (1180, 700), FONDO)
    d = ImageDraw.Draw(q)
    q.paste(im(D.panel(2), F.PALETA, 3), (206, 40))
    q.paste(im(cruce(40), F.PALETA, 3), (206 + 88 * 3, 40 + 22 * 3))
    q.paste(im(F.puntos4(F.dibujo(0x10), 256), F.PALETA, 3), (206, 40 + 103 * 3))
    q.paste(im(D.relojes(0), F.PALETA, 3), (206 + 150, 40 + 112 * 3))
    q.paste(im(D.mapa(0), F.PALETA, 3), (206 + 150, 40 + 128 * 3))
    L = [((206 + 28 * 3, 40 + 18 * 3), (8, 60), ("F1 UP: subir", "F1 UP: go up")), ((206 + 28 * 3, 40 + 34 * 3), (8, 96), ("F2 DOWN: bajar", "F2 DOWN: go down")),
         ((206 + 28 * 3, 40 + 50 * 3), (8, 146), ("F3 SCAN: cámara", "F3 SCAN: infrared")), ((206 + 28 * 3, 40 + 66 * 3), (8, 206), ("F4 CALL: llamar", "F4 CALL: call the")),
         ((206 + 28 * 3, 40 + 82 * 3), (8, 262), ("F5 TERM: leer", "F5 TERM: read")), ((206 + 68 * 3, 40 + 30 * 3), (560, 14), ("PW: lo que queda para las 173 casillas", "PW: what is left of the 173 squares")),
         ((206 + 212 * 3, 40 + 50 * 3), (986, 110), ("El rumbo", "Heading")), ((206 + 190 * 3, 40 + 85 * 3), (986, 220), ("Verde: la marca", "Green: the marker")),
         ((206 + 60 * 3, 40 + 116 * 3), (8, 400), ("La hora de cada", "The time in each")), ((206 + 200 * 3, 40 + 160 * 3), (986, 470), ("Zona de noche,", "Night zone,"))]
    L2 = {146: ("infrarroja", "camera"), 206: ("al espía", "spy"), 262: ("el aviso", "the message"), 220: ("se ve; rojo: no", "shows; red: no"), 400: ("zona del mundo", "time zone"),
          470: ("en gris", "in grey")}
    for (x, y), (tx, ty), t in L:
        rot(d, tx, ty, t[k], 18, negra=True)
        if ty in L2:
            rot(d, tx, ty + 22, L2[ty][k], 16, GRIS)
        an = d.textlength(t[k], font=fuente(18, True))
        d.line(((tx + an + 4 if tx < x else tx - 4) if ty > 20 else tx - 4, ty + 11, x, y), fill=(255, 90, 90), width=2)
    return q


def botones(k):
    N = {0x5CF0: ("F1, conduciendo: subir", "F1, driving: go up"), 0x5C00: ("F2: bajar", "F2: go down"), 0x6380: ("F3, arriba: cámara infrarroja", "F3, on the surface: infrared camera"),
         0x6470: ("F4, arriba: llamar al espía", "F4, on the surface: call the spy"), 0x6290: ("F5, conduciendo: leer el aviso", "F5, driving: read the message"),
         0x60B0: ("F5 cuando hay un aviso: parpadea", "F5 with a message waiting: it blinks"), 0x61A0: ("F1, en la charla: otro objeto", "F1, talking: next object"),
         0x5FC0: ("F3, en la charla: ver el documento", "F3, talking: look at the document"), 0x5DE0: ("F4, en la charla: sí, lo compro", "F4, talking: yes, I buy it"),
         0x5ED0: ("F5, en la charla: no", "F5, talking: no")}
    q = Image.new("RGB", (900, 5 * 62 + 16), FONDO)
    d = ImageDraw.Draw(q)
    for n, (a, t) in enumerate(N.items()):
        x, y = 14 + n // 5 * 440, 10 + n % 5 * 62
        q.paste(im(D.boton(a), F.PALETA, 3), (x, y))
        rot(d, x + 104, y + 14, t[k], 16)
    return q


def sprites(k):
    G = [([0], ("El robot en el mapa", "The robot on the map"), (255, 255, 73)), (range(2, 17), ("La casilla marcada: por dónde sale túnel", "The marked square: where tunnels lead"), (255, 255, 255)),
         ([17], ("El cursor", "The cursor"), (255, 255, 255)), ([18], ("La mira del láser", "The laser sight"), (0, 0, 0)), ([19, 20, 21, 22], ("El puntero de la brújula", "The compass pointer"), (255, 180, 80)),
         (range(23, 31), ("Los satélites: cuatro dibujos de dos piezas", "The satellites: four drawings of two pieces"), (170, 170, 255)),
         (range(31, 35), ("El maletín, saliendo", "The briefcase, coming out"), (200, 140, 60))]
    q = Image.new("RGB", (960, len(G) * 84 + 10), FONDO)
    d = ImageDraw.Draw(q)
    for n, (ps, t, c) in enumerate(G):
        y = 8 + n * 84
        rot(d, 12, y, t[k], 16, negra=True)
        for i, p in enumerate(ps):
            q.paste(im(D.sprite16(p), [(110, 112, 120) if p == 18 else (0, 0, 0), c], 3), (12 + i * 58, y + 24))
    return q


def tunel(k):
    P = F.PALETA
    t0, t1 = F.puntos4(F.dibujo(0), 256), F.puntos4(F.dibujo(1), 256)
    q = Image.new("RGB", (980, 660), FONDO)
    d = ImageDraw.Draw(q)
    rot(d, 10, 6, ("Andando: cuatro fotogramas en rueda", "Moving: four frames, over and over")[k], 17, negra=True)
    rot(d, 10, 214, ("Llegar a una esquina cerrada: cuatro más", "Reaching a closed corner: four more")[k], 17, negra=True)
    base = F.puntos4(F.dibujo(0x0F), 320)
    A = [D.recorta(base, 0, 0, 80, 56)] + [D.recorta(t0, 80 * i, 0, 80, 56) for i in range(3)]
    B = [D.recorta(t1, 80 * i, 0, 80, 56) for i in range(3)] + [D.recorta(base, 80, 0, 80, 56)]
    for i in range(4):
        q.paste(im(A[i], P, 3), (4 + i * 244, 34))
        q.paste(im(B[i], P, 3), (4 + i * 244, 242))
    rot(d, 10, 422, ("El cruce entero: se gira sobre esta tira de 320 puntos (la boca abierta y la cerrada)", "The junction: the robot turns along this 320-dot strip (open mouth and closed one)")[k], 17, negra=True)
    q.paste(im(base, P, 2), (4, 450))
    rot(d, 660, 450, ("La puerta que pasa al subir y bajar", "The door, going up and down")[k], 17, negra=True)
    q.paste(im(F.puntos4(F.trozo(7, 0x5F0E, 2240), 80), P, 3), (660, 478))
    return q


def documento_trozos(k):
    q = Image.new("RGB", (5 * 200 + 10, 2 * 250 + 10), FONDO)
    d = ImageDraw.Draw(q)
    ss = sorted((s for s in SITIOS if s != 9), key=lambda s: F.c1(0xAAA1 + 2 * s + 1))
    for n, s in enumerate(ss):
        an, col = F.c1(0xAAA1 + 2 * s), F.c1(0xAAA1 + 2 * s + 1)
        t = D.documento([s])
        x = (0x18 + 2 * col) * 4
        g = im(D.recorta(t, x - 16, 8, 8 * an + 40, 200), D.PALETA_DOC, 1)
        X, Y = 10 + n % 5 * 200, 8 + n // 5 * 250
        q.paste(g, (X + 40, Y + 26))
        rot(d, X, Y, SITIOS[s][k], 16, negra=True)
    return q


def letras(k):
    q = Image.new("RGB", (32 * 26 + 20, 760), FONDO)
    d = ImageDraw.Draw(q)
    y = 6

    def tabla(titulo, n, f, an):
        nonlocal y
        rot(d, 10, y, titulo[k], 16, negra=True)
        y += 24
        for i in range(n):
            q.paste(im(f(i), [(0, 0, 0), (150, 160, 255), (90, 90, 90), (255, 255, 255)], 3 if an == 8 else 2), (10 + i % 32 * 26, y + i // 32 * 27))
        y += (n + 31) // 32 * 27 + 8
    tabla(("Del terminal y la charla, 185 (b01:8774)", "Terminal and talk, 185 (b01:8774)"), 185, lambda i: D.letra(i + 0x20 if i < 0x80 else i + 0x40), 8)
    tabla(("Del documento, 84 piezas (b01:AB06)", "The document, 84 pieces (b01:AB06)"), 84, D.pieza_doc, 8)
    tabla(("De la noticia, 91 (b01:B78E)", "The newspaper, 91 (b01:B78E)"), 91, lambda i: D.letra_noticia(i + 0x20), 8)
    tabla(("De los relojes del mapa (b00:6909)", "The map clocks (b00:6909)"), 12, lambda i: [[v * 3 for v in f] for f in D.cifra_chica(b" .0123456789"[i])], 8)
    return q.crop((0, 0, q.width, y))


def restos(k):
    q = Image.new("RGB", (1048, 280), FONDO)
    d = ImageDraw.Draw(q)
    a, b = F.abre(4, 0x77C9)[0][-24 * 128:], F.abre(5, 0x7C79)[0][-9 * 128:]
    rot(d, 10, 6, ("Banco 4, detrás de Nueva York (b04:774B): el final del Caribe, repetido", "Bank 4, after New York (b04:774B): the end of the Caribbean, repeated")[k], 16, negra=True)
    q.paste(im(F.puntos4(bytes(-len(a) % 128) + a, 256), F.PALETA, 4), (10, 32))
    rot(d, 10, 174, ("Banco 5, detrás de la portada (b05:7C6F): el final de Grecia, repetido", "Bank 5, after the title screen (b05:7C6F): the end of Greece, repeated")[k], 16, negra=True)
    q.paste(im(F.puntos4(bytes(-len(b) % 128) + b, 256), F.PALETA, 4), (10, 200))
    return q


def paletas(k):
    q = Image.new("RGB", (900, 210), FONDO)
    d = ImageDraw.Draw(q)
    for n, (t, p) in enumerate(((("Del juego (b01:84CC)", "In the game (b01:84CC)"), F.PALETA), (("De la portada (b00:6D55): los colores 5, 6 y 7 se encienden por turno", "Title screen (b00:6D55): colours 5, 6 and 7 light up in turn"), F.PALETA_PORTADA))):
        rot(d, 10, 8 + n * 100, t[k], 16, negra=True)
        for i, c in enumerate(p):
            d.rectangle((10 + i * 55, 34 + n * 100, 58 + i * 55, 80 + n * 100), fill=c, outline=GRIS)
            rot(d, 34 + i * 55, 84 + n * 100, "%X" % i, 13, GRIS, ancla="ma")
    return q


def impresora(t):
    """La hoja que sale por la impresora: los codigos que manda b01:BEED, en work/papel.bin (tools/pruebas.py impresora)."""
    ruta = os.path.join(F.RAIZ, "work", "papel.bin")
    if not os.path.exists(ruta):
        print("falta work/papel.bin: tools/pruebas.py impresora")
        return
    with open(ruta, "rb") as f:
        b = f.read()
    filas = [b[i + 6:i + 6 + 512] for i in range(len(b) - 6) if b[i:i + 6] == b"\x1bS0512"]
    q = Image.new("1", (512, 8 * len(filas)), 1)
    px = q.load()
    for n, f in enumerate(filas):
        for x, v in enumerate(f):
            for j in range(8):
                if v >> j & 1:
                    px[x, 8 * n + j] = 0
    t.guarda(q.convert("L").resize((1024, 8 * len(filas))), "impresion")


HOJAS = {"sitios": (hoja_sitios(False), 0), "sitios_noche": (hoja_sitios(True), 0), "espias": (espias, 0), "mapa_tuneles": (mapa_tuneles, 2), "mapa_viaje": (mapa_viaje, 2),
         "panel": (panel_rotulado, 0), "botones": (botones, 0), "sprites": (sprites, 0), "tunel": (tunel, 0), "documento_trozos": (documento_trozos, 0),
         "letras": (letras, 0), "restos": (restos, 0), "paletas": (paletas, 0)}


def main(carpeta, solo=()):
    t = Taller(carpeta)
    if not solo:
        fijas(t)
        impresora(t)
    for n, (f, peq) in HOJAS.items():
        if not solo or n in solo:
            t.dos(f, n, peq)
    print("%d imagenes" % t.n)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
