#!/usr/bin/env python3
"""Juega Hacker entero, desde el encendido hasta la noticia del final, y guarda SOLO las teclas en tools/partida.json.

El viaje sale de tools/rutas.py. El jugador lee la RAM para saber cuando puede pulsar, pero no escribe nunca en ella. La partida se repite
despues con las teclas apuntadas y nada mas: repite().

Lo que mira, segun el listado: 0xC307 el texto en curso y 0xC309 por donde va, 0xC37E la fase, 0xC31A el rumbo, 0xC31B las casillas marcadas,
0xC315 en marcha, 0xC321 hay aviso, 0xC323 la altura, 0xC2F3 es de noche, 0xC303 el objeto que se ofrece, 0xC306 el que venden.

Uso:  jugador.py [--larga]    juega y guarda; con --larga, entrando sin la clave y pasando la prueba del laser (tools/partida_larga.json)
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
import maquina as Q  # noqa: E402
import rutas as R  # noqa: E402

PARTIDA, LARGA = os.path.join(AQUI, "partida.json"), os.path.join(AQUI, "partida_larga.json")
FLECHA = "arriba", "abajo", "derecha", "izquierda"             # rumbos 0 a 3
RESPUESTAS = {0x13: "MAGMA,LTD", 0x14: "AXD-0317479", 0x15: "HYDRAULIC", 0x16: "AUSTRALIA"}


class Atascado(Exception):
    pass


class Jugador:
    def __init__(self, m=None, dice=lambda *a: None):
        self.m, self.dice, self.teclas = m or Q.Maquina(), dice, []
        self.diario = []                               # [cuadro, casillas, que ha pasado]

    # ------------------------------------------------------------ las teclas, apuntadas
    def pon(self, *k):
        k = list(k)
        if not self.teclas or self.teclas[-1][1] != k:
            self.teclas.append([self.m.cuadro, k])
        self.m.tecla(*k)

    def pulsa(self, *k, cuadros=3, despues=3):
        self.pon(*k)
        self.m.corre(cuadros)
        self.pon()
        self.m.corre(despues)

    def hasta(self, que, tope=3000, nombre="?"):
        for _ in range(tope):
            if que():
                return
            self.m.corre(1)
        m = self.m
        raise Atascado("%s: texto %02X fase %d orden %d altura %02X aviso %02X pc %04X" % (
            nombre, m.b(0xC307), m.b(0xC37E), m.b(0xC322), m.b(0xC323), m.b(0xC321), m.z.pc))

    def insiste(self, k, que, tope=3000, cada=12, nombre="?"):
        """Aprieta k de vez en cuando hasta que pase algo."""
        for _ in range(tope // cada + 1):
            if que():
                return
            self.pulsa(k, cuadros=3, despues=cada - 3)
        raise Atascado(nombre)

    def apunta(self, que):
        self.diario.append([self.m.cuadro, self.m.b(0xC31E), que])
        self.dice("%7d  casilla %3d  %s" % (self.m.cuadro, self.m.b(0xC31E), que))

    # ------------------------------------------------------------ los textos
    def texto_acabado(self):
        """El del terminal ya esta entero en la pantalla (b00:4118)."""
        return F.c1(F.p1(0x4539 + 2 * self.m.b(0xC307)) + self.m.w(0xC309)) == 0xFF

    def frase_acabada(self):
        return F.c1(F.p1(0x5BD7 + 2 * self.m.b(0xC307)) + self.m.w(0xC309)) == 0xFF

    def escribe(self, s):
        self.hasta(self.texto_acabado, 6000, "el texto no acaba")
        self.m.corre(4)
        for c in s:
            self.pulsa(c)
        self.pulsa("RETURN")

    # ------------------------------------------------------------ la entrada
    def portada(self):
        m = self.m
        self.pon()
        self.hasta(lambda: m.b(0xC307) == 0x22 and m.w(0xC3A7) > 0x6DD0, 3000, "la portada")
        m.corre(60)
        self.pulsa("RETURN")
        self.hasta(lambda: m.b(0xC307) == 0 and m.b(0xC37E) == 2, 2000, "la clave")

    def entra(self, nombre="HACKER", hora=0):
        """Con la clave AUSTRALIA: del mapa al panel."""
        m = self.m
        self.escribe("AUSTRALIA")
        self.del_mapa(nombre, hora)

    def del_mapa(self, nombre, hora):
        m = self.m
        self.hasta(lambda: m.b(0xC307) == 0x0D and m.b(0xC37E) == 4, 2000, "el mapa")
        self.escribe(nombre)
        self.hasta(lambda: m.b(0xC307) == 0x0E and self.texto_acabado(), 4000, "la hora")
        while m.b(0xC2F2) != hora:
            self.pulsa("derecha" if (hora - m.b(0xC2F2)) % 48 > 24 else "izquierda")
        self.pulsa("ESPACIO")
        self.hasta(lambda: m.b(0xC307) == 0x0F and self.texto_acabado(), 4000, "la hora fijada")
        self.insiste("RETURN", lambda: m.b(0xC307) == 0x11, nombre="el accidente")
        self.hasta(self.texto_acabado, 9000, "el accidente")
        self.insiste("RETURN", lambda: m.b(0xC37E) == 0, nombre="el panel")
        self.listo()

    def entra_sin_clave(self, nombre="HACKER", hora=0, falla=False):
        """Dos claves malas, la ayuda (H) y otra mala: el control se estropea y deja pasar. Luego, la prueba del laser."""
        m = self.m
        for k, s in enumerate(("SESAMO", "PERRO", "H", "PERDON")):
            self.escribe(s)
            self.apunta("clave: " + s)
            m.corre(4)
        self.hasta(lambda: m.b(0xC307) == 4 and self.texto_acabado(), 12000, "no deja entrar")
        self.apunta("el control de la clave se estropea")
        self.insiste("RETURN", lambda: m.b(0xC307) == 5, nombre="el robot")
        self.hasta(self.texto_acabado, 9000)
        self.insiste("RETURN", lambda: m.b(0xC307) == 6, nombre="la prueba")
        self.hasta(self.texto_acabado, 9000)
        self.insiste("RETURN", lambda: m.b(0xC307) == 7, nombre="el primer blanco")
        self.laser(falla)
        self.hasta(lambda: m.b(0xC307) == 0x0C and self.texto_acabado(), 6000, "la prueba no acaba")
        self.apunta("prueba del laser pasada")
        self.insiste("RETURN", lambda: m.b(0xC307) == 0x0D, nombre="el mapa")
        self.del_mapa(nombre, hora)

    def apunta_mira(self, x, y):
        """La mira a (x, y): 0xC2F0 y 0xC2F1, un punto por cuadro."""
        m = self.m
        for _ in range(400):
            dx, dy = x - m.b(0xC2F0), y - m.b(0xC2F1)
            if not dx and not dy:
                break
            self.pon(*(["derecha" if dx > 0 else "izquierda"] if dx else []) + (["abajo" if dy > 0 else "arriba"] if dy else []))
            m.corre(1)
        self.pon()
        m.corre(3)

    def laser(self, falla=False):
        m = self.m
        if falla:
            self.hasta(lambda: m.b(0xC307) == 7 and self.texto_acabado(), 4000)
            self.apunta_mira(0x90, 0x90)
            self.pulsa("ESPACIO")
            self.apunta("disparo fallado")
        while m.b(0xC307) < 0x0C or m.b(0xC307) in (0x20, 0x21):
            t = m.b(0xC307)
            if not 7 <= t <= 0x0B:
                if t == 6:
                    self.hasta(self.texto_acabado, 4000)
                    self.insiste("RETURN", lambda: m.b(0xC307) == 7, nombre="otra vez la prueba")
                m.corre(1)
                continue
            self.hasta(lambda: self.texto_acabado() or m.b(0xC307) != t, 4000)
            a = 0x41C8 + 2 * (t - 7)
            self.apunta_mira(F.c1(a) + 7, F.c1(a + 1) + 7)
            self.insiste("ESPACIO", lambda: m.b(0xC307) != t, nombre="el blanco %d" % (t - 6))

    # ------------------------------------------------------------ el robot
    def listo(self):
        """Quieto, bajo tierra, con el panel a la vista."""
        m = self.m
        self.hasta(lambda: m.b(0xC37E) == 0 and m.b(0xC322) == 0 and m.b(0xC323) == 0x30 and m.b(0xC315) == 0 and m.b(0xC324) == 0 and m.b(0xC795) == 0
                   and m.b(0xC37F) == 0, 3000, "el robot no esta listo")

    def avisos(self):
        """Lee lo que haya pendiente con F5 y contesta."""
        m = self.m
        while m.b(0xC321) & 0x80:
            self.listo()
            n = m.b(0xC308)
            self.insiste("F5", lambda: m.b(0xC37E) == 2, nombre="F5")
            self.hasta(lambda: m.b(0xC307) == n, 600, "el aviso")
            if n in RESPUESTAS:
                while m.b(0xC307) in (n, 0x18):
                    self.escribe(RESPUESTAS[n])
                    m.corre(3)
                self.apunta("control de seguridad %d: %s" % (n - 0x12, RESPUESTAS[n]))
            else:
                self.apunta("aviso %02X" % n)
            for _ in range(2000):
                if m.b(0xC37E) == 0:
                    break
                if self.texto_acabado():
                    self.pulsa("RETURN", despues=9)
                m.corre(1)
            else:
                raise Atascado("no sale del aviso %02X" % n)
            self.listo()

    def tramo(self, r, n):
        """n casillas seguidas al rumbo r."""
        m = self.m
        while n:
            self.avisos()
            self.listo()
            self.insiste(FLECHA[r], lambda: m.b(0xC2ED) == r or m.b(0xC321) & 0x80, cada=10, nombre="el rumbo")
            self.pon()
            self.hasta(lambda: m.b(0xC31A) == r or m.b(0xC321) & 0x80, 400, "el giro")
            m.corre(4)
            if m.b(0xC321) & 0x80:
                continue
            k = min(n, 39)
            for _ in range(200):
                if m.b(0xC31B) >= k or m.b(0xC321) & 0x80:
                    break
                self.pulsa(FLECHA[r], cuadros=2, despues=2)
            if m.b(0xC321) & 0x80:
                # el aviso borra lo marcado y no andado
                self.avisos()
                continue
            antes = m.b(0xC31E)
            self.insiste("ESPACIO", lambda: m.b(0xC315) & 0x80 or m.b(0xC321) & 0x80, cada=8, nombre="andar")
            if not m.b(0xC315) & 0x80:
                continue
            self.hasta(lambda: m.b(0xC315) == 0 or m.b(0xC321) & 0x80, 9000, "no llega")
            if m.b(0xC321) & 0x80:
                self.hasta(lambda: m.b(0xC315) == 0, 9000, "no se para")
            n -= m.b(0xC31E) - antes
        self.avisos()

    def ve_a(self, sitio):
        m = self.m
        a = divmod(m.w(0xC378) - 0xC173, 40)
        for r, n in R.camino(a, R.SITIOS[sitio]):
            self.tramo(r, n)
        self.apunta("llega debajo de %s" % R.NOMBRES[sitio])

    # ------------------------------------------------------------ arriba
    def sube(self):
        m = self.m
        self.avisos()
        self.listo()
        self.insiste("F1", lambda: m.b(0xC322) == 1, nombre="F1")
        self.hasta(lambda: m.b(0xC2DE) & 0x80 and m.b(0xC323) == 0, 2000, "no sube")
        m.corre(20)
        if m.b(0xC2F3) & 0x80:
            self.insiste("F3", lambda: m.b(0xC2F4) & 0x80, nombre="F3")
            self.apunta("de noche: camara infrarroja")
        self.pon("derecha")
        self.hasta(lambda: m.b(0xC32A) == 22, 600, "la camara")
        self.pon()
        self.insiste("F4", lambda: m.b(0xC322) == 4, nombre="F4")
        self.hasta(lambda: m.b(0xC37E) == 1, 6000, "no viene nadie")

    def baja(self):
        m = self.m
        self.insiste("F2", lambda: m.b(0xC322) in (0, 2), cada=16, nombre="F2")
        self.listo()

    def da(self, objeto):
        """Ofrece ese objeto a cambio del trozo."""
        m = self.m
        self.hasta(self.frase_acabada, 4000, "que quiere")
        for _ in range(60):
            if m.b(0xC303) == objeto and m.b(0xC305) & 0x80:
                break
            self.pulsa("F1", cuadros=3, despues=5)
        self.pulsa("RETURN")
        self.hasta(lambda: m.b(0xC302) == 0xFF, 1200, "no lo acepta")
        self.hasta(lambda: m.b(0xC37E) == 6, 3000, "no da el trozo")
        m.corre(60)
        self.insiste("RETURN", lambda: m.b(0xC37E) == 1, cada=20, nombre="el documento")

    def compra(self, objetos):
        """Dice que si a esos y que no a los demas."""
        m = self.m
        faltan = set(objetos)
        while faltan:
            self.hasta(lambda: 0x38 <= m.b(0xC307) < 0x4D and self.frase_acabada() and m.b(0xC302) == 0, 4000, "no ofrece nada")
            o = m.b(0xC306)
            m.corre(3)
            if o in faltan:
                self.insiste("F4", lambda: m.b(0xC382 + o) == 0xFF, nombre="comprar")
                faltan.discard(o)
                self.hasta(lambda: m.b(0xC302) == 0, 3000, "no lo da")
            else:
                self.insiste("F5", lambda: m.b(0xC306) != o, nombre="no comprar")

    def final(self, imprime=False):
        """Washington: con los diez trozos, el agente ensena la noticia."""
        m = self.m
        self.hasta(lambda: m.b(0xC307) == 0x2A and self.frase_acabada(), 9000, "el agente no esta contento")
        self.insiste("RETURN", lambda: m.b(0xC307) == 0x2B, nombre="la impresora")
        self.hasta(self.frase_acabada, 6000)
        self.insiste("Y" if imprime else "N", lambda: m.b(0xC2E0) & 0x80, nombre="Y o N")
        self.apunta("la noticia")
        m.corre(400)

    def rescate(self):
        """Los diez trozos y Washington, por el viaje mas corto."""
        m = self.m
        self.avisos()
        _, sol = R.repartos()[0]
        for s in R.viaje(sol)[1]:
            self.ve_a(s)
            self.sube()
            if s == 9:
                self.final()
                break
            self.da(sol[s])
            self.apunta("%s: da el objeto %02X" % (R.NOMBRES[s], sol[s]))
            c = [o for o in sol.values() if o and F.DUENOS[o] == s]
            if c:
                self.compra(c)
                self.apunta("%s: compra %s; quedan %d $" % (R.NOMBRES[s], ", ".join("%02X" % o for o in c), m.b(0xC382) * 100))
            self.baja()


def repite(m, teclas, fin=None):
    """Aprieta lo apuntado, cada cosa en su cuadro, y nada mas."""
    for c, k in teclas:
        if fin is not None and c >= fin:
            break
        while m.cuadro < c:
            m.corre(min(c - m.cuadro, 600) if not m.cada else 1)
        m.tecla(*k)
    if fin is not None:
        while m.cuadro < fin:
            m.corre(1 if m.cada else min(fin - m.cuadro, 600))


def carga(ruta=PARTIDA):
    with open(ruta, encoding="utf-8") as f:
        return json.load(f)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    larga = "--larga" in sys.argv
    j = Jugador(dice=lambda s: print(s, flush=True))
    j.portada()
    (j.entra_sin_clave if larga else j.entra)()
    j.apunta("en el panel del robot")
    try:
        j.rescate()
    except Atascado as e:
        print("ATASCADO", e, "trozos", j.m.trozo(0xC361, 12).hex(), "lleva", j.m.trozo(0xC382, 22).hex())
        j.m.pinta(); j.m.corre(2); j.m.foto().save(os.path.join(Q.RAIZ, "work", "_atascado.png"))
        sys.exit(1)
    with open(LARGA if larga else PARTIDA, "w", encoding="utf-8", newline="\n") as f:
        json.dump({"fin": j.m.cuadro, "diario": j.diario, "teclas": j.teclas}, f, ensure_ascii=False, separators=(",", ":"))
    print("guardada: %d cambios de tecla, %d cuadros" % (len(j.teclas), j.m.cuadro))
