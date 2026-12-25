#!/usr/bin/env python3
"""Los textos de Hacker, leidos de la ROM con sus tres tablas de punteros.

  b00:4539  el terminal: lo que se escribe cuando 0xC307 vale 0 a 0x21
  b00:5BD7  la conversacion con los espias: 0xC307 de 0 a 0x4C
  b00:5C71  los objetos que se ofrecen (0xC303, 0 a 21); b00:5BA3 es el dinero cuando pasa de 5.000
  b01       la noticia del final (B9xx a BEED) y la despedida

Los codigos son ASCII y katakana de media anchura (JIS X 0201); un 0xDE o 0xDF detras de una letra la hace sonora
(b01:A621). 0x0D es salto de linea, 0xF0 a 0xFE una pausa y 0xFF el final (b00:52C7, b00:4117).

Uso:  texto.py          los lista todos con su direccion
"""
import os
import sys
import unicodedata

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def rom():
    with open(os.path.join(RAIZ, "hacker.rom"), "rb") as f:
        return f.read()


D = rom()


def b(a):
    """El byte de la direccion a (bancos 0 y 1)."""
    return D[a - 0x4000]


def w(a):
    return b(a) | b(a + 1) << 8


def crudo(a, fin=(0xFF,), tope=2000):
    out = bytearray()
    while b(a) not in fin and len(out) < tope:
        out.append(b(a))
        a += 1
    return bytes(out)


def decodifica(bs, saltos="\n"):
    out = ""
    for c in bs:
        if c == 0x0D:
            out += saltos
        elif c in (0, 0x7F, 0x80):                    # relleno, borrado y pausa
            continue
        elif 0xF0 <= c < 0xFF:
            continue
        elif c < 0x80:
            out += chr(c)
        elif 0xA1 <= c <= 0xDF:
            out += bytes([c]).decode("shift_jis")
        else:
            out += "<%02X>" % c
    return unicodedata.normalize("NFKC", out).replace("゙", "").replace("゚", "")


TERMINAL, N_TERMINAL = 0x4539, 0x22
ESPIAS, N_ESPIAS = 0x5BD7, 0x4D
OBJETOS, N_OBJETOS = 0x5C71, 22


def terminal(i):
    return w(TERMINAL + 2 * i)


def espia(i):
    return w(ESPIAS + 2 * i)


def objeto(i):
    return w(OBJETOS + 2 * i)


def linea(bs):
    """En una linea: los saltos, " / "."""
    return " / ".join(x.strip() for x in decodifica(bs).split("\n") if x.strip())


def todos():
    """{direccion: texto original en una linea} de todo lo que se lee en el juego, menos el documento, que va en piezas."""
    out = {}

    def pon(a, bs):
        out[a] = linea(bs)
    for a, n in ((0x434A, 9), (0x4353, 5), (0x4358, 5), (0x450F, 9), (0x4518, 11), (0x4523, 9), (0x452C, 9)):
        pon(a, bytes(b(a + i) for i in range(n)))
    for i in range(N_TERMINAL):
        pon(terminal(i), crudo(terminal(i)))
    pon(0x5BA3, crudo(0x5BA3, (0x29,)))
    pon(0x5BC7, bytes(b(0x5BC7 + i) for i in range(8)))
    pon(0x5BCF, bytes(b(0x5BCF + i) for i in range(8)))
    for i in range(N_ESPIAS):
        if i != 0x38:                                 # el dinero no se vende: su entrada apunta al nombre
            pon(espia(i), crudo(espia(i)))
    for i in range(N_OBJETOS):
        pon(objeto(i), crudo(objeto(i), (0x29, 0xFF)))
    for a in (0x6D73, 0x6D84, 0x6DA1, 0x6DB4):
        pon(a, crudo(a + 3, (0,)))
    pon(0xB278, crudo(0xB27A, (0,)))
    pon(0xBA66, crudo(0xBA66))
    pon(0xBECA, crudo(0xBECA))
    return out


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    for nom, f, n in (("TERMINAL", terminal, N_TERMINAL), ("ESPIAS", espia, N_ESPIAS), ("OBJETOS", objeto, N_OBJETOS)):
        print("=== " + nom)
        for i in range(n):
            a = f(i)
            fin = (0xFF,) if nom != "OBJETOS" else (0x29, 0xFF)
            bs = crudo(a, fin)
            print("--- %02X %04X-%04X %r" % (i, a, a + len(bs), decodifica(bs)))
