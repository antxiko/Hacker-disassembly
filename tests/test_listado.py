"""Lo que se afirma de Hacker, comprobado contra los bytes del cartucho y su listado. Sin numpy ni PIL."""
import hashlib
import json
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import rutas as R  # noqa: E402
import texto as T  # noqa: E402

SHA = "cc4f1938d56528928ff46e1365aea43d7d6dcfc02c1e64763693a59c9569f00a"
_D = {}


def ins(b):
    """{direccion: (instruccion, comentario)} del listado del banco b."""
    if b not in _D:
        out = {}
        with open(os.path.join(RAIZ, "src", "hacker_b%02X.asm" % b), encoding="utf-8") as f:
            for ln in f:
                g = re.match(r"^\t(\S[^;]*?)\s*;([0-9a-f]{4})\b(.*)$", ln)
                if g and not g.group(1).startswith("def"):
                    out[int(g.group(2), 16)] = (re.sub(r"\s+", " ", g.group(1)), g.group(3).strip(" ;"))
        _D[b] = out
    return _D[b]


def bs(a, n):
    return list(F.D[a - 0x4000:a - 0x4000 + n])


class Cartucho(unittest.TestCase):
    def test_la_rom_y_la_reensamblada(self):
        self.assertEqual(hashlib.sha256(F.D).hexdigest(), SHA)
        with open(os.path.join(RAIZ, "work", "reensamblada.rom"), "rb") as f:
            self.assertEqual(hashlib.sha256(f.read()).hexdigest(), SHA)

    def test_ni_un_byte_sin_explicar(self):
        r = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "presupuesto.py")], capture_output=True, text=True)
        self.assertIn("TOTAL sin explicar: 0 bytes", r.stdout)

    def test_comentarios_y_nombres(self):
        n = c = 0
        for b in (0, 1):
            for a, (t, com) in ins(b).items():
                n, c = n + 1, c + bool(com)
                self.assertNotRegex(t, r"^call (?:L_|sub_)", "b%02X:%04X" % (b, a))
        self.assertEqual(n, 7199)
        self.assertGreater(c / n, 0.5)

    def test_solo_dos_bancos_con_codigo(self):
        for b in range(2, 8):
            self.assertEqual(ins(b), {})

    def test_ningun_nombre_de_otro_juego(self):
        mal = re.compile(r"super runner|ultima ?(?:iii|3)|project ?a2|butamaru|dragon ?buster|exterlien|pharaoh|sosaria|pitfall", re.I)
        for d in ("src", "tools"):
            for f in os.listdir(os.path.join(RAIZ, d)):
                r = os.path.join(RAIZ, d, f)
                if os.path.isfile(r):
                    with open(r, encoding="utf-8") as h:
                        self.assertIsNone(mal.search(h.read()), f)


class Codigo(unittest.TestCase):
    def test_lo_que_no_llama_nadie(self):
        """vram_lee (b01:8390), b01:A6DE y el `ret` de b01:A7B7: ninguna instruccion las nombra ni cae en ellas."""
        t = [(b, a, x[0]) for b in (0, 1) for a, x in ins(b).items()]
        for a in (0x8390, 0xA6DE, 0xA7B7):
            self.assertEqual([x for x in t if re.search("0?%04x" % a, x[2]) or x[1] == a], [], "%04X" % a)
        self.assertEqual([ins(1)[a][0].split()[0] for a in (0x838F, 0xA6DB, 0xA7B6)], ["ret", "jp", "ret"])

    def test_un_solo_reparto(self):
        """b00:53A5 lee siempre el puntero de 54D0, que es la primera tabla."""
        self.assertEqual(ins(0)[0x53A5][0], "ld hl,054d0h")
        self.assertEqual(F.p1(0x54D0), 0x54D2)
        self.assertEqual([F.p1(0x54C2 + 2 * i) for i in range(8)], [0x54D2 + 24 * i for i in range(7)] + [0x54D2])

    def test_el_nombre_se_escribe_en_la_rom(self):
        self.assertEqual((ins(1)[0xB1C8][0], ins(1)[0xB1DE][0]), ("ld de,0ba91h", "ld de,0bcf7h"))
        self.assertEqual(bytes(bs(0xBA91, 17)), b"an anonymous hero")
        self.assertEqual(bytes(bs(0xBCF7, 17)), b"This ComputerWhiz")

    def test_limite_de_casillas(self):
        self.assertEqual((ins(0)[0x6A4B][0], ins(0)[0x6A4F][0]), ("cp 0aeh", "ld a,01bh"))
        self.assertEqual(F.AVISOS_CASILLAS, [10, 28, 55])

    def test_erratas(self):
        t = T.todos()
        self.assertIn("Activisition", t[0x6D84])
        self.assertIn("jewles", t[0x645A])


