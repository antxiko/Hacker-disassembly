"""Hacker ejecutado: el cartucho en tools/maquina.c, con la BIOS de un MSX2 (variable MSX2_ROMS). Sin BIOS, fallan."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja as K  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402
import pruebas as X  # noqa: E402
import sonidos as S  # noqa: E402


class LoDibujado(unittest.TestCase):
    def test_todo_lo_dibujado(self):
        """Portadas, laser, paneles, mapas, decorados, espias, documentos y noticia: ni un punto distinto."""
        K.TODO.clear()
        self.assertEqual(K.main(), 0)
        self.assertEqual(len(K.TODO), 72)
        self.assertEqual(sum(t for _, t, _ in K.TODO), 2099200)


class LaPartida(unittest.TestCase):
    def test_acaba_solo_con_teclas(self):
        self.assertEqual(X.final(), {"casillas": 173, "dinero": 100, "trozos": 12, "nombre": "Hacker", "quieto": 0xB264})

    def test_la_larga(self):
        """Entrando sin la clave y pasando la prueba del laser."""
        g = J.carga(J.LARGA)
        m = M.Maquina()
        J.repite(m, g["teclas"], g["fin"])
        self.assertEqual((m.b(0xC2E0), m.b(0xC31E), m.b(0xC2DF)), (0xFF, 173, 0xFF))

    def test_la_impresora(self):
        r = X.impresora()
        self.assertEqual((r["bytes"], r["pasadas"]), (27389, 52))

    def test_la_pila(self):
        """La pila baja hasta 0xF339; las rutinas de los puertos acaban en 0xF30E."""
        self.assertEqual(X.pila()["minimo"], 0xF339)


class Reglas(unittest.TestCase):
    def test_claves(self):
        r = X.claves()
        self.assertEqual((r["AUSTRALIA"]["texto"], r["AUSTRALIA"]["deprisa"]), (0x0D, 0xFF))
        self.assertEqual((r["TITLE"]["texto"], r["TITLE"]["deprisa"]), (0x22, 0xFF))
        self.assertEqual(r["ONNIJ"]["final"], 0xF0)
        self.assertEqual(r["tras ONNIJ"], {"texto": 0x22, "final": 0})
        self.assertEqual((r["PERRO"]["texto"], r["H"]["texto"], r["HOLA"]["texto"]), (1, 3, 3))

    def test_teclado(self):
        self.assertEqual(X.teclado(), {"A": 1, "CODE+A": 0, "SHIFT+1": 1, "SHIFT+A": 0, "SHIFT+,": 0, ",": 1, "5": 1})

    def test_perder(self):
        self.assertEqual(X.prohibida(), {"aviso": 0x1E, "casillas": 36, "portada": True})
        self.assertEqual(X.limite(), {"aviso": 0x1B, "casillas": 174, "portada": True})
        self.assertEqual(X.control(), {"fallos": [1, 2, 3], "texto": 0x1A, "portada": True})

    def test_protector(self):
        self.assertEqual(X.protector(), {"cuadros": 262144, "apagada": True, "enciende": True})

    def test_el_arreglo_del_turbo_r(self):
        """Lleva las rutinas a 0xF39A y rompe la noticia: b01:B32B pasa de `jp` a `call`, y cae en la rutina de las letras."""
        if not X.os.path.exists(X.AFICIONADO):
            self.skipTest("hace falta el otro volcado: HACKER_TURBO_R=ruta")
        r = X.turbo_r()
        self.assertEqual((r["rutinas"], r["para_en"], r["filas_que_faltaban"]), ("d398c9db98c9d399c9d39ac9db99c9", 0xB33C, 5))


class Sonidos(unittest.TestCase):
    def test_suenan(self):
        for n in S.EFECTOS:
            c, _ = S.efecto(n)
            self.assertTrue(any(v & 15 for q in c for r, v in q if r in (8, 9, 10)), n)
        c, v = S.musica()
        self.assertEqual((len(c), v), (1282, 1))


if __name__ == "__main__":
    unittest.main()
