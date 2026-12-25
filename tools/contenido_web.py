#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Hacker'
EDITOR = 'Activision / Pony Canyon'
ANIO = 1988
REPOSITORIO = 'https://github.com/antxiko/Hacker-disassembly'
SHA1 = '920f141db0d42952130855ac1dce446c327e7d9c'
TAM = 131072
CODIGO = 13550
DATOS = 117522
RUTINAS = 852
INSTRUCCIONES = 7199
COMENTARIOS = 3777


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Hacker</em> es un juego de Activision, en la versi&oacute;n de Pony Canyon de 1988, para MSX. Todos los derechos '
       'sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y '
       'la imagen del original no se distribuye.',
 'en': '<em>Hacker</em> is a 1988 Pony Canyon and Activision game for the MSX. All rights in the game remain with their holders. '
       'This is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Hacker (MSX2) - desensamblado comentado',
        'claim': 'Enciendes y te piden una clave. <b>Nada m&aacute;s: ni a qu&eacute; se juega ni con qu&eacute; teclas.</b> '
                 'Aqu&iacute; est&aacute; todo lo que el juego calla: los t&uacute;neles de verdad, qu&eacute; quiere cada '
                 'esp&iacute;a y <b>la &uacute;nica manera de acabarlo</b>, que gasta los 173 pasos justos. Y sus secretos: '
                 '<b>una clave que lleva derecho al final</b> y un nombre que el juego te pide y nunca ense&ntilde;a.',
        'ficha': ['&copy; <b>Activision 1988</b>',
                  '&copy; <b>Pony Canyon 1988</b>',
                  '<b>MSX2</b>, <b>128 KB</b>',
                  'Volcado <b>920f141d...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro. Donde hemos tocado algo para ense&ntilde;arlo, est&aacute; dicho.'},
 'en': {'titulo': 'Hacker (MSX2) - commented disassembly',
        'claim': 'You switch on and it asks for a password. <b>That is all: not what the game is, nor which keys to use.</b> '
                 'Here is everything it keeps quiet: the real tunnels, what each spy wants and <b>the only way to finish it</b>, '
                 'which takes exactly the 173 steps allowed. And its secrets: <b>a password that goes straight to the '
                 'ending</b>, and a name the game asks you for and never shows.',
        'ficha': ['&copy; <b>Activision 1988</b>',
                  '&copy; <b>Pony Canyon 1988</b>',
                  '<b>MSX2</b>, <b>128 KB</b>',
                  'Dump <b>920f141d...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the ROM's own data</b> "
                 'or from <b>running it</b> on an emulator of ours. Where we changed something to show it, it says so.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'from the password to the ending, with the keys',
   'de la clave al final, con las teclas'),
  ('THE-SPIES.html',
   'LOS-ESPIAS.html',
   'The spies',
   'Los esp&iacute;as',
   'where they are, what they want and what they sell',
   'd&oacute;nde est&aacute;n, qu&eacute; quieren y qu&eacute; venden'),
  ('THE-SOLUTION.html',
   'LA-SOLUCION.html',
   'The solution',
   'La soluci&oacute;n',
   'the only one, step by step',
   'la &uacute;nica que hay, paso a paso'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the places, the tunnels, the robot and the letters',
   'los sitios, los t&uacute;neles, el robot y las letras'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'one tune and eleven noises', 'una m&uacute;sica y once ruidos'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'all of them, in eight languages, translated',
   'todos, en ocho idiomas, traducidos')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the hidden passwords and the name that never shows',
   'las claves escondidas y el nombre que nunca sale')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the figures and the other copy',
   'las cifras y la otra copia')]]

VIEJAS = {}

LOGOTIPO = 'portada.png'