class Reglas(unittest.TestCase):
    def test_dinero_y_precios(self):
        self.assertEqual(F.DUENOS[0] * 100, 22800)
        self.assertEqual([p * 100 for p in F.PRECIOS], [5000, 300, 300, 2000, 2000, 900, 9500, 1500, 200, 2000, 2000, 9500, 200, 1000, 1000, 1500, 1000, 5000, 1000, 500, 700])
        for i in range(1, 21):                       # lo que se cobra es lo que se dice
            t = T.linea(T.crudo(T.espia(0x38 + i)))
            self.assertIn("($%d)" % (F.PRECIOS[i] * 100), t)

    def test_solo_hay_una_solucion(self):
        r = R.repartos()
        self.assertEqual(len(r), 1)
        g, sol = r[0]
        self.assertEqual(g * 100, 22700)
        self.assertEqual(R.viaje(sol), (173, (11, 3, 10, 7, 2, 0, 5, 8, 4, 1, 9)))
        o = R.ordenes(sol)
        self.assertEqual((sum(o.values()), min(o), o[173], sorted(o)[1]), (1008, 173, 1, 177))

    def test_las_otras_seis_tablas(self):
        for k in range(1, 7):
            r = R.repartos(cual=k)
            self.assertEqual(r[0][0], 227)
            self.assertEqual(R.viaje(r[0][1])[0], 173)

    def test_tuneles(self):
        self.assertEqual((F.SALIDA, F.PROHIBIDAS), ((7, 26), [(7, 6), (6, 8), (6, 9), (8, 8)]))
        for f in range(1, 9):                        # todo tunel tiene vuelta
            for c in range(40):
                for b, df, dc, o in ((1, -1, 0, 2), (2, 1, 0, 1), (4, 0, 1, 8), (8, 0, -1, 4)):
                    if F.tuneles(f, c) & b:
                        self.assertTrue(F.tuneles(f + df, c + dc) & o)
        a, b = F.rejilla(), F.tramos()
        self.assertEqual((len(a), len(b), len(a & b)), (251, 273, 160))

    def test_respuestas(self):
        self.assertEqual([bytes(bs(F.p1(0x4507 + 2 * i), F.c1(0x4535 + i) + 1)) for i in range(4)], [b"MAGMA,LTD", b"AXD-0317479", b"HYDRAULIC", b"AUSTRALIA"])


class Textos(unittest.TestCase):
    def test_las_traducciones(self):
        t = T.todos()
        with open(os.path.join(RAIZ, "tools", "traducciones.tsv"), encoding="utf-8") as f:
            fs = [ln.rstrip("\n").split("\t") for ln in f][1:]
        self.assertEqual(len(fs), len(t))
        for d, o, e, i in fs:
            self.assertEqual(o, t[int(d[3:], 16)], d)
            self.assertTrue(e and i, d)

    def test_los_idiomas(self):
        with open(os.path.join(RAIZ, "tools", "idiomas.tsv"), encoding="utf-8") as f:
            fs = [ln.rstrip("\n").split("\t") for ln in f][1:]
        self.assertEqual(len(fs), 41)
        self.assertEqual({x[4] for x in fs}, {"si", "no"})


class Dibujos(unittest.TestCase):
    def test_los_comprimidos(self):
        """Los 18 dibujos acaban en su 0 y miden lineas enteras."""
        n = [len(F.dibujo(i)) for i in range(18)]
        self.assertEqual(n, [7168] * 13 + [12928, 15360, 8960, 13952, 27136])

    def test_los_restos(self):
        """Los bancos 4 y 5 acaban con el final repetido de los decorados del Caribe y de Grecia."""
        caribe, grecia = F.dibujo(9), F.dibujo(11)
        a, b = F.abre(4, 0x77C9)[0], F.abre(5, 0x7C79)[0]
        self.assertEqual((len(a), len(b)), (3984, 1347))
        self.assertEqual(a[-3136:], caribe[-3136:])
        self.assertEqual(b[-1244:], grecia[-1244:])


class Partidas(unittest.TestCase):
    def test_solo_teclas(self):
        for n in ("partida.json", "partida_larga.json"):
            with open(os.path.join(RAIZ, "tools", n), encoding="utf-8") as f:
                g = json.load(f)
            self.assertEqual(set(g), {"fin", "diario", "teclas"})
            self.assertEqual(g["diario"][-1][1:], [173, "la noticia"])
            self.assertTrue(all(a[0] <= b[0] for a, b in zip(g["teclas"], g["teclas"][1:])))
        with open(os.path.join(RAIZ, "tools", "jugador.py"), encoding="utf-8") as f:
            self.assertNotIn("m.pon(", f.read())


if __name__ == "__main__":
    unittest.main()
