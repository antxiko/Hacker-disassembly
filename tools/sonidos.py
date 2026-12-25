#!/usr/bin/env python3
"""La musica de la portada y todos los efectos, ejecutando el cartucho: lo que escribe en el PSG va a tools/psg_sintesis.py.

La musica se graba en la portada, sola. Cada efecto se pone llamando a su rutina desde un bucle en la RAM (`call rutina`, y luego, cuadro a cuadro,
b01:82D1 y b01:8F86, como hace el juego). El motor y la basura de la clave se graban jugando, con las teclas.

Uso: sonidos.py <carpeta> [nombre...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402
import psg_sintesis as P  # noqa: E402

HZ = 3579545 / M.CUADRO
SITIO = 0xED00
# nombre: (rutina, {variables que mira}, da vueltas)
EFECTOS = {
    "sonar": (0x7282, {0xC2EA: 0}, False), "letra": (0x732B, {0xC30F: 0x41}, False), "panel": (0x7371, {0xC2EC: 1}, True),
    "aviso": (0x745E, {}, False), "disparo_laser": (0x74AC, {}, False), "ascensor": (0x7546, {0xC324: 9}, False),
    "entrega": (0x7647, {0xC2F9: 0x10}, False), "paso": (0x76DC, {}, False), "alarma": (0x7707, {}, True),
}


def musica():
    """(cuadros, vuelta): hasta que las tres voces vuelven a la vez a su principio, dos veces."""
    m = M.Maquina()
    m.tecla()
    m.hasta(0x6CC8)
    m.sonidos()
    out, visto = [], []
    tres = [tuple(m.w(0xC3A6 + 20 * v + 3) for v in range(3))][0]
    for k in range(60 * 200):
        m.corre(1)
        out.append([(r, v) for _, r, v in m.sonidos() if r < 14])
        e = tuple((m.w(0xC3A6 + 20 * v + 1), m.w(0xC3A6 + 20 * v + 5)) for v in range(3))
        if e in visto and k > 400:
            return out, visto.index(e)
        visto.append(e)
    raise RuntimeError("no da la vuelta %s" % (tres,))


def efecto(nombre):
    """Los cuadros del efecto; y si da vueltas, cuanto dura una."""
    rutina, var, vueltas = EFECTOS[nombre]
    j = J.Jugador()
    j.portada()
    j.entra()
    m = j.m
    m.tecla()
    m.hasta(0x8033)
    for i in range(30 * 10):
        m.pon(0xC476 + i, 0)                          # las fichas, vacias
    m.pon(SITIO, 0xCD, rutina & 255, rutina >> 8, 0xCD, 0xD1, 0x82, 0xCD, 0x86, 0x8F, 0x18, 0xF8)
    for a, v in var.items():
        m.pon(a, v)
    m.z.pc, m.z.sp = SITIO, 0xF37F
    m.sonidos()
    out = []
    for k in range(60 * 30):
        m.corre(1)
        out.append([(r, v) for _, r, v in m.sonidos() if r < 14])
        if not vueltas and k > 3 and not any(m.b(0xC476 + 10 * i) for i in range(30)):
            return out + [[]] * 10, None
        if vueltas and k > 60 * 4:
            return out, 0
    raise RuntimeError(nombre)


def motor():
    """Doce casillas seguidas: arranca, corre, frena y se para."""
    j = J.Jugador()
    j.portada()
    j.entra()
    m, out = j.m, []
    j.pon("derecha")
    j.hasta(lambda: m.b(0xC31A) == 2, 900)
    for _ in range(200):
        if m.b(0xC31B) >= 9:
            break
        j.pulsa("derecha", cuadros=2, despues=2)
    m.corre(40)
    m.sonidos()
    m.cada = lambda q: out.append([(r, v) for _, r, v in q.sonidos() if r < 14])
    j.pulsa("ESPACIO")
    j.hasta(lambda: m.b(0xC315) == 0, 3000)
    m.corre(10)
    return out, None


def basura():
    """El trozo de la clave rechazada: pitidos al azar."""
    j = J.Jugador()
    j.portada()
    for s in ("PERRO", "H", "PERRO"):
        j.escribe(s)
    m, out = j.m, []
    j.hasta(lambda: m.b(0xC307) == 4 and m.w(0xC309) > 0x94, 6000)
    m.sonidos()
    m.cada = lambda q: out.append([(r, v) for _, r, v in q.sonidos() if r < 14])
    j.hasta(lambda: m.w(0xC309) > 0xE0, 3000)
    return out, None


def main(d, solo=()):
    os.makedirs(d, exist_ok=True)
    n = 0
    lista = [("musica_portada", musica), ("efecto_motor", motor), ("efecto_basura", basura)] + [("efecto_" + k, lambda k=k: efecto(k)) for k in EFECTOS]
    for nom, f in lista:
        if solo and nom not in solo:
            continue
        c, v = f()
        if nom == "musica_portada":
            q, fund = P.desarrolla(c + c[v:], v, fundido=6.0)
        elif v is not None:
            q, fund = c, 60
        else:
            q, fund = c + [[(8, 0), (9, 0), (10, 0)]] * 12, 0
        P.a_mp3(P.sintetiza(q, hz=HZ), os.path.join(d, nom + ".mp3"), fund)
        n += 1
        print("%-28s %6.2f s%s" % (nom, len(c) / HZ, "" if v is None else "; vuelta desde %.2f s" % (v / HZ)), flush=True)
    print("%d MP3" % n)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
