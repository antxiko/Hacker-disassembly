# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `hacker.rom` (131.072 bytes, sha1 `920f141db0d42952130855ac1dce446c327e7d9c`):

    make comprueba    # el sha256 del volcado
    make              # el listado, el reensamblado byte a byte y las comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y la ROM de un MSX2)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes | 131.072 |
| de ellos, código | 13.550 |
| y datos, con nombre | 117.522 |
| bytes sin identificar | 0 |
| instrucciones | 7.199 |
| instrucciones comentadas | 3.777 (52,5 %) |
| rutinas y etiquetas | 852 |

Todo el programa cabe en dos de las ocho partes del cartucho. Las otras seis son dibujos.

**72 pantallas comparadas** con el cartucho en marcha, 0 puntos distintos. Todo está medido en nuestro emulador, no en un MSX de verdad.

## Quién lo hizo

El cartucho solo nombra a **Activision** y a **Pony Canyon**, 1988. Ni una persona.

Según [Wikipedia](https://en.wikipedia.org/wiki/Hacker_(video_game)), el juego original es de **1985** y lo diseñó **Steve Cartwright**.

## La otra copia

Circula una versión arreglada por un aficionado, «JAM», para el MSX turbo R. Cambia de sitio cinco rutinas pequeñas. Creemos que es porque en ese ordenador se pisan, pero no lo hemos probado en un turbo R.

**Esa versión estropea el final:** al dibujar el periódico, el ordenador se reinicia. Dos de sus saltos están mal. Lo hemos ejecutado en un MSX2.

## Lo que no hemos comprobado

- Las traducciones del árabe, el chino, el hindi y el griego.
- Tres nombres técnicos escritos en japonés, como el puerto «Seruman».
- La noche en ocho de los once sitios: dibujada con la misma regla, sin comparar con el juego.
