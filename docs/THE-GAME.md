# The game

![the title](imagenes/portada.gif)

## What it is about

You have got by chance into the computer of a company, **Magma, Ltd.** At the other end there is a robot, inside a web of tunnels that runs under the whole world.

Magma is hiding a dangerous plan. The document that tells it is torn into **ten pieces**, and each piece is held by a spy from one country. You have to:

1. drive the robot through the tunnels to each spy,
2. trade their piece for something they want,
3. and hand all ten to the FBI agent, in Washington.

The game tells you hardly any of this. And you only have **173 steps**.

## The password

![the way in](imagenes/entrada.gif)

The first thing you see is «パスワード:» ("Password:"). Nothing else.

- The right one is **AUSTRALIA**.
- If you type **H**, it gives you a hint: the password is in the test area.
- **If you do not know it, it does not matter.** After the hint, get it wrong once more, the computer breaks down and you are in. You cannot lose here.

## The robot test

![the laser](imagenes/laser.gif)

You have to put the sight on five parts of the robot and shoot. If you miss one, you do the whole test again.

**Write down two things you see here**, because you will be asked later: the model, **AXD-0317479**, and the motor, **HYDRAULIC**.

If you go in with the password AUSTRALIA, you skip the test. But you do not see those two names either.

## The time

![the time](imagenes/hora.gif)

It asks for a name and then for the time, which moves with left and right. It is not decoration: in grey, it is night. **Where it is night you see nothing without the infrared camera.**

## The accident

![the accident](imagenes/accidente.gif)

Magma is drilling the Earth, something goes wrong and everyone is told to leave. You are left alone in charge of the robot, in the South Atlantic.

## The controls

![the panel](imagenes/panel_en.png)

![the buttons](imagenes/botones_en.png)

| Key | In the tunnel | On the surface | Talking |
|---|---|---|---|
| F1 | go up | — | next object |
| F2 | — | go down | go down |
| F3 | — | infrared camera, at night | look at the document |
| F4 | — | call the spy | yes, I buy it |
| F5 | read a message | — | no |
| RETURN | — | — | offer the object |

The cursor keys and the space bar work like the joystick. But F1 to F5 are only on the keyboard: **you cannot play with the joystick alone**.

## Driving

![marking and moving](imagenes/marcar_y_andar.gif)

1. The first press **turns** the robot.
2. If it already faces that way, each press **marks one square**. The opposite direction rubs it out.
3. The space bar sets it going.

Each step is counted by `cuenta_casilla`, 0x69B8.

![turning](imagenes/girar.gif)

![up to a corner](imagenes/andar_hasta_una_esquina.gif)

**The map misleads you.** It draws a grid, but 91 of its stretches do not exist, and there are 113 you cannot see. These are the real tunnels:

[![the tunnels](imagenes/mapa_tuneles_en_peq.png)](imagenes/mapa_tuneles_en.png)

## Going up and talking

![going up and down](imagenes/subir_y_bajar.gif)

Stop right under a place and press F1. Up there, move the camera sideways. F4 calls the spy.

![the spy arrives](imagenes/andar_espia.gif)

- **The first time** they ask for something in exchange for their piece. F1 chooses and RETURN offers. If they do not want it, you lose nothing: try something else.
- **After that they sell you** their two objects. They do not haggle.
- **What you give is gone.** One object does for one spy only.

What each one wants: [THE SPIES](THE-SPIES.html).

## The messages

When the TERM button turns red, you have a message. Until you read it with F5, the robot will not move.

| When | What happens |
|---|---|
| 10 steps | The document has been stolen: you are ordered to get it back |
| 28 steps | The map fails: your marker comes and goes |
| 55 steps | You have been found out: two satellites appear |
| with 7 pieces | **Your marker vanishes from the map** |
| 174 steps | The game is over |

![the map fails](imagenes/mapa_a_ratos.gif)

![the map is lost](imagenes/mapa_perdido.gif)

## The satellites

![the satellites](imagenes/satelites.gif)

If one passes over the robot, they ask you a question. You get three tries.

| Question | Answer |
|---|---|
| 1. The name of the company | **MAGMA,LTD** |
| 2. The model of the robot | **AXD-0317479** |
| 3. The type of motor | **HYDRAULIC** |
| 4. Where the test area is | **AUSTRALIA** |

Once all four are answered, **they never bother you again**.

## How you lose

There are three ways, and all three send you back to the title.

**Taking 174 steps:**

![out of steps](imagenes/limite_de_casillas.gif)

**Getting the same question wrong three times:**

![check failed](imagenes/control_fallado.gif)

**Going into the forbidden zone**, next to Australia. It is the four red crosses on the map:

![forbidden tunnel](imagenes/tunel_prohibido.gif)

You can also be left with no solution and nobody tells you: if you spend too much, give something to the wrong spy or take a detour. **There is no slack.**

## The ending

![the ending](imagenes/final.gif)

With the ten pieces, agent Levy thanks you and shows you tomorrow's newspaper. It will even print it, if you have a printer.

[![the news](imagenes/noticia_peq.png)](imagenes/noticia.png)

It can be read whole in [THE TEXTS](THE-TEXTS.html).

## The whole game

From power-up to the news, with the keys alone, ten times faster. It really takes 17 minutes and 39 seconds.

![the whole game](imagenes/partida_entera.gif)
