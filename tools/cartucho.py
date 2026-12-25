"""Lo que la maquinaria (tools/bancos.py) necesita saber de ESTE cartucho, medido en los bytes de la ROM.

MegaROM ASCII de 16 KB, 128 KB, 8 bancos. Registros: 0x6000 -> ventana 0x4000, 0x7000 -> ventana 0x8000.
Todo el codigo esta en los bancos 0 (0x4000) y 1 (0x8000), que son los de casa; los bancos 2 a 7 solo llevan datos
y se asoman un momento por 0x4000 (b01:8D4E y b01:BFC7) para volver enseguida al 0.
"""
TAM = 0x4000
BANCOS = list(range(8))
ORG = {0: 0x4000, 1: 0x8000, 2: 0x4000, 3: 0x4000, 4: 0x4000, 5: 0x4000, 6: 0x4000, 7: 0x4000}


def nombre(b):
    return "b%02X" % b


# Modulos: nombre -> (desplazamiento en la ROM, bytes, org)
MODULOS = {nombre(b): (b * TAM, TAM, ORG[b]) for b in BANCOS}
ORDEN = [nombre(b) for b in BANCOS]

# Tablas de saltos: (modulo, tabla, entradas)
TABLAS = [
    ("b00", 0x5285, 6),    # b00:5255, segun 0xC322
    ("b01", 0x8106, 4),    # b01:8105, segun 0xC330 (el turno de la interrupcion)
    ("b01", 0x813D, 7),    # b01:813C, segun 0xC37E (la fase del juego)
]


if __name__ == "__main__":
    import sys
    if len(sys.argv) == 3 and sys.argv[1] == "org":
        print("%#06x" % MODULOS["b" + sys.argv[2].upper()][2])
