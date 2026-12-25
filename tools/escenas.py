#!/usr/bin/env python3
"""Los GIF jugados: el cartucho en tools/maquina.py, solo con teclas (tools/partida.json, tools/partida_larga.json o los guiones de aqui). Uno de
cada tres cuadros, a 20 por segundo: el ritmo del MSX. Solo partida_entera.gif va deprisa.

Uso: escenas.py <carpeta> [nombre...]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402
import rutas as R  # noqa: E402

VENTANA = (84, 18, 172, 82)
FICHERO = {0: "japon", 1: "san_francisco", 2: "nueva_york", 3: "egipto", 4: "londres", 5: "china", 7: "india", 8: "caribe", 9: "washington", 10: "grecia", 11: "suiza"}


class Camara:
    def __init__(self, m, carpeta, cada=3):
        self.m, self.d, self.cada, self.f, self.on, self.k, self.caja = m, carpeta, cada, [], False, 0, None
        m.cada = self.mira

    def mira(self, m):
        if self.on:
            if self.k % self.cada == 0:
                i = m.foto()
                self.f.append(i.crop(self.caja).resize([4 * (self.caja[2] - self.caja[0]), 4 * (self.caja[3] - self.caja[1])], 0) if self.caja else i)
            self.k += 1

    def graba(self, si=True, caja=None):
        self.on, self.k, self.caja = si, 0, caja
        self.m.pinta(si)
        if si:
            self.f = []

    def guarda(self, nombre, ritmo=1.0, espera=1500):
        """Un GIF de 256 colores como mucho, con los cuadros repetidos juntos y una espera al final."""
        from PIL import Image
        self.graba(False) if self.on else None
        ruta = os.path.join(self.d, nombre + ".gif")
        for k in (0, -1):                             # la pantalla apagada del principio y del final
            while len(self.f) > 1 and len(self.f[k].getcolors(70000) or (1, 1)) == 1:
                self.f.pop(k)
        an, al = max(i.width for i in self.f), max(i.height for i in self.f) * (2 if any(i.width == 512 for i in self.f) else 1)
        f, dur, t, puesto = [], [], 0.0, 0
        for im in self.f:
            if im.size != (an, al):                   # la noticia va en 512 puntos: todo a ese ancho
                im = im.resize((an, al), 0)
            b = im.tobytes()
            t += self.cada * 100 / 60 / ritmo
            n = round(t) - puesto
            puesto += n
            if f and f[-1][0] == b:
                dur[-1] += n
            else:
                f.append((b, im))
                dur.append(n)
        dur[-1] += espera // 10
        cs = {}
        for _, im in f:
            for n, c in im.getcolors(70000):
                cs[c] = cs.get(c, 0) + n
        cs = sorted(cs, key=cs.get, reverse=True)[:255]
        pal = Image.new("P", (1, 1))
        pal.putpalette([x for c in cs for x in c] + [0] * (768 - 3 * len(cs)))
        q = [im.quantize(palette=pal, dither=Image.NONE) for _, im in f]
        q[0].save(ruta, save_all=True, append_images=q[1:], duration=[10 * d for d in dur], loop=0, optimize=False)
        print("%-30s %4d x %d, %4d imagenes, %6.1f s, %5d KB" % (nombre, an, al, len(q), sum(dur) / 100, os.path.getsize(ruta) // 1024), flush=True)


def entrado(d, hora=0):
    j = J.Jugador()
    j.portada()
    j.entra(hora=hora)
    return j, Camara(j.m, d)


# ------------------------------------------------------------ guiones propios
def portada(d):
    m = M.Maquina()
    c = Camara(m, d)
    m.tecla()
    m.hasta(0x6C93, tope=3000)
    c.graba()
    m.corre(60 * 9)
    c.guarda("portada")


def hora(d):
    j = J.Jugador()
    c = Camara(j.m, d)
    j.portada()
    j.escribe("AUSTRALIA")
    j.hasta(lambda: j.m.b(0xC307) == 0x0D and j.m.b(0xC37E) == 4, 2000)
    j.escribe("HACKER")
    j.hasta(lambda: j.m.b(0xC307) == 0x0E and j.texto_acabado(), 4000)
    c.graba()
    j.m.corre(20)
    for k in range(48):
        j.pulsa("izquierda", cuadros=5, despues=5)
    c.guarda("hora")


def giro_y_pared(d):
    j, c = entrado(d)
    c.graba(caja=VENTANA)
    j.m.corre(30)
    for r in (2, 1, 3, 0):
        j.insiste(J.FLECHA[r], lambda: j.m.b(0xC2ED) == r, cada=10)
        j.hasta(lambda: j.m.b(0xC31A) == r, 400)
        j.m.corre(30)
    c.guarda("girar")
    c.graba(caja=VENTANA)
    for r, n in R.camino(F.SALIDA, R.SITIOS[11])[:1]:       # seis casillas al este: acaba en una esquina
        j.tramo(r, n)
    j.m.corre(30)
    c.guarda("andar_hasta_una_esquina")


def marcar(d):
    j, c = entrado(d)
    c.graba()
    j.tramo(*R.camino(F.SALIDA, R.SITIOS[11])[0])
    # marcar de mas y deshacer
    r, n = R.camino(divmod(j.m.w(0xC378) - 0xC173, 40), R.SITIOS[11])[0]
    j.insiste(J.FLECHA[r], lambda: j.m.b(0xC2ED) == r, cada=10)
    j.hasta(lambda: j.m.b(0xC31A) == r, 400)
    j.m.corre(10)
    for _ in range(4):
        j.pulsa(J.FLECHA[r], cuadros=4, despues=10)
    for _ in range(4):
        j.pulsa(J.FLECHA[r ^ 1], cuadros=4, despues=10)
    j.m.corre(30)
    c.guarda("marcar_y_andar")


def ascensor(d):
    j, c = entrado(d)
    j.ve_a(11)
    j.avisos()
    c.graba(caja=VENTANA)
    j.insiste("F1", lambda: j.m.b(0xC322) == 1)
    j.hasta(lambda: j.m.b(0xC2DE) & 0x80 and j.m.b(0xC323) == 0, 2000)
    j.m.corre(20)
    for q in ("derecha", "izquierda"):                    # la camara va de lado a lado
        j.pon(q)
        j.m.corre(4 * 24)
    j.pon()
    j.m.corre(20)
    j.insiste("F2", lambda: j.m.b(0xC322) == 2)
    j.listo()
    j.m.corre(20)
    c.guarda("subir_y_bajar")


def pierde_control(d):
    """Tres respuestas malas en el primer control."""
    j, c = entrado(d)
    for _ in range(400):
        if j.m.b(0xC321) & 0x80 and j.m.b(0xC308) == 0x13:
            break
        if j.m.b(0xC321) & 0x80:
            j.avisos()
        for r in (2, 3):
            if not j.m.b(0xC321) & 0x80:
                j.listo()
                j.insiste(J.FLECHA[r], lambda: j.m.b(0xC2ED) == r or j.m.b(0xC321) & 0x80, cada=10)
                j.hasta(lambda: j.m.b(0xC31A) == r or j.m.b(0xC321) & 0x80, 400)
                j.m.corre(4)
                j.pulsa(J.FLECHA[r])
                j.insiste("ESPACIO", lambda: j.m.b(0xC315) & 0x80 or j.m.b(0xC321) & 0x80, cada=8)
                j.hasta(lambda: j.m.b(0xC315) == 0, 3000)
    j.listo()
    c.graba()
    j.m.corre(60)
    j.insiste("F5", lambda: j.m.b(0xC37E) == 2)
    j.hasta(lambda: j.m.b(0xC307) == 0x13, 600)
    for s in ("ATARI", "HOLA", "NO SE"):
        j.hasta(lambda: j.m.b(0xC307) == 0x13, 2000)
        for k in s.replace(" ", ""):
            j.hasta(j.texto_acabado, 2000)
            j.pulsa(k)
        j.pulsa("RETURN")
    j.hasta(lambda: j.m.b(0xC307) == 0x22, 6000)
    j.m.corre(120)
    c.guarda("control_fallado")


def _hasta_aviso(j, c, camino, aviso, nombre):
    for r, n in camino:
        for _ in range(n):
            if j.m.b(0xC321) & 0x80 and j.m.b(0xC308) == aviso:
                break
            if j.m.b(0xC321) & 0x80:
                j.avisos()
            if len(c.f) > 200 or not c.on:
                c.graba()
            try:
                j.listo()
                j.insiste(J.FLECHA[r], lambda: j.m.b(0xC2ED) == r or j.m.b(0xC321) & 0x80, cada=10)
                j.hasta(lambda: j.m.b(0xC31A) == r or j.m.b(0xC321) & 0x80, 400)
                j.m.corre(4)
                if j.m.b(0xC321) & 0x80:
                    j.avisos()
                    j.hasta(lambda: j.m.b(0xC31A) == r, 400)
                j.pulsa(J.FLECHA[r])
                j.insiste("ESPACIO", lambda: j.m.b(0xC315) & 0x80, cada=8)
                j.hasta(lambda: j.m.b(0xC315) == 0, 3000)
            except J.Atascado as e:
                raise RuntimeError("%s: %s" % (nombre, e))
    j.insiste("F5", lambda: j.m.b(0xC37E) == 2)
    j.hasta(lambda: j.m.b(0xC307) == 0x22, 6000)
    j.m.corre(120)
    c.guarda(nombre)


def prohibida(d):
    j, c = entrado(d)
    a = min((v[0], p) for p, v in R.desde(F.SALIDA, False).items() if p in F.PROHIBIDAS)[1]
    g, out, q = R.desde(F.SALIDA, False), [], a
    while q != F.SALIDA:
        _, q, r = g[q]
        out.append((r, 1))
    _hasta_aviso(j, c, out[::-1], 0x1E, "tunel_prohibido")


def limite(d):
    j, c = entrado(d)
    _hasta_aviso(j, c, [(2, 1), (3, 1)] * 90, 0x1B, "limite_de_casillas")


def claves(d):
    j = J.Jugador()
    c = Camara(j.m, d)
    j.portada()
    c.graba()
    j.escribe("ONNIJ")
    j.m.corre(400)
    j.pulsa("RETURN")
    j.m.corre(160)
    c.guarda("clave_ONNIJ")


# ------------------------------------------------------------ trozos de las partidas guardadas
def trozos(d, ruta, lista, solo):
    """lista: (nombre, desde, hasta, caja, cada, ritmo), en cuadros."""
    lista = [x for x in lista if not solo or x[0] in solo]
    if not lista:
        return
    g = J.carga(ruta)
    m = M.Maquina()
    camaras = [(Camara(m, d, cada), n, a, z, caja, ritmo) for n, a, z, caja, cada, ritmo in lista]

    def cada(q):
        for c, n, a, z, caja, ritmo in camaras:
            if a <= q.cuadro < z:
                c.caja = caja
                if c.k % c.cada == 0:
                    i = q.foto()
                    c.f.append(i.crop(caja).resize([4 * (caja[2] - caja[0]), 4 * (caja[3] - caja[1])], 0) if caja else i)
                c.k += 1
            elif q.cuadro == z:
                c.guarda(n, ritmo)
                c.f = []
        q.pinta(any(a - 2 <= q.cuadro < z for _, _, a, z, _, _ in camaras))
    m.cada = cada
    J.repite(m, g["teclas"], g["fin"] + 1)
    for c, n, *_ in camaras:
        if c.f:
            c.guarda(n)


def de_la_partida():
    g = J.carga()
    di = g["diario"]
    t = lambda s: next(c for c, _, q in di if q.startswith(s))      # noqa: E731
    out = []
    for i, (c, _, q) in enumerate(di):
        for s, n in R.NOMBRES.items():
            if q == "llega debajo de " + n:
                if s == 9:
                    out.append(("final", c, g["fin"], None, 3, 1))
                    continue
                k = i
                while not di[k][2].startswith(n + ": da"):
                    k += 1
                z = di[k + 1][0] if di[k + 1][2].startswith(n + ": compra") else di[k][0]
                out.append(("espia_" + FICHERO[s], c, z + 90, None, 3, 1))
    out += [("andar_espia", t("llega debajo de Suiza") + 230, t("Suiza: da") - 700, VENTANA, 3, 1),
            ("satelites", t("control de seguridad 1") - 1300, t("control de seguridad 1") + 120, None, 3, 1),
            ("mapa_a_ratos", t("aviso 1C") - 500, t("aviso 1C") + 800, None, 3, 1),
            ("mapa_perdido", t("aviso 1D") - 700, t("aviso 1D") + 700, None, 3, 1),
            ("partida_entera", 2100, g["fin"], None, 60, 10)]
    return out


def de_la_larga():
    g = J.carga(J.LARGA)
    t = lambda s: next(c for c, _, q in g["diario"] if q.startswith(s))      # noqa: E731
    z = t("en el panel")
    return [("entrada", t("clave: SESAMO") - 120, t("el control") + 120, None, 3, 1), ("laser", t("el control") + 100, t("prueba del laser") + 60, None, 3, 1),
            ("accidente", z - 1150, z, None, 3, 1)]


GUIONES = {"portada": portada, "hora": hora, "girar": giro_y_pared, "marcar_y_andar": marcar, "subir_y_bajar": ascensor, "control_fallado": pierde_control,
           "tunel_prohibido": prohibida, "limite_de_casillas": limite, "clave_ONNIJ": claves}


def main(d, solo=()):
    os.makedirs(d, exist_ok=True)
    for n, f in GUIONES.items():
        if not solo or n in solo:
            f(d)
    trozos(d, J.PARTIDA, de_la_partida(), solo)
    trozos(d, J.LARGA, de_la_larga(), solo)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
