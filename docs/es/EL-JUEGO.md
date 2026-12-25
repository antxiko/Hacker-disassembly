# El juego

![la portada](../imagenes/portada.gif)

## De qué va

Has entrado por casualidad en el ordenador de una empresa, **Magma, Ltd.** Al otro lado hay un robot metido en una red de túneles que recorre el mundo por debajo.

Magma esconde un plan peligroso. El documento que lo cuenta está roto en **diez trozos**, y cada trozo lo tiene un espía de un país. Tienes que:

1. llevar el robot por los túneles hasta cada espía,
2. cambiarle su trozo por algo que quiera,
3. y entregar los diez al agente del FBI, en Washington.

El juego no te cuenta casi nada de esto. Y solo tienes **173 pasos**.

## La clave

![la entrada](../imagenes/entrada.gif)

Lo primero que ves es «パスワード:» («Clave:»). Nada más.

- La clave buena es **AUSTRALIA**.
- Si escribes **H**, te da una pista: la clave está en la zona de pruebas.
- **Si no la sabes, da igual.** Después de la pista, fallas una vez más, el ordenador se estropea y entras. No hay forma de perder aquí.

## La prueba del robot

![el láser](../imagenes/laser.gif)

Te piden llevar la mira a cinco partes del robot y disparar. Si fallas una, repites la prueba entera.

**Apunta dos cosas que salen aquí**, porque luego te las preguntan: el modelo, **AXD-0317479**, y el motor, **HYDRAULIC**.

Si entras con la clave AUSTRALIA, te saltas la prueba. Pero tampoco ves esos dos nombres.

## La hora

![la hora](../imagenes/hora.gif)

Te pide un nombre y luego la hora, que se mueve con izquierda y derecha. No es un adorno: en gris, es de noche. **Donde es de noche no se ve nada sin la cámara infrarroja.**

## El accidente

![el accidente](../imagenes/accidente.gif)

Magma perfora la Tierra, algo sale mal y mandan evacuar. Te quedas solo, al mando del robot, en el Atlántico Sur.

## Los mandos

![el panel](../imagenes/panel.png)

![los botones](../imagenes/botones.png)

| Tecla | En el túnel | Arriba | Hablando |
|---|---|---|---|
| F1 | subir | — | cambiar de objeto |
| F2 | — | bajar | bajar |
| F3 | — | cámara infrarroja, de noche | ver el documento |
| F4 | — | llamar al espía | sí, lo compro |
| F5 | leer un aviso | — | no |
| RETURN | — | — | ofrecer el objeto |

Los cursores y el espacio valen como el mando. Pero F1 a F5 solo están en el teclado: **no se puede jugar solo con el mando**.

## Conducir

![marcar y andar](../imagenes/marcar_y_andar.gif)

1. La primera pulsación **gira** el robot.
2. Si ya mira hacia ahí, cada pulsación **marca una casilla**. La dirección contraria la borra.
3. El espacio lo pone en marcha.

Lo hace `cuenta_casilla`, 0x69B8, la que apunta cada paso.

![girar](../imagenes/girar.gif)

![hasta una esquina](../imagenes/andar_hasta_una_esquina.gif)

**El mapa engaña.** Pinta una rejilla, pero 91 de sus tramos no existen, y hay 113 que no se ven. Estos son los túneles de verdad:

[![los túneles](../imagenes/mapa_tuneles_peq.png)](../imagenes/mapa_tuneles.png)

## Subir y hablar

![subir y bajar](../imagenes/subir_y_bajar.gif)

Párate justo debajo de un sitio y pulsa F1. Arriba, mueve la cámara a los lados. F4 llama al espía.

![llega el espía](../imagenes/andar_espia.gif)

- **La primera vez** te pide algo a cambio de su trozo. Con F1 eliges y con RETURN ofreces. Si no lo quiere, no pierdes nada: prueba con otra cosa.
- **Después te vende** sus dos objetos. No regatea.
- **Lo que das, se gasta.** Un objeto sirve para un solo espía.

Qué quiere cada uno: [LOS ESPÍAS](LOS-ESPIAS.html).

## Los avisos

Cuando el botón TERM se pone rojo, tienes un aviso. Hasta que lo leas con F5, el robot no anda.

| Cuándo | Qué pasa |
|---|---|
| 10 pasos | Han robado el documento: te mandan recuperarlo |
| 28 pasos | El mapa falla: tu marca se ve a ratos |
| 55 pasos | Te han descubierto: salen dos satélites |
| con 7 trozos | **Tu marca desaparece del mapa** |
| 174 pasos | Se acaba la partida |

![el mapa falla](../imagenes/mapa_a_ratos.gif)

![el mapa se pierde](../imagenes/mapa_perdido.gif)

## Los satélites

![los satélites](../imagenes/satelites.gif)

Si uno pasa por encima del robot, te hacen una pregunta. Tienes tres intentos.

| Pregunta | Respuesta |
|---|---|
| 1. El nombre de la empresa | **MAGMA,LTD** |
| 2. El modelo del robot | **AXD-0317479** |
| 3. El tipo de motor | **HYDRAULIC** |
| 4. Dónde está la zona de pruebas | **AUSTRALIA** |

Contestadas las cuatro, **no vuelven a molestar**.

## Cómo se pierde

Hay tres maneras, y las tres te devuelven a la portada.

**Dar 174 pasos:**

![sin pasos](../imagenes/limite_de_casillas.gif)

**Fallar tres veces la misma pregunta:**

![control fallado](../imagenes/control_fallado.gif)

**Entrar en la zona prohibida**, junto a Australia. Son las cuatro aspas rojas del mapa:

![túnel prohibido](../imagenes/tunel_prohibido.gif)

También puedes quedarte sin solución sin que te avisen: si gastas de más, das algo a quien no toca o das un rodeo. **No hay margen.**

## El final

![el final](../imagenes/final.gif)

Con los diez trozos, el agente Levy te da las gracias y te enseña el periódico de mañana. Hasta te lo imprime, si tienes impresora.

[![la noticia](../imagenes/noticia_peq.png)](../imagenes/noticia.png)

«Un genio de la informática ayuda al FBI a salvar el mundo». Está traducida entera en [LOS TEXTOS](LOS-TEXTOS.html).

## La partida entera

De encender a la noticia, solo con teclas, diez veces más deprisa. De verdad dura 17 minutos y 39 segundos.

![la partida entera](../imagenes/partida_entera.gif)
