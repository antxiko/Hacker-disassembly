#!/usr/bin/env python3
"""Lo que se afirma de Hacker, comprobado ejecutando el cartucho. Cada prueba devuelve un diccionario; tests/test_juego.py mira lo que dan.

Uso:  pruebas.py [nombre...]      claves, teclado, prohibida, limite, control, final, impresora, turbo_r, protector, pila
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402
import rutas as R  # noqa: E402

PAPEL = os.path.join(F.RAIZ, "work", "papel.bin")
AFICIONADO = os.environ.get("HACKER_TURBO_R", "")  # el volcado [f Turbo R by JAM], si se tiene


def en_la_clave():
    j = J.Jugador()
    j.portada()
    return j


def dentro():
    j = en_la_clave()
    j.entra()
    return j


def claves():
    """A donde lleva cada palabra en la entrada."""
    j = en_la_clave()
    e, out = j.m.guarda(), {}
    for s in ("AUSTRALIA", "TITLE", "ONNIJ", "PERRO", "H", "HOLA"):
        j.m.carga(e)
        j.teclas = []
        j.escribe(s)
        j.m.corre(200)
        out[s] = dict(texto=j.m.b(0xC307), deprisa=j.m.b(0xC2DF), final=j.m.b(0xC2E0), fase=j.m.b(0xC37E))
    # la clave ONNIJ vuelve a la portada
    j.m.carga(e)
    j.teclas = []
    j.escribe("ONNIJ")
    j.m.corre(500)
    j.pulsa("RETURN")
    j.m.corre(500)
    out["tras ONNIJ"] = dict(texto=j.m.b(0xC307), final=j.m.b(0xC2E0))
    return out


def teclado():
    """Que teclas escriben: {teclas: letras que entran}."""
    j = en_la_clave()
    j.hasta(j.texto_acabado)
    j.m.corre(4)
    out = {}
    for k in (("A",), ("CODE", "A"), ("SHIFT", "1"), ("SHIFT", "A"), ("SHIFT", ","), (",",), ("5",)):
        n = j.m.b(0xC2F5)
        j.pulsa(*k)
        out["+".join(k)] = j.m.b(0xC2F5) - n
    return out


def _hasta_el_aviso(j, camino):
    m = j.m
    for r, n in camino:
        for _ in range(n):
            if m.b(0xC308) in (0x1E, 0x1B) and m.b(0xC321) & 0x80:
                return
            try:
                j.tramo(r, 1)
            except J.Atascado:
                return


def _donde_acaba(j):
    m = j.m
    n = m.b(0xC308)
    j.hasta(lambda: m.b(0xC307) == 0x22, 6000, "no acaba")
    return dict(aviso=n, casillas=m.b(0xC31E), portada=m.b(0xC307) == 0x22)


def prohibida():
    j = dentro()
    g, out, q = R.desde(F.SALIDA, False), [], min((v[0], p) for p, v in R.desde(F.SALIDA, False).items() if p in F.PROHIBIDAS)[1]
    while q != F.SALIDA:
        _, q, r = g[q]
        out.append((r, 1))
    _hasta_el_aviso(j, out[::-1])
    return _donde_acaba(j)


def limite():
    j = dentro()
    _hasta_el_aviso(j, [(2, 1), (3, 1)] * 90)
    return _donde_acaba(j)


def control():
    """Tres respuestas malas, en la partida de siempre, al llegar al primer control."""
    g = J.carga()
    t = next(c for c, _, q in g["diario"] if q.startswith("control de seguridad 1"))
    m = M.Maquina()
    for c, k in g["teclas"]:
        while m.cuadro < c:
            m.corre(1)
            if m.b(0xC37E) == 2 and m.b(0xC307) == 0x13:
                break
        if (m.b(0xC37E) == 2 and m.b(0xC307) == 0x13) or m.cuadro > t:
            break
        m.tecla(*k)
    j = J.Jugador(m)
    j.pon()
    fallos = []
    for _ in range(3):
        j.hasta(lambda: m.b(0xC307) == 0x13, 2000)
        j.escribe("NO")
        m.corre(3)
        fallos.append(m.b(0xC320))
    return dict(fallos=fallos, texto=m.b(0xC307), portada=j.hasta(lambda: m.b(0xC307) == 0x22, 6000) is None)


def final():
    """El final de verdad: la noticia, y luego nada; y las escrituras del nombre, que caen en la ROM."""
    g = J.carga()
    m = M.Maquina()
    J.repite(m, g["teclas"], g["fin"])
    out = dict(casillas=m.b(0xC31E), dinero=m.b(0xC382) * 100, trozos=sum(m.trozo(0xC361, 12)), nombre=m.trozo(0xC331, 17).rstrip(b"\0").decode())
    m.tecla("RETURN")
    m.corre(5)
    m.tecla()
    m.corre(3000)
    a = m.z.pc
    m.corre(3000)
    out["quieto"] = a if a == m.z.pc else None
    return out


def impresora():
    """La partida entera diciendo que si hay impresora: los bytes, a work/papel.bin."""
    g = J.carga()
    m = M.Maquina()
    c0 = [c for c, k in g["teclas"] if k == ["N"]][-1]
    J.repite(m, g["teclas"], c0)
    m.tecla("Y")
    m.corre(12)
    m.tecla()
    m.corre(6000)
    b = bytes(m.papel[:m._npapel.value])
    with open(PAPEL, "wb") as f:
        f.write(b)
    return dict(bytes=len(b), pasadas=b.count(b"\x1bS0512"), principio=b[:6])


def turbo_r():
    """El arreglo de aficionado: a donde lleva sus rutinas y que pasa al pintar la noticia."""
    with open(AFICIONADO, "rb") as f:
        r = f.read()
    m = M.Maquina(rom=r)
    j = J.Jugador(m)
    j.portada()
    j.escribe("ONNIJ")
    rutinas = m.trozo(0xF39A, 15)
    a = m.hasta(0xB2E4, 0xB33C, 0x0000, 0x0038, tope=2000)      # B2E4: cabecera acabada; B33C: una letra, sin haber acabado
    fila = m.b(0xC7C8)
    m.corre(300)
    return dict(rutinas=rutinas.hex(), para_en=a, filas_que_faltaban=fila, pc=m.z.pc)


def protector(cuadros=4 * 65536 + 600):
    """Sin tocar nada en el panel, la pantalla se apaga; una tecla la enciende."""
    j = dentro()
    m = j.m
    m.tecla()
    n0 = m.cuadro
    while not m.b(0xC37F) & 0x80 and m.cuadro < n0 + cuadros:
        m.corre(256)
    out = dict(cuadros=m.cuadro - n0, apagada=not m.vr[1] & 0x40 if m.corre(4) else None)
    j.pulsa("ESPACIO")
    m.corre(10)
    out["enciende"] = bool(m.vr[1] & 0x40)
    return out


def pila():
    """Lo mas abajo que llega la pila en la partida entera; las rutinas de los puertos acaban en 0xF30E."""
    g = J.carga()
    m = M.Maquina()

    def cada(q):
        if q.cuadro == 1000:
            q.sp_min.value = 0xFFFF
    m.cada = cada
    J.repite(m, g["teclas"], g["fin"])
    return dict(minimo=m.sp_min.value)


PRUEBAS = {f.__name__: f for f in (claves, teclado, prohibida, limite, control, final, impresora, turbo_r, protector, pila)}

if __name__ == "__main__":
    for n in sys.argv[1:] or PRUEBAS:
        print(n, PRUEBAS[n](), flush=True)
