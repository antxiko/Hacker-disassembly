; ==========================================================================
; Hacker - Activision / Pony Canyon - MSX2 - MegaROM de 128 KB (ASCII 16 KB) - banco 01
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l9e40h:	equ 0x09e40

; ----------------------------------------------------------------------
; DATOS nada: Tres ceros antes de la entrada
;   0x8000..0x8003  (3 bytes)

; ----------------------------------------------------------------------
; ===== BANCO 1: siempre en 0x8000. Arranque, bucle principal, interrupcion, VDP, sonido, sprites, ventana, documento y noticia =====
; ----------------------------------------------------------------------
DATA_nada:
	defb 000h,000h,000h	; 8000

; ======================================================================
; CODIGO 0x8003..0x8106  (259 bytes)
; ======================================================================


arranca:		; Viene de b00:4017: prepara la maquina y entra en el bucle
	call 0003bh		;8003   ; BIOS INITIO - Initialises the device | INITIO
	call prepara		;8006   ; prepara: Escribe en la RAM las cinco rutinas de puertos, pone el modo y los reg
	ld a,002h		;8009   ; fase 2: el terminal
	ld (0c37eh),a		;800b   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	call pon_interrupcion		;800e   ; pon_interrupcion: Se cuelga de H.KEYI y pasa a interrupciones de linea
	call 06bebh		;8011   ; partida_nueva: Todo a cero y los valores de salida
	ld a,022h		;8014   ; texto 0x22: la portada
	ld (0c307h),a		;8016   ; 0xC307 texto o paso en curso
vuelve_a_empezar:		; Detras de la portada (b00:6D29): panel, botones y bucle
	ld sp,0f37fh		;8019   ; la pila, justo debajo de la RAM de la BIOS
	call 077f5h		;801c   ; calla: Todo, menos los pasos si se esta leyendo el accidente
	xor a			;801f
	ld (0c3f1h),a		;8020   ; 0xC3F1 modo de la letra
	ld (0c790h),a		;8023   ; 0xC790 hay otro dibujo encima
	ld a,00fh		;8026   ; panel del terminal
	call saca_dibujo		;8028   ; saca_dibujo: El dibujo A
	ld a,014h		;802b   ; botones apagados
	ld (0c796h),a		;802d   ; 0xC796 juego de botones cargado
	call saca_dibujo		;8030   ; saca_dibujo: El dibujo A
bucle:		; El bucle principal: no espera al cuadro, da vueltas
	ld hl,0c2ebh		;8033   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	inc (hl)			;8036   ; 0 en la primera vuelta despues de cada cuadro
	jr nz,L_8049		;8037   ; las demas vueltas no tocan sprites ni sonido
	call pinta_satelites		;8039   ; pinta_satelites: Los dos satelites, dos sprites cada uno
	ld a,(0c315h)		;803c   ; 0xC315 0x80: el robot se mueve
	or a			;803f
	call p,un_cuadro_de_sonido		;8040   ; con el motor en marcha lo lleva b00:5803
	call lee_mando		;8043   ; lee_mando: Deja en 0xC373 el mando
	call lee_teclas		;8046   ; lee_teclas: Deja en 0xC30D la tecla recien pulsada
L_8049:
	call una_vuelta		;8049   ; una_vuelta: Reparte segun la fase
	jr bucle		;804c   ; bucle: El bucle principal
una_vuelta:		; Reparte segun la fase
	ld a,(0c2e0h)		;804e   ; 0xC2E0 0xFF: noticia del final; 0xF0: la clave ONNIJ
	or a			;8051
	jp m,noticia		;8052   ; a la noticia del final
	ld a,(0c375h)		;8055   ; falta la mira del laser?
	or a			;8058
	jp p,L_8062		;8059
	ld (0c2dfh),a		;805c   ; desde aqui, los textos van deprisa
	jp pon_mira		;805f   ; pon_mira: El panel de la prueba del laser
L_8062:
	ld a,(0c37eh)		;8062   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 006h		;8065   ; el documento?
	jr nz,L_80C5		;8067   ; no es el documento
	call pinta_documento		;8069   ; pinta_documento: En SCREEN 6
	ld a,(0c30dh)		;806c   ; para dejar el documento hace falta RETURN
	cp 00dh		;806f
	ret nz			;8071
	ld hl,0ffffh		;8072   ; que se pueda volver a pintar
	ld (0c2dch),hl		;8075   ; 0xC2DC lo ultimo que se pinto: si es el documento, no se repite
	ld a,0ffh		;8078   ; con la pantalla apagada
	ld (0c37fh),a		;807a   ; 0xC37F protector de la pantalla
	di			;807d
	call apaga		;807e   ; apaga: Pantalla y sprites fuera
	ld a,(0f3dfh)		;8081   ; R#0: vuelve al SCREEN 5
	and 0f1h		;8084
	or 006h		;8086   ; SCREEN 5
	ld c,000h		;8088   ; R#0
	ld b,a			;808a
	call vdp_reg		;808b   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call paleta_juego		;808e   ; la paleta del juego
	ei			;8091
	call espera_cuadro		;8092   ; espera_cuadro: Espera a que suba el reloj
	call deja_vista		;8095   ; deja_vista: Decorado del sitio y fase del panel
	call limpia_todo		;8098   ; limpia_todo: Pantalla vacia y cursor arriba
	call apaga		;809b   ; apaga: Pantalla y sprites fuera
	call pinta_panel		;809e   ; pinta_panel: El panel entero y las cuatro flechas
	ld a,010h		;80a1   ; dibujo 0x10
	call saca_dibujo		;80a3   ; saca_dibujo: El dibujo A
	ld a,(0c2f3h)		;80a6   ; 0xC2F3 0x80: es de noche en el sitio
	ld (0c2f4h),a		;80a9   ; 0xC2F4 0x80: camara infrarroja puesta
	ld a,001h		;80ac   ; de vuelta a la charla con el espia
	ld (0c37eh),a		;80ae   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	call pinta_mandos		;80b1   ; pinta_mandos: Botones, piloto y barra PW
	call pinta_calle		;80b4   ; pinta_calle: La vista y, si se ha llamado, el espia
	call pinta_satelites		;80b7   ; pinta_satelites: Los dos satelites, dos sprites cada uno
	xor a			;80ba
	ld (0c37fh),a		;80bb   ; 0xC37F protector de la pantalla
	ld hl,05256h		;80be   ; la vuelta es el calculo de dia y noche
	push hl			;80c1
	jp 0563dh		;80c2   ; cara_a_cara: Mide la distancia
L_80C5:
	sub 002h		;80c5   ; fases 2, 3 y 4: textos del terminal
	cp 003h		;80c7   ; las demas: el panel del robot
	jp nc,050aah		;80c9   ; panel: Una vuelta del panel
	ld de,(0c309h)		;80cc   ; 0xC309 por donde va el texto
	call 0406fh		;80d0   ; b00:406F escribe una letra; DE es el desplazamiento
	ld (0c309h),de		;80d3   ; 0xC309 por donde va el texto
	ret			;80d7

; ----------------------------------------------------------------------
; --- La interrupcion: cuatro por cuadro, en las lineas 0, 50, 100 y 150 (R#19) ---
; ----------------------------------------------------------------------
cuarto_de_cuadro:		; Hace el turno que toca y prepara la linea del siguiente
	ld hl,0810eh		;80d8   ; la vuelta de los cuatro turnos
	push hl			;80db
	ld a,(0c2e0h)		;80dc   ; 0xC2E0 0xFF: noticia del final; 0xF0: la clave ONNIJ
	or a			;80df
	jp p,L_80F5		;80e0   ; con la noticia en pantalla solo cuenta el tiempo
	ld a,003h		;80e3   ; el turno del reloj
	ld (0c330h),a		;80e5   ; y se queda siempre en el turno 3
	ld a,(0c3edh)		;80e8   ; 0xC3ED cuenta de la noticia
	inc a			;80eb
	ld (0c3edh),a		;80ec   ; 0xC3ED cuenta de la noticia
	and 003h		;80ef   ; de cada cuatro interrupciones, una
	call z,golpe_de_reloj		;80f1   ; sigue contando el reloj
	ret			;80f4
L_80F5:
	ld a,(0c330h)		;80f5   ; 0xC330 turno de la interrupcion (0 a 3)
	add a,a			;80f8
	ld hl,08106h		;80f9   ; t_turnos: Los cuatro turnos
	add a,l			;80fc   ; HL + A
	ld l,a			;80fd
	jr nc,L_8101		;80fe
	inc h			;8100   ; con su acarreo
L_8101:
	ld a,(hl)			;8101   ; la direccion
	inc hl			;8102
	ld h,(hl)			;8103   ; de la tabla
	ld l,a			;8104
	jp (hl)			;8105   ; a b01:8106

; ----------------------------------------------------------------------
; DATOS t_turnos: Los cuatro turnos: cursores y flechas, satelites, robot en
;   el mapa, reloj
;   0x8106..0x810e  (8 bytes)
DATA_t_turnos:
	defb 02ch,081h,0b6h,081h,002h,082h,008h,082h	; 8106  ,.......

; ======================================================================
; CODIGO 0x810e..0x8128  (26 bytes)
; ======================================================================


siguiente_turno:		; La vuelta de los cuatro
	ld hl,0c330h		;810e   ; 0xC330 turno de la interrupcion (0 a 3)
	inc (hl)			;8111   ; 0xC330 turno de la interrupcion (0 a 3)
	ld a,(hl)			;8112   ; 0xC330 turno de la interrupcion (0 a 3)
	cp 004h		;8113   ; 0 a 3
	jr c,L_8118		;8115
	xor a			;8117
L_8118:
	ld (hl),a			;8118
	ld hl,08128h		;8119   ; t_lineas: Las lineas de los cuatro turnos
	add a,l			;811c   ; HL + A
	ld l,a			;811d
	jr nc,L_8121		;811e
	inc h			;8120   ; con su acarreo
L_8121:
	ld c,013h		;8121   ; R#19: la linea de la proxima interrupcion
	ld b,(hl)			;8123
	call vdp_reg		;8124   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ret			;8127

; ----------------------------------------------------------------------
; DATOS t_lineas: Las lineas de los cuatro turnos: 0, 50, 100 y 150
;   0x8128..0x812c  (4 bytes)
DATA_t_lineas:
	defb 000h,032h,064h,096h	; 8128

; ======================================================================
; CODIGO 0x812c..0x813d  (17 bytes)
; ======================================================================


turno_0:		; Cursor, mira o flechas, segun la fase
	ld a,(0c37eh)		;812c   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	add a,a			;812f
	ld hl,0813dh		;8130   ; t_turno_0: Que se hace en cada fase
	add a,l			;8133   ; HL + A
	ld l,a			;8134
	jr nc,L_8138		;8135
	inc h			;8137   ; con su acarreo
L_8138:
	ld a,(hl)			;8138   ; la direccion
	inc hl			;8139
	ld h,(hl)			;813a   ; de la tabla
	ld l,a			;813b
	jp (hl)			;813c   ; a b01:813D

; ----------------------------------------------------------------------
; DATOS t_turno_0: Que se hace en cada fase (0 a 6)
;   0x813d..0x814b  (14 bytes)
DATA_t_turno_0:
	defb 04eh,081h,04eh,081h,09dh,081h,05eh,081h,04bh,081h,04eh,081h,097h,081h	; 813d  N.N...^.K.N...

; ======================================================================
; CODIGO 0x814b..0x8390  (581 bytes)
; ======================================================================


L_814B:
	call pinta_cursor		;814b   ; pinta_cursor: El cursor del texto, sprite 0
L_814E:
	ld de,00000h		;814e   ; el color 0, el del fondo, negro
	xor a			;8151
	call paleta		;8152   ; paleta: El color D
	ld a,(0c37eh)		;8155   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	and 0feh		;8158   ; solo en el panel y en la charla
	ret nz			;815a
	jp pinta_flecha		;815b   ; pinta_flecha: Enciende la flecha del rumbo y apaga la de antes
L_815E:
	call pinta_cursor		;815e   ; pinta_cursor: El cursor del texto, sprite 0
	ld hl,0c2f1h		;8161   ; 0xC2F1 mira del laser, Y
	ld a,(0c373h)		;8164   ; 0xC373 mando: un 0 en cada direccion o boton
	ld b,a			;8167   ; los bits bajados son lo pulsado
	and 001h		;8168   ; arriba
	jr nz,L_8172		;816a
	ld a,(hl)			;816c   ; 0xC2F1 mira del laser, Y
	cp 040h		;816d   ; tope de arriba
	jr c,L_8172		;816f
	dec (hl)			;8171   ; 0xC2F1 mira del laser, Y
L_8172:
	ld a,b			;8172
	and 002h		;8173   ; abajo
	jr nz,L_817D		;8175   ; tope de abajo
	ld a,(hl)			;8177
	cp 095h		;8178
	jr nc,L_817D		;817a
	inc (hl)			;817c
L_817D:
	dec hl			;817d
	ld a,b			;817e
	and 004h		;817f   ; izquierda
	jr nz,L_8189		;8181
	ld a,(hl)			;8183
	cp 030h		;8184   ; tope
	jr c,L_8189		;8186
	dec (hl)			;8188
L_8189:
	ld a,b			;8189
	and 008h		;818a   ; derecha
	jr nz,L_8194		;818c
	ld a,(hl)			;818e
	cp 0a0h		;818f   ; tope
	jr nc,L_8194		;8191
	inc (hl)			;8193
L_8194:
	call pinta_mira		;8194   ; pinta_mira: La mira del laser, sprite 1
L_8197:
	ld a,002h		;8197   ; se salta el resto del cuadro: turnos 1 y 2 no hacen falta
	ld (0c330h),a		;8199   ; 0xC330 turno de la interrupcion (0 a 3)
	ret			;819c
L_819D:
	ld a,(0c307h)		;819d   ; 0xC307 texto o paso en curso
	cp 004h		;81a0   ; el cierre de sesion: cursor sin tocar la paleta
	jp z,pinta_cursor		;81a2   ; pinta_cursor: El cursor del texto, sprite 0
	cp 022h		;81a5   ; la portada
	ld a,000h		;81a7   ; en la portada, fondo negro; en los demas textos, azul
	jr z,L_81B0		;81a9
	call pinta_cursor		;81ab   ; pinta_cursor: El cursor del texto, sprite 0
	ld a,007h		;81ae
L_81B0:
	ld de,00000h		;81b0
	jp paleta		;81b3   ; paleta: El color D
turno_1:		; Mueve los dos satelites
	ld a,(0c37eh)		;81b6   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 001h		;81b9   ; en la charla no se mueven
	jr nz,L_81C3		;81bb
	ld a,002h		;81bd   ; el turno siguiente, el 1, no hace falta
	ld (0c330h),a		;81bf   ; 0xC330 turno de la interrupcion (0 a 3)
	ret			;81c2
L_81C3:
	ld a,(0c2e7h)		;81c3   ; 0xC2E7 0xFF: satelites a la vista
	or a			;81c6
	jp z,L_8201		;81c7
	ld a,(0c2eah)		;81ca   ; el primero, un punto cada 16 cuadros
	and 00fh		;81cd
	jr nz,L_81E0		;81cf
	ld hl,0c2e2h		;81d1   ; 0xC2E2 satelite 1, Y
	inc (hl)			;81d4   ; 0xC2E2 satelite 1, Y
	inc hl			;81d5
	inc hl			;81d6
	inc (hl)			;81d7   ; 0xC2E4 satelite 1, X
	ld a,(hl)			;81d8   ; 0xC2E4 satelite 1, X
	cp 0a3h		;81d9   ; el borde del mapa
	jr c,L_81DF		;81db
	ld a,013h		;81dd   ; y vuelve a entrar por la izquierda
L_81DF:
	ld (hl),a			;81df
L_81E0:
	ld a,(0c2eah)		;81e0   ; 0xC2EA reloj: sube cada 4 cuadros
	and 01fh		;81e3   ; el segundo, cada 32
	jr nz,L_81F6		;81e5
	ld hl,0c2e3h		;81e7   ; 0xC2E3 satelite 2, Y
	inc (hl)			;81ea   ; 0xC2E3 satelite 2, Y
	inc hl			;81eb
	inc hl			;81ec
	inc (hl)			;81ed   ; 0xC2E5 satelite 2, X
	ld a,(hl)			;81ee   ; 0xC2E5 satelite 2, X
	cp 0a3h		;81ef
	jr c,L_81F5		;81f1
	ld a,013h		;81f3   ; vuelve al borde izquierdo
L_81F5:
	ld (hl),a			;81f5
L_81F6:
	ld a,(0c2eah)		;81f6   ; 0xC2EA reloj: sube cada 4 cuadros
	and 007h		;81f9   ; el dibujo, cada 8
	jr nz,L_8201		;81fb
	ld hl,0c2e6h		;81fd   ; 0xC2E6 dibujo de los satelites
	inc (hl)			;8200   ; 0xC2E6 dibujo de los satelites
L_8201:
	ret			;8201
turno_2:		; Pinta el robot y su marca en el mapa
	call pinta_robot		;8202   ; pinta_robot: El robot en el mapa, sprite 19
	jp pinta_marca		;8205   ; pinta_marca: La casilla marcada, sprite 20
turno_3:		; Teclas, protector de pantalla y reloj
	ld a,(0c37fh)		;8208   ; 0xC37F protector de la pantalla
	or a			;820b
	jp p,L_822B		;820c
	cp 0feh		;820f   ; 0xFE: apagada a proposito, mientras se rehace la pantalla
	jr z,L_821A		;8211
	ld a,(0c3ebh)		;8213   ; 0xC3EB pantalla: 1 apagada, 2 encendida
	cp 001h		;8216   ; ya estaba apagada?
	jr z,L_8241		;8218
L_821A:
	ld a,001h		;821a   ; apagada
	ld (0c3ebh),a		;821c   ; 0xC3EB pantalla: 1 apagada, 2 encendida
	ld c,007h		;821f   ; R#7: el borde, gris oscuro (color 11)
	ld b,00bh		;8221   ; 0x0B
	call vdp_reg		;8223   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call apaga		;8226   ; apaga: Pantalla y sprites fuera
	jr L_8241		;8229
L_822B:
	ld a,(0c3ebh)		;822b   ; 0xC3EB pantalla: 1 apagada, 2 encendida
	cp 002h		;822e   ; ya estaba encendida?
	jr z,L_8241		;8230
	ld a,002h		;8232   ; encendida
	ld (0c3ebh),a		;8234   ; 0xC3EB pantalla: 1 apagada, 2 encendida
	ld c,007h		;8237   ; R#7: el borde, negro
	ld b,000h		;8239   ; 0x00
	call vdp_reg		;823b   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call enciende		;823e   ; enciende: Pantalla y sprites a la vista
L_8241:
	ld a,(0c373h)		;8241   ; 0xC373 mando: un 0 en cada direccion o boton
	ld c,a			;8244   ; lo que ha cambiado desde la vuelta anterior
	ld hl,0c32eh		;8245   ; 0xC32E mando de la vuelta anterior
	xor (hl)			;8248   ; y esta pulsado ahora
	and (hl)			;8249   ; solo lo que baja
	ld (hl),c			;824a   ; 0xC32E mando de la vuelta anterior
	ld c,a			;824b
	xor 01fh		;824c   ; los cinco bits al reves: un 1 es recien pulsado
	ld (0c32fh),a		;824e   ; 0xC32F lo recien pulsado
	ld hl,0c32dh		;8251   ; 0xC32D cuenta para repetir la tecla
	ld a,c			;8254
	or a			;8255
	jr z,L_825A		;8256
	ld (hl),001h		;8258   ; primera pulsacion
L_825A:
	ld a,(0c373h)		;825a   ; 0xC373 mando: un 0 en cada direccion o boton
	cp 01fh		;825d   ; no hay nada pulsado
	jr z,L_8262		;825f
	inc (hl)			;8261
L_8262:
	ld a,(hl)			;8262
	and 007h		;8263   ; una repeticion cada 8 cuadros
	jr nz,L_826C		;8265
	ld a,01fh		;8267   ; hace como que se habia soltado
	ld (0c32eh),a		;8269   ; 0xC32E mando de la vuelta anterior
L_826C:
	ld a,(0c2eah)		;826c   ; 0xC2EA reloj: sube cada 4 cuadros
	or a			;826f   ; cada 256 cuadros
	jr nz,golpe_de_reloj		;8270   ; golpe_de_reloj: Un cuadro mas
	ld hl,0c380h		;8272   ; 0xC380 cuenta del protector
	inc (hl)			;8275   ; 0xC380 cuenta del protector
	jr nz,golpe_de_reloj		;8276   ; cada 65.536 cuadros sin tocar nada
	dec hl			;8278
	inc (hl)			;8279   ; 0xC37F protector de la pantalla
	ld a,(hl)			;827a   ; 0xC37F protector de la pantalla
	cp 004h		;827b   ; a los 262.144 (73 minutos a 60 Hz)
	jr c,golpe_de_reloj		;827d   ; golpe_de_reloj: Un cuadro mas
	ld a,080h		;827f   ; apaga la pantalla
	ld (0c37fh),a		;8281   ; 0xC37F protector de la pantalla
golpe_de_reloj:		; Un cuadro mas: el bucle da su vuelta larga
	ld a,0ffh		;8284   ; la proxima vuelta del bucle la dejara en 0
	ld (0c2ebh),a		;8286   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	ld hl,0c2eah		;8289   ; 0xC2EA reloj: sube cada 4 cuadros
	inc (hl)			;828c   ; 0xC2EA reloj: sube cada 4 cuadros
	ret			;828d
pon_interrupcion:		; Se cuelga de H.KEYI y pasa a interrupciones de linea
	di			;828e
	ld hl,0fd9ah		;828f   ; 0xFD9A H.KEYI
	ld de,0c3e6h		;8292   ; guarda el gancho; no lo devuelve nunca
	ld bc,00005h		;8295   ; cinco bytes
	ldir		;8298
	ld a,0c3h		;829a   ; un `jp`
	ld hl,interrupcion		;829c
	ld (0fd9ah),a		;829f   ; 0xFD9A H.KEYI
	ld (0fd9bh),hl		;82a2   ; 0xFD9B la direccion del gancho
	ld a,(0f3dfh)		;82a5   ; 0xF3DF RG0SAV
	set 4,a		;82a8   ; IE1: interrupcion de linea
	ld c,000h		;82aa   ; R#0
	ld b,a			;82ac
	call vdp_reg		;82ad   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld a,(0f3e0h)		;82b0   ; 0xF3E0 RG1SAV
	res 5,a		;82b3   ; IE0 fuera: sin la del final del cuadro
	ld c,001h		;82b5   ; R#1
	ld b,a			;82b7
	call vdp_reg		;82b8   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld c,00fh		;82bb   ; R#15 = 0
	ld b,000h		;82bd   ; 0x00
	call vdp_reg		;82bf   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call 0f30ch		;82c2   ; lee S#0 y borra el aviso pendiente
	ld c,00fh		;82c5   ; R#15 = 1
	ld b,001h		;82c7   ; 0x01
	call vdp_reg		;82c9   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call 0f30ch		;82cc   ; y S#1, el de linea
	ei			;82cf
	ret			;82d0
espera_cuadro:		; Espera a que suba el reloj
	ld a,(0c2eah)		;82d1   ; 0xC2EA reloj: sube cada 4 cuadros
	inc a			;82d4
	ld c,a			;82d5
L_82D6:
	ld a,(0c2eah)		;82d6   ; 0xC2EA reloj: sube cada 4 cuadros
	cp c			;82d9   ; todavia no?
	jr nz,L_82D6		;82da
	ret			;82dc
interrupcion:		; La que se cuelga de H.KEYI
	call cuarto_de_cuadro		;82dd   ; cuarto_de_cuadro: Hace el turno que toca y prepara la linea del siguiente
	ld c,00fh		;82e0   ; R#15 = 1
	ld b,001h		;82e2   ; 0x01
	call vdp_reg		;82e4   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call 0f30ch		;82e7   ; leer S#1 borra el aviso de linea
	pop af			;82ea   ; tira la vuelta al gancho
	jp 00d02h		;82eb   ; y sale por el final de la interrupcion de la BIOS, sin que lea teclas ni S#0
azar:		; Un numero al azar en L (y en A, su byte alto a medias)
	push bc			;82ee
	push de			;82ef
	push hl			;82f0
	ld hl,(0c3eeh)		;82f1   ; 0xC3EE semilla del azar
	ld a,r		;82f4   ; el registro R: azar
	ld e,a			;82f6
	ld d,03dh		;82f7   ; semilla x (0x3D00 + R)
	call multiplica		;82f9   ; multiplica: HL = HL x DE, 16 bits
	dec hl			;82fc   ; menos 1
	ld (0c3eeh),hl		;82fd   ; 0xC3EE semilla del azar
	pop hl			;8300
	pop de			;8301
	pop bc			;8302
	ret			;8303
multiplica:		; HL = HL x DE, 16 bits
	ld b,h			;8304
	ld c,l			;8305
	ld hl,00000h		;8306
	ld a,d			;8309
	or a			;830a
	call nz,ocho_bits		;830b   ; el byte alto, si no es 0
	ld a,e			;830e
ocho_bits:		; Ocho pasos de la multiplicacion
	add hl,hl			;830f   ; desplaza y mira el bit que sale
	rla			;8310
	jr nc,L_8314		;8311
	add hl,bc			;8313   ; suma el multiplicando
L_8314:
	add hl,hl			;8314   ; los otros siete, desenrollados
	rla			;8315
	jr nc,L_8319		;8316
	add hl,bc			;8318
L_8319:
	add hl,hl			;8319
	rla			;831a
	jr nc,L_831E		;831b
	add hl,bc			;831d
L_831E:
	add hl,hl			;831e
	rla			;831f
	jr nc,L_8323		;8320
	add hl,bc			;8322
L_8323:
	add hl,hl			;8323
	rla			;8324
	jr nc,L_8328		;8325
	add hl,bc			;8327
L_8328:
	add hl,hl			;8328
	rla			;8329
	jr nc,L_832D		;832a
	add hl,bc			;832c
L_832D:
	add hl,hl			;832d
	rla			;832e
	jr nc,L_8332		;832f
	add hl,bc			;8331
L_8332:
	add hl,hl			;8332
	rla			;8333
	jr nc,L_8337		;8334
	add hl,bc			;8336
L_8337:
	ret			;8337

; ----------------------------------------------------------------------
; --- El VDP ---
; ----------------------------------------------------------------------
enciende:		; Pantalla y sprites a la vista
	push af			;8338
	push bc			;8339
	ld a,(0f3e0h)		;833a   ; 0xF3E0 RG1SAV
	set 6,a		;833d   ; R#1, bit 6
	ld c,001h		;833f   ; R#1
	ld b,a			;8341
	call vdp_reg		;8342   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld a,(0ffe7h)		;8345   ; 0xFFE7 RG8SAV
	res 1,a		;8348   ; R#8, bit 1: con sprites
	ld c,008h		;834a   ; R#8
	ld b,a			;834c
	call vdp_reg		;834d   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	pop bc			;8350
	pop af			;8351
	ret			;8352
apaga:		; Pantalla y sprites fuera
	push af			;8353
	push bc			;8354
	ld a,(0ffe7h)		;8355   ; 0xFFE7 RG8SAV
	set 1,a		;8358   ; R#8, bit 1: sin sprites
	ld c,008h		;835a   ; R#8
	ld b,a			;835c
	call vdp_reg		;835d   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld a,(0f3e0h)		;8360   ; 0xF3E0 RG1SAV
	res 6,a		;8363   ; R#1, bit 6 a cero
	ld c,001h		;8365   ; R#1
	ld b,a			;8367
	call vdp_reg		;8368   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	pop bc			;836b
	pop af			;836c
	ret			;836d
borra_pantalla:		; Apaga, borra la pagina y los sprites
	call apaga		;836e   ; apaga: Pantalla y sprites fuera
	ld hl,00000h		;8371   ; VRAM 0x0000
	ld bc,06a00h		;8374   ; 212 lineas de 128 bytes
	xor a			;8377
	call vram_rellena		;8378   ; vram_rellena: BC bytes de A desde la direccion HL de la VRAM
	jp quita_sprites		;837b   ; quita_sprites: Los 32, fuera de la pantalla
vram_rellena:		; BC bytes de A desde la direccion HL de la VRAM
	ld (0c3f0h),a		;837e   ; 0xC3F0 byte con que se rellena
	call vram_escribe		;8381   ; vram_escribe: Prepara la VRAM para escribir en HL
L_8384:
	ld a,(0c3f0h)		;8384   ; 0xC3F0 byte con que se rellena
	call 0f300h		;8387   ; OUT (datos del VDP), A
	dec bc			;838a   ; uno menos
	ld a,b			;838b
	or c			;838c   ; quedan?
	jr nz,L_8384		;838d
	ret			;838f

; ----------------------------------------------------------------------
; DATOS vram_lee: Codigo que no llama nadie: BC bytes de la VRAM (HL) a la RAM
;   (DE)
;   0x8390..0x839e  (14 bytes)
DATA_vram_lee:
	defb 0cdh,0e5h,083h,0cdh,003h,0f3h,012h,013h,00bh,078h,0b1h,020h,0f6h,0c9h	; 8390  .........x. ..

; ======================================================================
; CODIGO 0x839e..0x84ca  (300 bytes)
; ======================================================================


vram_copia:		; BC bytes de HL a la direccion DE de la VRAM
	ex de,hl			;839e   ; DE queda de origen
	call vram_escribe		;839f   ; vram_escribe: Prepara la VRAM para escribir en HL
L_83A2:
	ld a,(de)			;83a2
	inc de			;83a3
	call 0f300h		;83a4   ; OUT (datos del VDP), A
	dec bc			;83a7   ; uno menos
	ld a,b			;83a8
	or c			;83a9   ; quedan?
	jr nz,L_83A2		;83aa
	ret			;83ac
paleta:		; El color D: rojo y azul en A, verde en E
	push bc			;83ad
	push af			;83ae
	ld c,010h		;83af   ; R#16: el color
	ld b,d			;83b1
	call vdp_reg		;83b2   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	pop af			;83b5
	call 0f309h		;83b6   ; OUT (paleta), A
	ld a,e			;83b9   ; el verde
	call 0f309h		;83ba   ; OUT (paleta), A
	pop bc			;83bd
	ret			;83be
vdp_reg:		; Escribe B en el registro C del VDP y guarda copia
	ld a,b			;83bf
	call 0f306h		;83c0   ; OUT (control del VDP), A
	ld a,c			;83c3
	or 080h		;83c4   ; bit 7: es un registro
	call 0f306h		;83c6   ; OUT (control del VDP), A
	push hl			;83c9
	ld hl,0f3dfh		;83ca   ; la copia de la BIOS: R#0 a R#7
	ld a,c			;83cd
	cp 008h		;83ce   ; los registros 0 a 7 estan aparte
	jr c,L_83D5		;83d0   ; desde el 8, en 0xFFE7
	ld hl,0ffe7h		;83d2   ; 0xFFE7 RG8SAV
L_83D5:
	add a,l			;83d5   ; HL + A
	ld l,a			;83d6
	jr nc,L_83DA		;83d7
	inc h			;83d9   ; con su acarreo
L_83DA:
	ld (hl),b			;83da
	pop hl			;83db
	ret			;83dc
vram_escribe:		; Prepara la VRAM para escribir en HL
	call vram_direccion		;83dd   ; vram_direccion: R#14 y el byte bajo
	or 040h		;83e0   ; bit 6: escribir
	jp 0f306h		;83e2   ; OUT (control del VDP), A
vram_leer:		; Prepara la VRAM para leer de HL
	call vram_direccion		;83e5   ; vram_direccion: R#14 y el byte bajo
	jp 0f306h		;83e8   ; OUT (control del VDP), A
vram_direccion:		; R#14 y el byte bajo; en A queda el alto
	push bc			;83eb
	ld a,h			;83ec   ; los dos bits altos
	rlca			;83ed
	rlca			;83ee
	and 003h		;83ef   ; 16 KB por bloque
	ld c,00eh		;83f1   ; R#14
	ld b,a			;83f3
	call vdp_reg		;83f4   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld a,l			;83f7
	call 0f306h		;83f8   ; OUT (control del VDP), A
	ld a,h			;83fb
	and 03fh		;83fc   ; los seis bajos del byte alto
	pop bc			;83fe
	ret			;83ff
prepara:		; Escribe en la RAM las cinco rutinas de puertos, pone el modo y los registros
	ld a,0c9h		;8400   ; 0xC9, un `ret`
	ld de,(00006h)		;8402   ; los puertos del VDP que da la BIOS en 0x0006 y 0x0007
	ld l,0d3h		;8406   ; 0xD3: `out (n),a`
	ld h,d			;8408
	ld (0f300h),hl		;8409   ; 0xF300: out (datos),a / ret
	ld (0f302h),a		;840c
	inc d			;840f   ; el puerto siguiente
	ld h,d			;8410
	ld (0f306h),hl		;8411   ; 0xF306: out (control),a / ret
	ld (0f308h),a		;8414
	inc d			;8417
	ld h,d			;8418
	ld (0f309h),hl		;8419   ; 0xF309: out (paleta),a / ret
	ld (0f30bh),a		;841c
	ld l,0dbh		;841f   ; 0xDB: `in a,(n)`
	ld h,e			;8421
	ld (0f303h),hl		;8422   ; 0xF303: in a,(datos) / ret
	ld (0f305h),a		;8425
	inc e			;8428
	ld h,e			;8429
	ld (0f30ch),hl		;842a   ; 0xF30C: in a,(estado) / ret
	ld (0f30eh),a		;842d
	ld hl,0c476h		;8430   ; borra las 30 fichas de los efectos
	ld bc,00135h		;8433
L_8436:
	ld (hl),000h		;8436   ; a cero
	inc hl			;8438
	dec bc			;8439
	ld a,b			;843a
	or c			;843b   ; quedan?
	jr nz,L_8436		;843c
	ld a,005h		;843e   ; SCREEN 5
	call 0005fh		;8440   ; BIOS CHGMOD - Switches to given screen mode | CHGMOD
	xor a			;8443   ; paginas 0
	ld (0faf5h),a		;8444   ; 0xFAF5 DPPAGE
	ld (0faf6h),a		;8447   ; 0xFAF6 ACPAGE
	ld ix,0013dh		;844a   ; de la SUB-ROM: 0x013D, BIGFIL
	call 0015fh		;844e   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | con lo que haya en los registros
	di			;8451
	ld de,00000h		;8452   ; color 0, verde 0
	xor a			;8455
	call paleta		;8456   ; paleta: El color D
	ld c,007h		;8459   ; borde negro
	ld b,000h		;845b   ; 0x00
	call vdp_reg		;845d   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld a,(0ffe7h)		;8460   ; 0xFFE7 RG8SAV
	set 5,a		;8463   ; R#8, bit 5: el color 0 es un color
	ld c,008h		;8465   ; R#8
	ld b,a			;8467
	call vdp_reg		;8468   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call apaga		;846b   ; apaga: Pantalla y sprites fuera
	ld a,(0ffe8h)		;846e   ; 0xFFE8 RG9SAV
	set 7,a		;8471   ; R#9, bit 7: 212 lineas
	ld c,009h		;8473   ; R#9
	ld b,a			;8475
	call vdp_reg		;8476   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld c,012h		;8479   ; R#18: ajuste de la imagen, 0x1D
	ld b,01dh		;847b   ; 0x1D
	call vdp_reg		;847d   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld a,(0f3e0h)		;8480   ; 0xF3E0 RG1SAV
	res 0,a		;8483   ; R#1, bit 0: sin ampliar
	ld c,001h		;8485   ; R#1
	ld b,a			;8487
	call vdp_reg		;8488   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld a,(0f3e0h)		;848b   ; 0xF3E0 RG1SAV
	set 1,a		;848e   ; R#1, bit 1: sprites de 16 x 16
	ld c,001h		;8490   ; R#1
	ld b,a			;8492
	call vdp_reg		;8493   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld c,005h		;8496   ; R#5: atributos en 0x7600 y colores en 0x7400
	ld b,0efh		;8498   ; 0xEF
	call vdp_reg		;849a   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld c,00bh		;849d   ; R#11
	ld b,000h		;849f   ; 0x00
	call vdp_reg		;84a1   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld c,006h		;84a4   ; R#6: patrones en 0x7800
	ld b,00fh		;84a6   ; 0x0F
	call vdp_reg		;84a8   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call carga_sprites		;84ab   ; los dibujos fijos de los sprites
paleta_juego:		; La paleta de siempre
	ld hl,084cch		;84ae
pon_15_colores:		; Los colores 1 a 15 desde HL; el 0, negro
	ld d,000h		;84b1
	ld a,d			;84b3
	ld e,d			;84b4
	call paleta		;84b5   ; paleta: El color D
	inc d			;84b8   ; el VDP pasa solo al siguiente
L_84B9:
	ld a,(hl)			;84b9
	inc hl			;84ba
	call 0f309h		;84bb   ; OUT (paleta), A
	ld a,(hl)			;84be
	inc hl			;84bf
	call 0f309h		;84c0   ; OUT (paleta), A
	inc d			;84c3
	ld a,d			;84c4   ; hasta el 15
	cp 010h		;84c5
	jr nz,L_84B9		;84c7
	ret			;84c9

; ----------------------------------------------------------------------
; DATOS t_paleta: Un 0 de sobra y los 15 colores del juego (rojo y azul,
;   verde)
;   0x84ca..0x84ea  (32 bytes)
DATA_t_paleta:
	defb 000h,000h,077h,007h,070h,000h,007h,007h,077h,000h,000h,007h,007h,001h,070h,007h	; 84ca  ..w.p...w.....p.
	defb 060h,003h,040h,002h,073h,003h,022h,002h,044h,004h,055h,007h,037h,003h,066h,006h	; 84da  `.@.s.".D.U.7.f.

; ======================================================================
; CODIGO 0x84ea..0x8680  (406 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- Las letras ---
; ----------------------------------------------------------------------
texto_mudo:		; Rotulo: direccion de la VRAM, modo y cadena acabada en 0
	ld e,(hl)			;84ea   ; DE = la palabra
	inc hl			;84eb
	ld d,(hl)			;84ec
	inc hl			;84ed
	ld a,(hl)			;84ee
	inc hl			;84ef   ; modo: bit 7 letra sobre fondo, bit 0 doble de alta
	ld (0c3f1h),a		;84f0   ; 0xC3F1 modo de la letra
	ex de,hl			;84f3   ; DE = la VRAM
L_84F4:
	ld a,(de)			;84f4
	or a			;84f5   ; 0: fin
	ret z			;84f6   ; 0: nada que hacer
	call letra		;84f7   ; letra: Pinta la letra A en HL y deja HL en la siguiente
	inc de			;84fa
	jr L_84F4		;84fb
letra:		; Pinta la letra A en HL y deja HL en la siguiente
	push de			;84fd
	or a			;84fe   ; el 0 es el espacio
	jr z,L_8503		;84ff
	sub 020h		;8501   ; el juego empieza en el 0x20
L_8503:
	cp 080h		;8503   ; de 0xA0 en adelante
	jr c,L_8509		;8505   ; y no tiene 0x80 a 0x9F
	sub 020h		;8507
L_8509:
	ex de,hl			;8509
	ld l,a			;850a
	ld h,000h		;850b   ; a 16 bits
	add hl,hl			;850d   ; x 2
	add hl,hl			;850e   ; x 4
	add hl,hl			;850f   ; x 8: bytes por letra
	ld bc,08774h		;8510   ; las letras
	add hl,bc			;8513
	ex de,hl			;8514
	ld a,(0c3f1h)		;8515   ; 0xC3F1 modo de la letra
	and 080h		;8518
	ld a,011h		;851a   ; letra en color 0 sobre 1, o al reves
	jr z,L_851F		;851c
	xor a			;851e
L_851F:
	ld (0c3f2h),a		;851f   ; 0xC3F2 color de la letra
	ld a,(0c3f1h)		;8522   ; 0xC3F1 modo de la letra
	and 001h		;8525
	jr z,L_852B		;8527
	ld a,0ffh		;8529   ; doble de alta
L_852B:
	ld (0c3f3h),a		;852b   ; 0xC3F3 letra doble de alta
	push hl			;852e
	ld b,008h		;852f   ; ocho lineas
L_8531:
	di			;8531
	call vram_escribe		;8532   ; vram_escribe: Prepara la VRAM para escribir en HL
	ex de,hl			;8535
	ld c,(hl)			;8536   ; la linea de la letra
	call dos_puntos		;8537   ; dos puntos cada vez
	call 0f300h		;853a   ; OUT (datos del VDP), A
	call dos_puntos		;853d   ; dos_puntos: Los dos bits altos de C, en dos puntos de color
	call 0f300h		;8540   ; OUT (datos del VDP), A
	call dos_puntos		;8543   ; dos_puntos: Los dos bits altos de C, en dos puntos de color
	call 0f300h		;8546   ; OUT (datos del VDP), A
	call dos_puntos		;8549   ; dos_puntos: Los dos bits altos de C, en dos puntos de color
	call 0f300h		;854c   ; OUT (datos del VDP), A
	ei			;854f
	ex de,hl			;8550
	ld a,(0c3f3h)		;8551   ; 0xC3F3 letra doble de alta
	or a			;8554
	jr z,L_857E		;8555
	ld a,080h		;8557   ; la linea de abajo
	add a,l			;8559
	ld l,a			;855a
	jr nc,L_855E		;855b
	inc h			;855d   ; con su acarreo
L_855E:
	di			;855e   ; otra vez la misma linea: doble de alta
	call vram_escribe		;855f   ; vram_escribe: Prepara la VRAM para escribir en HL
	ex de,hl			;8562
	ld c,(hl)			;8563
	call dos_puntos		;8564   ; dos_puntos: Los dos bits altos de C, en dos puntos de color
	call 0f300h		;8567   ; OUT (datos del VDP), A
	call dos_puntos		;856a   ; dos_puntos: Los dos bits altos de C, en dos puntos de color
	call 0f300h		;856d   ; OUT (datos del VDP), A
	call dos_puntos		;8570   ; dos_puntos: Los dos bits altos de C, en dos puntos de color
	call 0f300h		;8573   ; OUT (datos del VDP), A
	call dos_puntos		;8576   ; dos_puntos: Los dos bits altos de C, en dos puntos de color
	call 0f300h		;8579   ; OUT (datos del VDP), A
	ei			;857c
	ex de,hl			;857d
L_857E:
	inc de			;857e   ; la linea siguiente de la letra
	ld a,080h		;857f   ; 128 bytes: la linea de abajo
	add a,l			;8581
	ld l,a			;8582
	jr nc,L_8586		;8583
	inc h			;8585   ; con su acarreo
L_8586:
	djnz L_8531		;8586
	pop hl			;8588
	ld a,004h		;8589   ; 4 bytes: 8 puntos a la derecha
	add a,l			;858b   ; HL + A
	ld l,a			;858c
	jr nc,L_8590		;858d
	inc h			;858f   ; con su acarreo
L_8590:
	pop de			;8590
	ret			;8591
dos_puntos:		; Los dos bits altos de C, en dos puntos de color
	ld a,c			;8592
	rrc c		;8593   ; gasta dos
	rrc c		;8595
	and 003h		;8597   ; los dos puntos
	jr nz,L_85A1		;8599
	ld a,(0c3f2h)		;859b   ; 0xC3F2 color de la letra
	xor 011h		;859e   ; 00: fondo y fondo
	ret			;85a0
L_85A1:
	dec a			;85a1
	jr nz,L_85AA		;85a2
	ld a,(0c3f2h)		;85a4   ; 0xC3F2 color de la letra
	xor 001h		;85a7   ; 01
	ret			;85a9
L_85AA:
	dec a			;85aa
	ld a,(0c3f2h)		;85ab   ; 0xC3F2 color de la letra
	ret nz			;85ae
	xor 010h		;85af   ; 10; el 11 sale tal cual
	ret			;85b1

; ----------------------------------------------------------------------
; --- Teclado y mandos ---
; ----------------------------------------------------------------------
lee_teclas:		; Deja en 0xC30D la tecla recien pulsada: 1 a 5 = F1 a F5, 0x0D, 0x7F, o su letra
	push af			;85b2
	push bc			;85b3
	push de			;85b4
	xor a			;85b5
	ld (0c30dh),a		;85b6   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld e,083h		;85b9   ; R#15 del PSG: el puerto 1
	call lee_puerto		;85bb   ; lee_puerto: El mando del puerto que dice E
	bit 4,a		;85be
	ld d,00dh		;85c0   ; los botones valen por RETURN
	jp nz,tecla_en_d		;85c2   ; tecla_en_d: Solo avisa si no es la de antes
	ld e,0cch		;85c5   ; y el puerto 2
	call lee_puerto		;85c7   ; lee_puerto: El mando del puerto que dice E
	bit 4,a		;85ca
	ld d,00dh		;85cc
	jp nz,tecla_en_d		;85ce   ; tecla_en_d: Solo avisa si no es la de antes
	ld a,006h		;85d1   ; fila 6: SHIFT, CTRL, GRAPH, CAPS, CODE, F1, F2, F3
	call 00141h		;85d3   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	ld e,a			;85d6
	bit 5,a		;85d7   ; F1
	ld d,001h		;85d9
	jp z,tecla_en_d		;85db   ; tecla_en_d: Solo avisa si no es la de antes
	bit 6,a		;85de   ; F2
	ld d,002h		;85e0
	jp z,tecla_en_d		;85e2   ; tecla_en_d: Solo avisa si no es la de antes
	bit 7,a		;85e5   ; F3
	ld d,003h		;85e7
	jp z,tecla_en_d		;85e9   ; tecla_en_d: Solo avisa si no es la de antes
	ld a,007h		;85ec   ; fila 7: F4, F5, ESC, TAB, STOP, BS, SELECT, RETURN
	call 00141h		;85ee   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	bit 0,a		;85f1   ; F4
	ld d,004h		;85f3
	jp z,tecla_en_d		;85f5   ; tecla_en_d: Solo avisa si no es la de antes
	bit 1,a		;85f8   ; F5
	ld d,005h		;85fa
	jp z,tecla_en_d		;85fc   ; tecla_en_d: Solo avisa si no es la de antes
	bit 7,a		;85ff   ; RETURN
	ld d,00dh		;8601
	jr z,tecla_en_d		;8603   ; tecla_en_d: Solo avisa si no es la de antes
	bit 5,a		;8605   ; BS: borrar
	ld d,07fh		;8607
	jr z,tecla_en_d		;8609   ; tecla_en_d: Solo avisa si no es la de antes
	ld a,008h		;860b   ; fila 8: el espacio
	call 00141h		;860d   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	bit 0,a		;8610
	ld d,020h		;8612   ; espacio
	jr z,tecla_en_d		;8614   ; tecla_en_d: Solo avisa si no es la de antes
	xor a			;8616
busca_letra:		; Las filas 0 a 5, por orden
	ld (0c3f5h),a		;8617   ; 0xC3F5 fila y tecla del teclado
	call 00141h		;861a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	cp 0ffh		;861d   ; nada en esta fila
	jr nz,L_862B		;861f
	ld a,(0c3f5h)		;8621   ; 0xC3F5 fila y tecla del teclado
	inc a			;8624
	cp 006h		;8625   ; seis filas
	jr nz,busca_letra		;8627   ; busca_letra: Las filas 0 a 5, por orden
	jr sin_tecla		;8629   ; sin_tecla: No vale
L_862B:
	ld c,000h		;862b
L_862D:
	rrc a		;862d   ; cual de las ocho
	jr nc,L_8634		;862f
	inc c			;8631
	jr L_862D		;8632
L_8634:
	ld a,(0c3f5h)		;8634   ; fila x 8 + tecla
	add a,a			;8637   ; x 2
	add a,a			;8638   ; x 4
	add a,a			;8639   ; x 8
	add a,c			;863a
	ld (0c3f5h),a		;863b   ; 0xC3F5 fila y tecla del teclado
	ld a,e			;863e
	bit 0,a		;863f   ; SHIFT
	ld de,086b0h		;8641   ; t_teclas_shift: Con SHIFT
	jr z,L_8650		;8644
	bit 4,a		;8646   ; la fila 6, bit 4: CODE
	ld de,086e0h		;8648   ; t_teclas_code: Con CODE
	jr z,L_8650		;864b
	ld de,08680h		;864d   ; sin nada
L_8650:
	ld a,(0c3f5h)		;8650   ; 0xC3F5 fila y tecla del teclado
	add a,e			;8653   ; DE + A
	ld e,a			;8654
	jr nc,L_8658		;8655
	inc d			;8657   ; con su acarreo
L_8658:
	ld a,(de)			;8658
	ld d,a			;8659
	cp 03ah		;865a   ; solo pasan las cifras y las letras
	jr c,tecla_en_d		;865c   ; tecla_en_d: Solo avisa si no es la de antes
	cp 040h		;865e   ; ni ':' a '?'
	jr c,sin_tecla		;8660   ; sin_tecla: No vale
	cp 05bh		;8662   ; ni minusculas ni katakana: la tabla los tiene, pero no llegan
	jr c,tecla_en_d		;8664   ; tecla_en_d: Solo avisa si no es la de antes
sin_tecla:		; No vale
	ld d,000h		;8666   ; ninguna
tecla_en_d:		; Solo avisa si no es la de antes
	ld a,(0c3f4h)		;8668   ; 0xC3F4 tecla de antes
	cp d			;866b
	jr z,L_867C		;866c   ; no se repite
	ld a,d			;866e
	ld (0c3f4h),a		;866f   ; 0xC3F4 tecla de antes
	ld (0c30dh),a		;8672   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	xor a			;8675   ; y el protector vuelve a empezar
	ld (0c37fh),a		;8676   ; 0xC37F protector de la pantalla
	ld (0c380h),a		;8679   ; 0xC380 cuenta del protector
L_867C:
	pop de			;867c
	pop bc			;867d
	pop af			;867e
	ret			;867f

; ----------------------------------------------------------------------
; DATOS t_teclas: Filas 0 a 5 del teclado, sin nada
;   0x8680..0x86b0  (48 bytes)
DATA_t_teclas:
	defb 030h,031h,032h,033h,034h,035h,036h,037h	; 8680  01234567
	defb 038h,039h,02dh,05eh,05ch,040h,05bh,03bh	; 8688  89-^\@[.
	defb 03ah,05dh,02ch,02eh,02fh,05fh,041h,042h	; 8690  :],./_AB
	defb 043h,044h,045h,046h,047h,048h,049h,04ah	; 8698  CDEFGHIJ
	defb 04bh,04ch,04dh,04eh,04fh,050h,051h,052h	; 86a0  KLMNOPQR
	defb 053h,054h,055h,056h,057h,058h,059h,05ah	; 86a8  STUVWXYZ

; ----------------------------------------------------------------------
; DATOS t_teclas_shift: Con SHIFT
;   0x86b0..0x86e0  (48 bytes)
DATA_t_teclas_shift:
	defb 020h,021h,022h,023h,024h,025h,026h,027h	; 86b0   !"#$%&'
	defb 028h,029h,03dh,07eh,07ch,020h,07bh,02bh	; 86b8  ()=~| {+
	defb 02ah,07dh,03ch,03eh,03fh,020h,061h,062h	; 86c0  *}<>? ab
	defb 063h,064h,065h,066h,067h,068h,069h,06ah	; 86c8  cdefghij
	defb 06bh,06ch,06dh,06eh,06fh,070h,071h,072h	; 86d0  klmnopqr
	defb 073h,074h,075h,076h,077h,078h,079h,07ah	; 86d8  stuvwxyz

; ----------------------------------------------------------------------
; DATOS t_teclas_code: Con CODE: katakana
;   0x86e0..0x8710  (48 bytes)
DATA_t_teclas_code:
	defb 0c9h,0b1h,0b2h,0b3h,0b4h,0b5h,0c5h,0c6h	; 86e0  ........
	defb 0c7h,0c8h,0d7h,0d8h,0d9h,0dah,0dbh,0d3h	; 86e8  ........
	defb 0deh,0dfh,0d6h,0dch,0a6h,0ddh,0bbh,0c4h	; 86f0  ........
	defb 0c2h,0bdh,0b8h,0beh,0bfh,0cfh,0cch,0d0h	; 86f8  ........
	defb 0d1h,0d2h,0d5h,0d4h,0cdh,0ceh,0b6h,0b9h	; 8700  ........
	defb 0bch,0bah,0cbh,0c3h,0b7h,0c1h,0cah,0c0h	; 8708  ........

; ======================================================================
; CODIGO 0x8710..0x8774  (100 bytes)
; ======================================================================


lee_mando:		; Deja en 0xC373 el mando: bits 0 a 4 a cero = arriba, abajo, izquierda, derecha, boton
	push af			;8710
	push bc			;8711
	push de			;8712
	ld e,083h		;8713   ; puerto 1
	call lee_puerto		;8715   ; lee_puerto: El mando del puerto que dice E
	jr c,L_8724		;8718
	ld e,0cch		;871a   ; puerto 2
	call lee_puerto		;871c   ; lee_puerto: El mando del puerto que dice E
	jr c,L_8724		;871f
	call lee_cursores		;8721   ; y si no, los cursores y el espacio
L_8724:
	cpl			;8724   ; al reves: 0 es pulsado
	and 01fh		;8725   ; cinco bits
	ld (0c373h),a		;8727   ; 0xC373 mando: un 0 en cada direccion o boton
	cp 01fh		;872a   ; nada pulsado
	jr z,L_8735		;872c
	xor a			;872e
	ld (0c37fh),a		;872f   ; 0xC37F protector de la pantalla
	ld (0c380h),a		;8732   ; 0xC380 cuenta del protector
L_8735:
	pop de			;8735
	pop bc			;8736
	pop af			;8737
	ret			;8738
lee_cursores:		; La fila 8, con los bits como los del mando
	ld a,008h		;8739   ; la fila 8
	call 00141h		;873b   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	ld b,000h		;873e
	bit 5,a		;8740   ; arriba
	jr nz,L_8746		;8742
	set 0,b		;8744
L_8746:
	bit 6,a		;8746   ; abajo
	jr nz,L_874C		;8748
	set 1,b		;874a
L_874C:
	bit 4,a		;874c   ; izquierda
	jr nz,L_8752		;874e
	set 2,b		;8750
L_8752:
	bit 7,a		;8752   ; derecha
	jr nz,L_8758		;8754
	set 3,b		;8756
L_8758:
	bit 0,a		;8758   ; espacio
	jr nz,L_875E		;875a
	set 4,b		;875c
L_875E:
	ld a,b			;875e
	ret			;875f
lee_puerto:		; El mando del puerto que dice E: acarreo si hay algo pulsado
	ld a,00fh		;8760   ; R#15: elige el puerto
	call 00093h		;8762   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,00eh		;8765   ; R#14 del PSG
	call 00096h		;8767   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	cpl			;876a   ; 1 es pulsado
	and 01fh		;876b   ; cinco bits
	ld b,a			;876d
	ld a,000h		;876e
	ret z			;8770
	ld a,b			;8771
	scf			;8772
	ret			;8773

; ----------------------------------------------------------------------
; DATOS t_letras: 185 letras de 8 x 8: ASCII desde el 0x20 y katakana desde el
;   0xA0, mas las sonoras
;   0x8774..0x8d3c  (1480 bytes)
DATA_t_letras:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8774  ........
	defb 00ch,00ch,00ch,00ch,000h,00ch,00ch,000h	; 877c  ........
	defb 036h,024h,012h,000h,000h,000h,000h,000h	; 8784  6$......
	defb 016h,03fh,03fh,016h,016h,03fh,016h,000h	; 878c  .??..?..
	defb 008h,03ch,00ah,01ch,028h,01eh,008h,000h	; 8794  .<..(...
	defb 000h,023h,013h,008h,004h,032h,031h,000h	; 879c  .#...21.
	defb 01eh,027h,00eh,007h,037h,027h,01eh,000h	; 87a4  .'..7'..
	defb 00ch,008h,004h,000h,000h,000h,000h,000h	; 87ac  ........
	defb 018h,01ch,00eh,006h,00eh,01ch,018h,000h	; 87b4  ........
	defb 006h,00eh,01ch,018h,01ch,00eh,006h,000h	; 87bc  ........
	defb 00ch,02dh,01eh,03fh,01eh,02dh,00ch,000h	; 87c4  .-.?.-..
	defb 000h,000h,00ch,01eh,01eh,00ch,000h,000h	; 87cc  ........
	defb 000h,000h,000h,000h,000h,00ch,008h,004h	; 87d4  ........
	defb 000h,000h,000h,03eh,03eh,000h,000h,000h	; 87dc  ...>>...
	defb 000h,000h,000h,000h,000h,006h,006h,000h	; 87e4  ........
	defb 040h,020h,010h,008h,004h,002h,001h,000h	; 87ec  @ ......
	defb 01ch,026h,063h,063h,063h,032h,01ch,000h	; 87f4  .&ccc2..
	defb 018h,01ch,018h,018h,018h,018h,07eh,000h	; 87fc  ......~.
	defb 03eh,063h,070h,038h,01eh,007h,07fh,000h	; 8804  >cp8....
	defb 07eh,030h,018h,03ch,060h,063h,03eh,000h	; 880c  ~0.<`c>.
	defb 038h,03ch,036h,033h,07fh,030h,030h,000h	; 8814  8<63.00.
	defb 03eh,002h,03eh,060h,060h,063h,03eh,000h	; 881c  >.>``c>.
	defb 03ch,006h,003h,03fh,063h,063h,03eh,000h	; 8824  <..?cc>.
	defb 07fh,063h,030h,018h,00ch,00ch,00ch,000h	; 882c  .c0.....
	defb 01eh,023h,027h,01eh,079h,061h,03eh,000h	; 8834  .#'.ya>.
	defb 03eh,063h,063h,07eh,060h,030h,01eh,000h	; 883c  >cc~`0..
	defb 000h,006h,006h,000h,006h,006h,000h,000h	; 8844  ........
	defb 000h,006h,006h,000h,006h,004h,002h,000h	; 884c  ........
	defb 030h,038h,01ch,00eh,01ch,038h,030h,000h	; 8854  08...80.
	defb 000h,000h,03eh,03eh,000h,03eh,03eh,000h	; 885c  ..>>.>>.
	defb 007h,00eh,01ch,00ch,00eh,007h,003h,000h	; 8864  ........
	defb 01eh,039h,038h,038h,01ch,000h,01ch,000h	; 886c  .988....
	defb 03eh,042h,0d9h,085h,085h,0d9h,042h,03eh	; 8874  >B....B>
	defb 01eh,03fh,039h,039h,03fh,039h,039h,000h	; 887c  .?99?99.
	defb 01fh,027h,027h,01fh,027h,027h,01fh,000h	; 8884  .''.''..
	defb 01eh,027h,007h,007h,007h,027h,01eh,000h	; 888c  .'...'..
	defb 01fh,027h,027h,027h,027h,027h,01fh,000h	; 8894  .'''''..
	defb 03eh,007h,007h,01fh,007h,007h,03eh,000h	; 889c  >.....>.
	defb 03eh,007h,007h,01fh,007h,007h,007h,000h	; 88a4  >.......
	defb 01eh,027h,007h,007h,037h,027h,01eh,000h	; 88ac  .'..7'..
	defb 027h,027h,027h,03fh,027h,027h,027h,000h	; 88b4  '''?'''.
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,000h	; 88bc  ........
	defb 038h,038h,038h,038h,038h,03ah,01ch,000h	; 88c4  88888:..
	defb 027h,027h,027h,01fh,027h,027h,027h,000h	; 88cc  '''.'''.
	defb 007h,007h,007h,007h,007h,007h,03fh,000h	; 88d4  ......?.
	defb 016h,03fh,02bh,02bh,02bh,02bh,02bh,000h	; 88dc  .?+++++.
	defb 01eh,027h,027h,027h,027h,027h,027h,000h	; 88e4  .''''''.
	defb 01eh,027h,027h,027h,027h,027h,01eh,000h	; 88ec  .'''''..
	defb 01fh,027h,027h,01fh,007h,007h,007h,000h	; 88f4  .''.....
	defb 01eh,027h,027h,027h,027h,027h,03eh,000h	; 88fc  .'''''>.
	defb 01fh,027h,027h,01fh,027h,027h,027h,000h	; 8904  .''.'''.
	defb 01eh,023h,00fh,01eh,03ch,031h,01eh,000h	; 890c  .#..<1..
	defb 03eh,01ch,01ch,01ch,01ch,01ch,01ch,000h	; 8914  >.......
	defb 027h,027h,027h,027h,027h,027h,01eh,000h	; 891c  ''''''..
	defb 027h,027h,027h,01eh,01eh,01eh,00ch,000h	; 8924  '''.....
	defb 035h,035h,035h,035h,035h,03fh,01ah,000h	; 892c  55555?..
	defb 027h,027h,027h,01eh,027h,027h,027h,000h	; 8934  '''.'''.
	defb 027h,027h,027h,03eh,01ch,01ch,01ch,000h	; 893c  '''>....
	defb 03fh,038h,018h,00ch,006h,007h,03fh,000h	; 8944  ?8....?.
	defb 03ch,00eh,00eh,00eh,00eh,00eh,00eh,03ch	; 894c  <......<
	defb 001h,002h,004h,008h,010h,020h,040h,000h	; 8954  ..... @.
	defb 01eh,038h,038h,038h,038h,038h,035h,01eh	; 895c  .888885.
	defb 000h,000h,004h,00eh,013h,000h,000h,000h	; 8964  ........
	defb 000h,000h,000h,000h,000h,000h,07fh,000h	; 896c  ........
	defb 00ch,00ch,004h,008h,000h,000h,000h,000h	; 8974  ........
	defb 000h,000h,01eh,039h,039h,039h,036h,000h	; 897c  ...9996.
	defb 007h,007h,01fh,027h,027h,027h,01eh,000h	; 8984  ...'''..
	defb 000h,000h,01eh,027h,007h,027h,01eh,000h	; 898c  ...'.'..
	defb 038h,038h,03eh,039h,039h,039h,01eh,000h	; 8994  88>999..
	defb 000h,000h,01eh,027h,01fh,007h,03eh,000h	; 899c  ...'..>.
	defb 01ch,02eh,00eh,03eh,00eh,00eh,00eh,000h	; 89a4  ...>....
	defb 000h,000h,01eh,039h,039h,03eh,038h,01fh	; 89ac  ...99>8.
	defb 007h,007h,007h,01fh,027h,027h,027h,000h	; 89b4  ....'''.
	defb 01ch,000h,01ch,01ch,01ch,01ch,01ch,000h	; 89bc  ........
	defb 038h,000h,038h,038h,038h,038h,03ah,01ch	; 89c4  8.8888:.
	defb 007h,027h,027h,01fh,027h,027h,027h,000h	; 89cc  .''.'''.
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,000h	; 89d4  ........
	defb 000h,000h,016h,03fh,02bh,02bh,02bh,000h	; 89dc  ...?+++.
	defb 000h,000h,01eh,027h,027h,027h,027h,000h	; 89e4  ...''''.
	defb 000h,000h,01eh,027h,027h,027h,01eh,000h	; 89ec  ...'''..
	defb 000h,000h,01fh,027h,027h,027h,01fh,007h	; 89f4  ...'''..
	defb 000h,000h,03eh,039h,039h,039h,03eh,038h	; 89fc  ..>999>8
	defb 000h,000h,01ch,02eh,00eh,00eh,00eh,000h	; 8a04  ........
	defb 000h,000h,01eh,023h,00ch,031h,01eh,000h	; 8a0c  ...#.1..
	defb 00eh,00eh,03eh,00eh,00eh,02eh,01ch,000h	; 8a14  ..>.....
	defb 000h,000h,027h,027h,027h,027h,01eh,000h	; 8a1c  ..''''..
	defb 000h,000h,027h,027h,016h,016h,00ch,000h	; 8a24  ..''....
	defb 000h,000h,035h,035h,035h,03fh,01ah,000h	; 8a2c  ..555?..
	defb 000h,000h,027h,027h,01eh,027h,027h,000h	; 8a34  ..''.''.
	defb 000h,000h,039h,039h,039h,03eh,038h,01fh	; 8a3c  ..999>8.
	defb 000h,000h,03fh,01ch,00eh,007h,03fh,000h	; 8a44  ..?...?.
	defb 038h,03ch,00ch,00eh,00ch,00ch,03ch,038h	; 8a4c  8<....<8
	defb 008h,008h,008h,008h,008h,008h,008h,008h	; 8a54  ........
	defb 00eh,01eh,018h,038h,018h,018h,01eh,00eh	; 8a5c  ...8....
	defb 000h,000h,000h,026h,019h,000h,000h,000h	; 8a64  ...&....
	defb 018h,00ch,006h,03fh,006h,00ch,018h,000h	; 8a6c  ...?....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8a74  ........
	defb 000h,000h,000h,000h,00eh,00ah,00eh,000h	; 8a7c  ........
	defb 038h,008h,008h,008h,000h,000h,000h,000h	; 8a84  8.......
	defb 000h,000h,000h,008h,008h,008h,00eh,000h	; 8a8c  ........
	defb 000h,000h,000h,000h,002h,004h,008h,000h	; 8a94  ........
	defb 000h,000h,000h,00ch,00ch,000h,000h,000h	; 8a9c  ........
	defb 000h,03eh,020h,03eh,020h,010h,008h,000h	; 8aa4  .> > ...
	defb 000h,000h,03eh,020h,018h,008h,004h,000h	; 8aac  ..> ....
	defb 000h,000h,010h,008h,00ch,00ah,008h,000h	; 8ab4  ........
	defb 000h,000h,008h,03eh,022h,020h,018h,000h	; 8abc  ...>" ..
	defb 000h,000h,000h,03eh,008h,008h,03eh,000h	; 8ac4  ...>..>.
	defb 000h,000h,010h,03eh,018h,014h,012h,000h	; 8acc  ...>....
	defb 000h,000h,004h,03eh,024h,014h,004h,000h	; 8ad4  ...>$...
	defb 000h,000h,000h,01ch,010h,010h,03eh,000h	; 8adc  ......>.
	defb 000h,000h,03eh,020h,03eh,020h,03eh,000h	; 8ae4  ..> > >.
	defb 000h,000h,000h,02ah,02ah,020h,018h,000h	; 8aec  ...** ..
	defb 000h,000h,000h,03eh,000h,000h,000h,000h	; 8af4  ...>....
	defb 03eh,020h,028h,018h,008h,008h,004h,000h	; 8afc  > (.....
	defb 020h,010h,008h,00ch,00ah,008h,008h,000h	; 8b04   .......
	defb 008h,03eh,022h,022h,020h,010h,008h,000h	; 8b0c  .>"" ...
	defb 000h,03eh,008h,008h,008h,008h,03eh,000h	; 8b14  .>....>.
	defb 010h,03eh,010h,018h,014h,012h,010h,000h	; 8b1c  .>......
	defb 004h,03eh,024h,024h,024h,024h,012h,000h	; 8b24  .>$$$$..
	defb 008h,03eh,008h,03eh,008h,008h,008h,000h	; 8b2c  .>.>....
	defb 000h,03ch,024h,022h,020h,010h,00ch,000h	; 8b34  .<$" ...
	defb 004h,03ch,012h,010h,010h,010h,008h,000h	; 8b3c  .<......
	defb 000h,03eh,020h,020h,020h,020h,03eh,000h	; 8b44  .>    >.
	defb 014h,03eh,014h,014h,010h,008h,004h,000h	; 8b4c  .>......
	defb 000h,006h,020h,026h,020h,010h,00eh,000h	; 8b54  .. & ...
	defb 000h,03eh,020h,010h,008h,014h,022h,000h	; 8b5c  .> ...".
	defb 004h,03eh,024h,014h,004h,004h,038h,000h	; 8b64  .>$...8.
	defb 000h,022h,022h,024h,020h,010h,00ch,000h	; 8b6c  .""$ ...
	defb 000h,03ch,024h,02ah,030h,010h,00ch,000h	; 8b74  .<$*0...
	defb 010h,00eh,008h,03eh,008h,008h,004h,000h	; 8b7c  ...>....
	defb 000h,02ah,02ah,02ah,020h,010h,008h,000h	; 8b84  .*** ...
	defb 01ch,000h,03eh,008h,008h,008h,004h,000h	; 8b8c  ..>.....
	defb 004h,004h,004h,00ch,014h,004h,004h,000h	; 8b94  ........
	defb 008h,008h,03eh,008h,008h,004h,002h,000h	; 8b9c  ..>.....
	defb 000h,01ch,000h,000h,000h,000h,03eh,000h	; 8ba4  ......>.
	defb 000h,03eh,020h,014h,008h,014h,002h,000h	; 8bac  .> .....
	defb 008h,03eh,010h,008h,01ch,02ah,008h,000h	; 8bb4  .>...*..
	defb 010h,010h,010h,010h,010h,008h,004h,000h	; 8bbc  ........
	defb 000h,000h,014h,024h,024h,024h,022h,000h	; 8bc4  ...$$$".
	defb 002h,002h,03eh,002h,002h,002h,03ch,000h	; 8bcc  ..>...<.
	defb 000h,03eh,020h,020h,020h,010h,00ch,000h	; 8bd4  .>   ...
	defb 000h,004h,00ah,010h,020h,020h,000h,000h	; 8bdc  ....  ..
	defb 008h,008h,03eh,008h,02ah,02ah,008h,000h	; 8be4  ..>.**..
	defb 000h,03eh,020h,020h,014h,008h,010h,000h	; 8bec  .>  ....
	defb 000h,01ch,000h,01ch,000h,01eh,020h,000h	; 8bf4  ...... .
	defb 000h,008h,004h,002h,022h,03eh,020h,000h	; 8bfc  ...."> .
	defb 000h,020h,020h,014h,008h,014h,002h,000h	; 8c04  .  .....
	defb 000h,03eh,004h,03eh,004h,004h,038h,000h	; 8c0c  .>.>..8.
	defb 004h,004h,03eh,024h,014h,004h,004h,000h	; 8c14  ..>$....
	defb 000h,01ch,010h,010h,010h,010h,03eh,000h	; 8c1c  ......>.
	defb 000h,03eh,020h,03eh,020h,020h,03eh,000h	; 8c24  .> >  >.
	defb 01ch,000h,03eh,020h,020h,010h,008h,000h	; 8c2c  ..>  ...
	defb 022h,022h,022h,022h,020h,010h,008h,000h	; 8c34  """" ...
	defb 000h,008h,00ah,00ah,02ah,02ah,01ah,000h	; 8c3c  ....**..
	defb 000h,002h,002h,022h,012h,00ah,006h,000h	; 8c44  ..."....
	defb 000h,03eh,022h,022h,022h,022h,03eh,000h	; 8c4c  .>"""">.
	defb 000h,03eh,022h,022h,020h,010h,008h,000h	; 8c54  .>"" ...
	defb 000h,006h,000h,020h,020h,010h,00eh,000h	; 8c5c  ...  ...
	defb 008h,012h,004h,000h,000h,000h,000h,000h	; 8c64  ........
	defb 00eh,00ah,00eh,000h,000h,000h,000h,000h	; 8c6c  ........
	defb 042h,0bfh,052h,012h,012h,012h,009h,000h	; 8c74  B.R.....
	defb 044h,0bfh,044h,01fh,004h,004h,004h,000h	; 8c7c  D.D.....
	defb 040h,0beh,052h,011h,010h,008h,006h,000h	; 8c84  @.R.....
	defb 042h,0beh,049h,008h,008h,008h,004h,000h	; 8c8c  B.I.....
	defb 040h,0bfh,050h,010h,010h,010h,01fh,000h	; 8c94  @.P.....
	defb 04ah,0bfh,04ah,00ah,008h,004h,002h,000h	; 8c9c  J.J.....
	defb 040h,0a3h,050h,013h,010h,008h,007h,000h	; 8ca4  @.P.....
	defb 040h,0bfh,050h,008h,004h,00ah,011h,000h	; 8cac  @.P.....
	defb 042h,0bfh,052h,00ah,002h,002h,01ch,000h	; 8cb4  B.R.....
	defb 040h,0b1h,051h,012h,010h,008h,006h,000h	; 8cbc  @.Q.....
	defb 040h,0beh,052h,015h,018h,008h,006h,000h	; 8cc4  @.R.....
	defb 048h,0a7h,044h,01fh,004h,004h,002h,000h	; 8ccc  H.D.....
	defb 040h,0b5h,055h,015h,010h,008h,004h,000h	; 8cd4  @.U.....
	defb 04eh,0a0h,05fh,004h,004h,004h,002h,000h	; 8cdc  N._.....
	defb 022h,052h,022h,006h,00ah,002h,002h,000h	; 8ce4  "R".....
	defb 040h,0a4h,048h,011h,011h,011h,011h,000h	; 8cec  @.H.....
	defb 041h,0a1h,05fh,001h,001h,001h,01fh,000h	; 8cf4  A._.....
	defb 040h,0bfh,050h,010h,010h,008h,006h,000h	; 8cfc  @.P.....
	defb 040h,0a2h,045h,008h,010h,010h,000h,000h	; 8d04  @.E.....
	defb 044h,0bfh,044h,004h,015h,015h,004h,000h	; 8d0c  D.D.....
	defb 0e0h,0a4h,0e8h,011h,011h,011h,011h,000h	; 8d14  ........
	defb 0e1h,0a1h,0ffh,001h,001h,001h,01fh,000h	; 8d1c  ........
	defb 0e0h,0bfh,0f0h,010h,010h,008h,006h,000h	; 8d24  ........
	defb 0e0h,0a2h,0e5h,008h,010h,010h,000h,000h	; 8d2c  ........
	defb 0e4h,0bfh,0e4h,004h,015h,015h,004h,000h	; 8d34  ........

; ======================================================================
; CODIGO 0x8d3c..0x8e4c  (272 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- Los dibujos comprimidos ---
; ----------------------------------------------------------------------
saca_dibujo:		; El dibujo A: de su banco a la RAM o a la VRAM
	ld c,a			;8d3c
	call banco_del_dibujo		;8d3d   ; banco_del_dibujo: B = el banco del dibujo A
	ld a,c			;8d40
	add a,a			;8d41
	ld hl,08e5eh		;8d42   ; donde esta
	add a,l			;8d45   ; HL + A
	ld l,a			;8d46
	jr nc,L_8D4A		;8d47
	inc h			;8d49   ; con su acarreo
L_8D4A:
	ld e,(hl)			;8d4a   ; DE = la palabra
	inc hl			;8d4b
	ld d,(hl)			;8d4c
	ld a,b			;8d4d   ; su banco
	ld (06000h),a		;8d4e
	call segun_dibujo		;8d51   ; segun_dibujo: 0 a 0x0C a la RAM
	xor a			;8d54   ; el banco 0
	ld (06000h),a		;8d55   ; mapper: vuelve el codigo a 0x4000
	ret			;8d58
segun_dibujo:		; 0 a 0x0C a la RAM; 0x0D, 0x0E, 0x10 y 0x11 a la VRAM; 0x0F a la pagina 1; 0x14 y 0x15, botones
	ld a,c			;8d59
	cp 00dh		;8d5a   ; a la RAM
	jr c,abre_en_ram		;8d5c   ; abre_en_ram: Lo mismo, a la RAM desde 0xD000
	cp 00fh		;8d5e   ; el cruce
	jr z,abre_en_pagina_1		;8d60   ; abre_en_pagina_1: Lo mismo, a la RAM que hay debajo del cartucho, en 0x4000
	cp 014h		;8d62   ; (el 0x12 y el 0x13 no se piden nunca)
	jp nc,saca_botones		;8d64   ; saca_botones: Junta seis botones de 240 bytes en 0xCA00
	ld hl,00000h		;8d67   ; desde arriba
	cp 010h		;8d6a   ; la charla
	jr nz,L_8D71		;8d6c
	ld hl,03380h		;8d6e   ; el panel de la charla, desde la linea 103
L_8D71:
	di			;8d71
	call abre_en_vram		;8d72   ; abre_en_vram: Descomprime de DE a la VRAM
	ei			;8d75
	ret			;8d76
abre_en_vram:		; Descomprime de DE a la VRAM: n y byte repetido, o 0x80 + n y n bytes; 0 acaba
	call vram_escribe		;8d77   ; vram_escribe: Prepara la VRAM para escribir en HL
L_8D7A:
	ld a,(de)			;8d7a
	inc de			;8d7b
	ld b,a			;8d7c
	or a			;8d7d   ; 0: fin
	ret z			;8d7e   ; 0: nada que hacer
	jp m,L_8D8B		;8d7f
	ld a,(de)			;8d82
	inc de			;8d83
L_8D84:
	call 0f300h		;8d84   ; OUT (datos del VDP), A
	djnz L_8D84		;8d87
	jr L_8D7A		;8d89
L_8D8B:
	res 7,b		;8d8b   ; n bytes tal cual
L_8D8D:
	ld a,(de)			;8d8d
	inc de			;8d8e
	call 0f300h		;8d8f   ; OUT (datos del VDP), A
	djnz L_8D8D		;8d92
	jr L_8D7A		;8d94
abre_en_ram:		; Lo mismo, a la RAM desde 0xD000
	ld hl,0d000h		;8d96   ; la RAM de los decorados
L_8D99:
	ld a,(de)			;8d99
	inc de			;8d9a
	ld b,a			;8d9b
	or a			;8d9c   ; 0: fin
	ret z			;8d9d   ; 0: nada que hacer
	jp m,L_8DA9		;8d9e
	ld a,(de)			;8da1
	inc de			;8da2
L_8DA3:
	ld (hl),a			;8da3
	inc hl			;8da4
	djnz L_8DA3		;8da5
	jr L_8D99		;8da7
L_8DA9:
	res 7,b		;8da9   ; n bytes tal cual
L_8DAB:
	ld a,(de)			;8dab
	inc de			;8dac
	ld (hl),a			;8dad
	inc hl			;8dae
	djnz L_8DAB		;8daf
	jr L_8D99		;8db1
abre_en_pagina_1:		; Lo mismo, a la RAM que hay debajo del cartucho, en 0x4000
	ld hl,04000h		;8db3   ; la pagina 1
L_8DB6:
	ld a,(de)			;8db6
	inc de			;8db7
	ld b,a			;8db8
	or a			;8db9   ; 0: fin
	ret z			;8dba   ; 0: nada que hacer
	jp m,L_8DE2		;8dbb
	ld a,(de)			;8dbe
	inc de			;8dbf
	push de			;8dc0
	di			;8dc1
	push af			;8dc2
	push bc			;8dc3
	push hl			;8dc4
	ld a,(0c001h)		;8dc5   ; deja ver la RAM
	ld h,040h		;8dc8   ; pagina 1
	call 00024h		;8dca   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	pop hl			;8dcd
	pop bc			;8dce
	pop af			;8dcf
L_8DD0:
	ld (hl),a			;8dd0
	inc hl			;8dd1
	djnz L_8DD0		;8dd2
	push hl			;8dd4
	ld a,(0c000h)		;8dd5   ; y vuelve el cartucho
	ld h,040h		;8dd8   ; pagina 1
	call 00024h		;8dda   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	pop hl			;8ddd
	ei			;8dde
	pop de			;8ddf
	jr L_8DB6		;8de0
L_8DE2:
	res 7,b		;8de2
	push bc			;8de4
	push hl			;8de5
	ld hl,0c3f6h		;8de6   ; los bytes tal cual pasan por 0xC3F6: origen y destino comparten la ventana
L_8DE9:
	ld a,(de)			;8de9
	inc de			;8dea
	ld (hl),a			;8deb
	inc hl			;8dec
	djnz L_8DE9		;8ded
	di			;8def
	push de			;8df0
	ld a,(0c001h)		;8df1   ; 0xC001 ranura de la RAM en la pagina 1
	ld h,040h		;8df4   ; pagina 1
	call 00024h		;8df6   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	pop de			;8df9
	pop hl			;8dfa
	pop bc			;8dfb
	push de			;8dfc
	ld de,0c3f6h		;8dfd   ; de 0xC3F6 a su sitio
L_8E00:
	ld a,(de)			;8e00
	inc de			;8e01
	ld (hl),a			;8e02
	inc hl			;8e03
	djnz L_8E00		;8e04
	push hl			;8e06
	ld a,(0c000h)		;8e07   ; 0xC000 ranura del cartucho en la pagina 1
	ld h,040h		;8e0a   ; pagina 1
	call 00024h		;8e0c   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	pop hl			;8e0f
	ei			;8e10
	pop de			;8e11
	jr L_8DB6		;8e12
saca_botones:		; Junta seis botones de 240 bytes en 0xCA00
	sub 014h		;8e14
	ld b,a			;8e16   ; x 12: seis direcciones
	add a,a			;8e17
	add a,b			;8e18
	add a,a			;8e19
	add a,a			;8e1a
	ld hl,08e82h		;8e1b   ; t_botones: Dos juegos de seis botones
	add a,l			;8e1e   ; HL + A
	ld l,a			;8e1f
	jr nc,L_8E23		;8e20
	inc h			;8e22   ; con su acarreo
L_8E23:
	ld bc,0ca00h		;8e23   ; sitio de los botones
	ld a,006h		;8e26   ; seis botones
L_8E28:
	push af			;8e28
	ld e,(hl)			;8e29   ; DE = la palabra
	inc hl			;8e2a
	ld d,(hl)			;8e2b
	inc hl			;8e2c
	ld a,0f0h		;8e2d   ; 240 bytes, 30 x 16 puntos
L_8E2F:
	ex af,af'			;8e2f
	ld a,(de)			;8e30
	inc de			;8e31
	ld (bc),a			;8e32
	inc bc			;8e33
	ex af,af'			;8e34   ; la cuenta de lineas
	dec a			;8e35
	jr nz,L_8E2F		;8e36   ; otra
	pop af			;8e38
	dec a			;8e39
	jr nz,L_8E28		;8e3a
	ret			;8e3c
banco_del_dibujo:		; B = el banco del dibujo A
	ld b,006h		;8e3d   ; los botones, en el 6
	cp 014h		;8e3f
	ret nc			;8e41
	ld hl,08e4ch		;8e42   ; t_banco_dibujo: El banco de los dibujos 0 a 0x11
	add a,l			;8e45   ; HL + A
	ld l,a			;8e46
	jr nc,L_8E4A		;8e47
	inc h			;8e49   ; con su acarreo
L_8E4A:
	ld b,(hl)			;8e4a
	ret			;8e4b

; ----------------------------------------------------------------------
; DATOS t_banco_dibujo: El banco de los dibujos 0 a 0x11
;   0x8e4c..0x8e5e  (18 bytes)
DATA_t_banco_dibujo:
	defb 007h,007h,002h,002h,004h,002h,003h,003h,004h,002h,004h,003h,004h,006h,007h,007h	; 8e4c  ................
	defb 005h,005h	; 8e5c

; ----------------------------------------------------------------------
; DATOS t_donde_dibujo: Donde empieza cada uno
;   0x8e5e..0x8e82  (36 bytes)
DATA_t_donde_dibujo:
	defw 04000h,048c8h,04000h,05423h,06a2bh,06591h	; 8e5e
	defw 05704h,04000h,04e11h,06d10h,04000h,06be1h	; 8e6a
	defw 05c12h,04000h,07000h,052d9h,04000h,050d2h	; 8e76

; ----------------------------------------------------------------------
; DATOS t_botones: Dos juegos de seis botones: el del panel y el de la charla
;   0x8e82..0x8e9a  (24 bytes)
DATA_t_botones:
	defw 05cf0h,05c00h,06380h,06470h,06290h,060b0h	; 8e82
	defw 061a0h,05c00h,05fc0h,05de0h,05ed0h,060b0h	; 8e8e

; ======================================================================
; CODIGO 0x8e9a..0x9203  (873 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- Ordenes del VDP ---
; ----------------------------------------------------------------------
rellena_rect:		; HMMV: de (H, L) a (D, E) con el byte B
	di			;8e9a
	push bc			;8e9b
	ld c,011h		;8e9c   ; R#17 = 36
	ld b,024h		;8e9e   ; 0x24
	call vdp_reg		;8ea0   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	pop bc			;8ea3
	ld a,(00007h)		;8ea4
	add a,003h		;8ea7   ; el puerto de los registros seguidos
	ld c,a			;8ea9
	xor a			;8eaa
	out (c),h		;8eab   ; R#36 y R#37: DX
	out (c),a		;8ead
	out (c),l		;8eaf   ; R#38 y R#39: DY
	out (c),a		;8eb1
	ld a,h			;8eb3   ; el ancho, y hacia que lado
	sub d			;8eb4
	ld d,004h		;8eb5   ; bit 2: hacia la izquierda
	jp nc,L_8EBE		;8eb7
	ld d,000h		;8eba   ; o hacia atras
	neg		;8ebc   ; en positivo
L_8EBE:
	ld h,a			;8ebe   ; lo mismo con el alto
	ld a,l			;8ebf
	sub e			;8ec0
	ld e,008h		;8ec1   ; bit 3: hacia arriba
	jp nc,L_8ECA		;8ec3
	ld e,000h		;8ec6   ; o hacia atras
	neg		;8ec8   ; en positivo
L_8ECA:
	out (c),h		;8eca   ; R#40 y R#41
	ld h,a			;8ecc
	xor a			;8ecd
	out (c),a		;8ece   ; R#42 y R#43
	out (c),h		;8ed0
	out (c),a		;8ed2
	out (c),b		;8ed4   ; R#44: el color
	or d			;8ed6
	or e			;8ed7
	out (c),a		;8ed8   ; R#45: los sentidos
	ld a,0c0h		;8eda   ; HMMV
	out (c),a		;8edc
	jp espera_vdp		;8ede   ; espera_vdp: Hasta que acabe la orden
copia_en_y:		; YMMM: mueve filas enteras, de L a C con el alto hasta E
	di			;8ee1
	push bc			;8ee2
	ld c,011h		;8ee3   ; R#17 = 34
	ld b,022h		;8ee5   ; 0x22
	call vdp_reg		;8ee7   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld a,(00007h)		;8eea
	add a,003h		;8eed
	ld c,a			;8eef
	xor a			;8ef0
	out (c),l		;8ef1
	out (c),a		;8ef3
	ld a,l			;8ef5
	sub e			;8ef6   ; el alto y el sentido
	ld e,008h		;8ef7   ; bit 3: hacia arriba
	jp nc,L_8F00		;8ef9
	ld e,000h		;8efc   ; o hacia atras
	neg		;8efe   ; en positivo
L_8F00:
	ld l,a			;8f00
	ld a,d			;8f01
	or e			;8f02
	pop de			;8f03
	push af			;8f04
	xor a			;8f05
	out (c),d		;8f06
	out (c),a		;8f08
	out (c),e		;8f0a
	out (c),a		;8f0c
	out (c),a		;8f0e
	out (c),a		;8f10
	out (c),l		;8f12
	out (c),a		;8f14
	out (c),a		;8f16
	pop af			;8f18
	out (c),a		;8f19
	ld a,0e0h		;8f1b   ; YMMM
	out (c),a		;8f1d
	jr espera_vdp		;8f1f   ; espera_vdp: Hasta que acabe la orden
copia_rect:		; HMMM de (H, L) - (D, E) a (B, C)
	di			;8f21
	push bc			;8f22
	jr L_8F28		;8f23
copia_rect_igual_y:		; HMMM, sin cambiar de altura
	di			;8f25
	push bc			;8f26
	ld l,c			;8f27
L_8F28:
	ld c,011h		;8f28   ; R#17 = 32
	ld b,020h		;8f2a   ; 0x20
	call vdp_reg		;8f2c   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld a,(00007h)		;8f2f
	add a,003h		;8f32
	ld c,a			;8f34
	xor a			;8f35
	out (c),h		;8f36   ; SX
	out (c),a		;8f38
	out (c),l		;8f3a   ; SY
	out (c),a		;8f3c
	ld a,h			;8f3e   ; el ancho y el sentido
	sub d			;8f3f
	ld d,004h		;8f40   ; bit 2: hacia la izquierda
	jr nc,L_8F48		;8f42
	ld d,000h		;8f44   ; o hacia atras
	neg		;8f46   ; en positivo
L_8F48:
	ld h,a			;8f48
	ld a,l			;8f49   ; el alto
	sub e			;8f4a
	ld e,008h		;8f4b   ; bit 3: hacia arriba
	jr nc,L_8F53		;8f4d
	ld e,000h		;8f4f   ; o hacia atras
	neg		;8f51   ; en positivo
L_8F53:
	ld l,a			;8f53
	ld a,d			;8f54
	or e			;8f55
	pop de			;8f56
	push af			;8f57
	xor a			;8f58
	out (c),d		;8f59   ; DX
	out (c),a		;8f5b
	out (c),e		;8f5d   ; DY
	out (c),a		;8f5f
	out (c),h		;8f61   ; ancho
	out (c),a		;8f63
	out (c),l		;8f65   ; alto
	out (c),a		;8f67
	out (c),a		;8f69
	pop af			;8f6b
	out (c),a		;8f6c
	ld a,0d0h		;8f6e   ; HMMM
	out (c),a		;8f70
espera_vdp:		; Hasta que acabe la orden
	push bc			;8f72
	di			;8f73
	ld c,00fh		;8f74   ; R#15 = 2
	ld b,002h		;8f76   ; 0x02
	call vdp_reg		;8f78   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call 0f30ch		;8f7b   ; IN A, (estado del VDP)
	ei			;8f7e
	pop bc			;8f7f
	and 001h		;8f80   ; CE: sigue
	jp nz,espera_vdp		;8f82   ; espera_vdp: Hasta que acabe la orden
	ret			;8f85

; ----------------------------------------------------------------------
; --- Los efectos de sonido: tres canales, diez fichas por canal; manda la de numero mas bajo ---
; ----------------------------------------------------------------------
un_cuadro_de_sonido:		; Elige ficha en cada canal, escribe y avanza
	call elige_a		;8f86   ; elige_a: La ficha que manda en el canal A
	call elige_b		;8f89   ; elige_b: En el B
	call elige_c		;8f8c   ; elige_c: En el C
	call mezclador		;8f8f   ; mezclador: R#7
	call escribe_paso		;8f92   ; escribe_paso: El registro y valor del paso en curso de cada canal
	call avanza_a		;8f95   ; avanza_a: Avanza las diez fichas del canal A
	call avanza_b		;8f98   ; avanza_b: Las del B
	jp avanza_c		;8f9b   ; avanza_c: Las del C
elige_a:		; La ficha que manda en el canal A
	ld hl,0c5a2h		;8f9e   ; 0xC5A2 efecto que suena en A
	ld ix,0c476h		;8fa1   ; 0xC476 efectos del canal A (10 fichas)
	jr elige		;8fa5   ; elige: La primera ficha encendida
elige_b:		; En el B
	ld hl,0c5a5h		;8fa7   ; 0xC5A5 efecto que suena en B
	ld ix,0c4dah		;8faa   ; 0xC4DA efectos del canal B (10 fichas)
	jr elige		;8fae   ; elige: La primera ficha encendida
elige_c:		; En el C
	ld hl,0c5a8h		;8fb0   ; 0xC5A8 efecto que suena en C
	ld ix,0c53eh		;8fb3   ; 0xC53E efectos del canal C (10 fichas)
elige:		; La primera ficha encendida; si ha cambiado, escribe sus registros de arranque
	ld b,00ah		;8fb7   ; diez fichas
L_8FB9:
	ld a,(ix+000h)		;8fb9   ; +0x00 2: empieza; 1: sigue; 0: callado
	or a			;8fbc
	jr nz,L_8FC9		;8fbd
	ld de,0000ah		;8fbf   ; la siguiente
	add ix,de		;8fc2
	djnz L_8FB9		;8fc4
	ld (hl),0ffh		;8fc6   ; ninguna
	ret			;8fc8
L_8FC9:
	ld a,00ah		;8fc9   ; su numero
	sub b			;8fcb   ; cual es
	ld c,a			;8fcc
	ld a,(ix+000h)		;8fcd   ; +0x00 2: empieza; 1: sigue; 0: callado
	cp 002h		;8fd0   ; recien puesta: siempre
	jr z,L_8FD7		;8fd2
	ld a,c			;8fd4
	xor (hl)			;8fd5
	ret z			;8fd6   ; es la misma de antes
L_8FD7:
	ld (hl),c			;8fd7
	ld (ix+000h),001h		;8fd8   ; +0x00 2: empieza; 1: sigue; 0: callado
	push ix		;8fdc
	pop de			;8fde
	push de			;8fdf
	inc hl			;8fe0
	ld (hl),e			;8fe1
	inc hl			;8fe2
	ld (hl),d			;8fe3
	dec b			;8fe4
	jp m,L_8FFC		;8fe5
	jr z,L_8FFC		;8fe8
L_8FEA:
	ld a,(ix+00ah)		;8fea   ; las que van detras se quedan en marcha, sin sonar
	or a			;8fed
	jr z,L_8FF2		;8fee
	ld a,001h		;8ff0   ; en marcha
L_8FF2:
	ld (ix+00ah),a		;8ff2   ; +0x0A la ficha siguiente
	ld de,0000ah		;8ff5
	add ix,de		;8ff8
	djnz L_8FEA		;8ffa
L_8FFC:
	pop ix		;8ffc
	ld l,(ix+007h)		;8ffe   ; registros de arranque
	ld h,(ix+008h)		;9001   ; +0x08 registros de arranque (alta)
escribe_registros:		; Parejas registro, valor; acaba en 0xFF
	ld a,(hl)			;9004
	cp 0ffh		;9005   ; el final de la lista
	ret z			;9007
	inc hl			;9008
	ld e,(hl)			;9009
	inc hl			;900a
	call 00093h		;900b   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	jr escribe_registros		;900e   ; escribe_registros: Parejas registro, valor
mezclador:		; R#7: suma lo que abre cada canal
	ld d,000h		;9010
	ld c,d			;9012
	ld a,(0c5a2h)		;9013   ; 0xC5A2 efecto que suena en A
	inc a			;9016
	jr z,L_901F		;9017
	ld hl,(0c5a3h)		;9019   ; la mascara de A
	inc hl			;901c
	ld a,(hl)			;901d
	cpl			;901e
L_901F:
	or c			;901f
	ld c,a			;9020
	ld a,(0c5a5h)		;9021   ; 0xC5A5 efecto que suena en B
	inc a			;9024
	jr z,L_902D		;9025
	ld hl,(0c5a6h)		;9027   ; 0xC5A6 su ficha
	inc hl			;902a
	ld a,(hl)			;902b
	cpl			;902c
L_902D:
	or c			;902d   ; y la de B
	ld c,a			;902e
	ld a,(0c5a8h)		;902f   ; 0xC5A8 efecto que suena en C
	inc a			;9032
	jr z,L_903B		;9033
	ld hl,(0c5a9h)		;9035   ; 0xC5A9 su ficha
	inc hl			;9038
	ld a,(hl)			;9039
	cpl			;903a
L_903B:
	or c			;903b   ; y la de C
	cpl			;903c
	and 03fh		;903d   ; los puertos, como hacen falta
	or 080h		;903f   ; los puertos del PSG: A entrada, B salida
	ld e,a			;9041
	ld a,007h		;9042
	jp 00093h		;9044   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
escribe_paso:		; El registro y valor del paso en curso de cada canal
	ld a,(0c5a2h)		;9047   ; 0xC5A2 efecto que suena en A
	cp 0ffh		;904a
	jr z,L_905E		;904c
	ld ix,(0c5a3h)		;904e   ; 0xC5A3 su ficha
	ld l,(ix+002h)		;9052   ; por donde va
	ld h,(ix+003h)		;9055   ; +0x03 por donde va (alta)
	ld a,(hl)			;9058
	inc hl			;9059
	ld e,(hl)			;905a
	call 00093h		;905b   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
L_905E:
	ld a,(0c5a5h)		;905e   ; 0xC5A5 efecto que suena en B
	cp 0ffh		;9061
	jr z,L_9075		;9063
	ld ix,(0c5a6h)		;9065   ; 0xC5A6 su ficha
	ld l,(ix+002h)		;9069   ; el de B
	ld h,(ix+003h)		;906c   ; +0x03 por donde va (alta)
	ld a,(hl)			;906f
	inc hl			;9070
	ld e,(hl)			;9071
	call 00093h		;9072   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
L_9075:
	ld a,(0c5a8h)		;9075   ; 0xC5A8 efecto que suena en C
	cp 0ffh		;9078
	ret z			;907a
	ld ix,(0c5a9h)		;907b   ; 0xC5A9 su ficha
	ld l,(ix+002h)		;907f   ; el de C
	ld h,(ix+003h)		;9082   ; +0x03 por donde va (alta)
	ld a,(hl)			;9085
	inc hl			;9086
	ld e,(hl)			;9087
	jp 00093h		;9088   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
avanza_a:		; Avanza las diez fichas del canal A
	ld ix,0c476h		;908b   ; 0xC476 efectos del canal A (10 fichas)
	ld c,000h		;908f   ; los registros 0 y 1
	jr avanza_canal		;9091   ; avanza_canal: Todas las encendidas, suenen o no
avanza_b:		; Las del B
	ld ix,0c4dah		;9093   ; 0xC4DA efectos del canal B (10 fichas)
	ld c,002h		;9097   ; los registros 2 y 3
	jr avanza_canal		;9099   ; avanza_canal: Todas las encendidas, suenen o no
avanza_c:		; Las del C
	ld ix,0c53eh		;909b   ; 0xC53E efectos del canal C (10 fichas)
	ld c,004h		;909f   ; los registros 4 y 5
avanza_canal:		; Todas las encendidas, suenen o no
	ld b,00ah		;90a1   ; diez fichas
L_90A3:
	ld a,(ix+000h)		;90a3   ; +0x00 2: empieza; 1: sigue; 0: callado
	or a			;90a6
	call nz,avanza_ficha		;90a7   ; avanza_ficha: Un cuadro menos
	ld de,0000ah		;90aa
	add ix,de		;90ad
	djnz L_90A3		;90af
	ret			;90b1
avanza_ficha:		; Un cuadro menos; al acabar, el paso siguiente
	ld a,(ix+006h)		;90b2   ; +0x06 tiempo que le queda
	or a			;90b5
	jr z,L_90BC		;90b6
	dec (ix+006h)		;90b8   ; +0x06 tiempo que le queda
	ret			;90bb
L_90BC:
	ld e,(ix+002h)		;90bc   ; +0x02 por donde va (baja)
	ld d,(ix+003h)		;90bf   ; +0x03 por donde va (alta)
	inc de			;90c2   ; cada paso, tres bytes: registro, valor, cuadros
	inc de			;90c3
	inc de			;90c4
	ld a,(de)			;90c5
	inc a			;90c6
	jr z,acaba_ficha		;90c7   ; 0xFF: se acaba
	inc a			;90c9
	jr z,repite_ficha		;90ca   ; 0xFE: vuelve al principio
	ld (ix+002h),e		;90cc   ; +0x02 por donde va (baja)
	ld (ix+003h),d		;90cf   ; +0x03 por donde va (alta)
	inc de			;90d2
	inc de			;90d3
	ld a,(de)			;90d4   ; lo que dura
	ld (ix+006h),a		;90d5   ; +0x06 tiempo que le queda
	ret			;90d8
acaba_ficha:		; Tono y volumen del canal a cero
	push de			;90d9
	ld a,c			;90da
	ld e,000h		;90db
	call 00093h		;90dd   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc a			;90e0
	call 00093h		;90e1   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	srl a		;90e4
	add a,008h		;90e6   ; 8 + canal
	call 00093h		;90e8   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;90eb
	ld (ix+000h),000h		;90ec   ; +0x00 2: empieza; 1: sigue; 0: callado
	ret			;90f0
repite_ficha:		; Desde el principio
	ld l,(ix+004h)		;90f1   ; +0x04 a donde vuelve (baja)
	ld h,(ix+005h)		;90f4   ; +0x05 a donde vuelve (alta)
	ld (ix+002h),l		;90f7   ; +0x02 por donde va (baja)
	ld (ix+003h),h		;90fa   ; +0x03 por donde va (alta)
	ret			;90fd

; ----------------------------------------------------------------------
; --- Los sprites ---
; ----------------------------------------------------------------------
sprite_un_color:		; El sprite A en (E, D), con el dibujo B y el color C
	push bc			;90fe
	push de			;90ff
	and 01fh		;9100   ; 32 como mucho
	push af			;9102
	add a,a			;9103
	add a,a			;9104
	ld hl,07600h		;9105   ; los atributos
	add a,l			;9108   ; HL + A
	ld l,a			;9109
	jr nc,L_910D		;910a
	inc h			;910c   ; con su acarreo
L_910D:
	call vram_escribe		;910d   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld a,d			;9110   ; Y
	call 0f300h		;9111   ; OUT (datos del VDP), A
	ld a,e			;9114   ; X
	call 0f300h		;9115   ; OUT (datos del VDP), A
	ld a,b			;9118   ; dibujo
	call 0f300h		;9119   ; OUT (datos del VDP), A
	pop af			;911c
	push af			;911d
	ld hl,0c5abh		;911e   ; 0xC5AB color de cada sprite (32)
	add a,l			;9121   ; ya tiene ese color?
	ld l,a			;9122
	jr nc,L_9126		;9123
	inc h			;9125   ; con su acarreo
L_9126:
	ld a,(hl)			;9126
	cp c			;9127
	jr z,L_9141		;9128
	ld (hl),c			;912a
	pop af			;912b
	ld l,a			;912c
	ld h,000h		;912d   ; a 16 bits
	add hl,hl			;912f   ; x 16: su tabla de colores
	add hl,hl			;9130   ; x 4
	add hl,hl			;9131   ; x 8
	add hl,hl			;9132   ; x 16
	ld de,07400h		;9133
	add hl,de			;9136
	ld a,c			;9137
	ld bc,00010h		;9138   ; 16 lineas
	call vram_rellena		;913b   ; vram_rellena: BC bytes de A desde la direccion HL de la VRAM
	pop de			;913e
	pop bc			;913f
	ret			;9140
L_9141:
	pop af			;9141
	pop de			;9142
	pop bc			;9143
	ret			;9144
sprite_colores:		; Lo mismo, con 16 colores en HL a los que se suma C
	push bc			;9145
	push de			;9146
	push hl			;9147
	and 01fh		;9148   ; 32 sprites
	push af			;914a
	add a,a			;914b
	add a,a			;914c
	ld hl,07600h		;914d   ; los atributos
	add a,l			;9150   ; HL + A
	ld l,a			;9151
	jr nc,L_9155		;9152
	inc h			;9154   ; con su acarreo
L_9155:
	di			;9155
	call vram_escribe		;9156   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld a,d			;9159   ; Y
	call 0f300h		;915a   ; OUT (datos del VDP), A
	ld a,e			;915d   ; X
	call 0f300h		;915e   ; OUT (datos del VDP), A
	ld a,b			;9161   ; dibujo
	call 0f300h		;9162   ; OUT (datos del VDP), A
	ei			;9165
	pop af			;9166
	ld l,a			;9167
	ld h,000h		;9168   ; a 16 bits
	add hl,hl			;916a   ; x 16
	add hl,hl			;916b   ; x 4
	add hl,hl			;916c   ; x 8
	add hl,hl			;916d   ; x 16
	ld de,07400h		;916e   ; la tabla de colores
	add hl,de			;9171
	di			;9172
	call vram_escribe		;9173   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld b,010h		;9176   ; 16 lineas
	pop hl			;9178
L_9179:
	ld a,(hl)			;9179
	inc hl			;917a
	or c			;917b   ; el bit EC
	call 0f300h		;917c   ; OUT (datos del VDP), A
	djnz L_9179		;917f
	ei			;9181
	pop de			;9182
	pop bc			;9183
	ret			;9184
quita_sprites:		; Los 32, fuera de la pantalla
	ld hl,07600h		;9185   ; VRAM 0x7600
	call vram_escribe		;9188   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld b,020h		;918b   ; 32 sprites
L_918D:
	ld a,0d9h		;918d   ; Y = 217
	call 0f300h		;918f   ; OUT (datos del VDP), A
	xor a			;9192
	call 0f300h		;9193   ; OUT (datos del VDP), A
	call 0f300h		;9196   ; OUT (datos del VDP), A
	call 0f300h		;9199   ; OUT (datos del VDP), A
	djnz L_918D		;919c
	ld hl,0c5abh		;919e   ; 0xC5AB color de cada sprite (32)
	ld a,0ffh		;91a1
	ld b,020h		;91a3   ; y sus colores, sin saber
L_91A5:
	ld (hl),a			;91a5
	inc hl			;91a6
	djnz L_91A5		;91a7
	ret			;91a9
carga_sprites:		; Monta los 42 dibujos fijos con piezas de 8 x 8
	ld hl,07800h		;91aa   ; la tabla de patrones
	ld (0c5cbh),hl		;91ad   ; 0xC5CB patron de sprite por donde va
	ld ix,0942bh		;91b0   ; que piezas lleva cada uno
	ld b,000h		;91b4
L_91B6:
	push bc			;91b6
	ld a,(ix+000h)		;91b7   ; +0x00 numero de pieza
	inc ix		;91ba
	call pon_pieza		;91bc   ; pon_pieza: La pieza A en el patron siguiente
	ld a,(ix+000h)		;91bf   ; +0x00 numero de pieza
	inc ix		;91c2
	call pon_pieza		;91c4   ; pon_pieza: La pieza A en el patron siguiente
	ld a,(ix+000h)		;91c7   ; +0x00 numero de pieza
	inc ix		;91ca
	call pon_pieza		;91cc   ; pon_pieza: La pieza A en el patron siguiente
	pop bc			;91cf
	push bc			;91d0
	ld a,b			;91d1
	cp 012h		;91d2   ; los 18 primeros llevan tres piezas y un hueco
	ld a,000h		;91d4   ; el hueco: la pieza 0
	jr c,L_91DD		;91d6
	ld a,(ix+000h)		;91d8   ; +0x00 numero de pieza
	inc ix		;91db
L_91DD:
	call pon_pieza		;91dd   ; pon_pieza: La pieza A en el patron siguiente
	pop bc			;91e0
	inc b			;91e1
	ld a,b			;91e2
	cp 02ah		;91e3   ; 42 dibujos
	jr nz,L_91B6		;91e5
	ret			;91e7
pon_pieza:		; La pieza A en el patron siguiente
	ld de,(0c5cbh)		;91e8   ; 0xC5CB patron de sprite por donde va
	ld hl,00008h		;91ec   ; 8 bytes por pieza
	add hl,de			;91ef
	ld (0c5cbh),hl		;91f0   ; 0xC5CB patron de sprite por donde va
	ld l,a			;91f3
	ld h,000h		;91f4   ; a 16 bits
	add hl,hl			;91f6   ; x 2
	add hl,hl			;91f7   ; x 4
	add hl,hl			;91f8   ; x 8: bytes por letra
	ld bc,09203h		;91f9   ; las piezas
	add hl,bc			;91fc
	ld bc,00008h		;91fd
	jp vram_copia		;9200   ; vram_copia: BC bytes de HL a la direccion DE de la VRAM

; ----------------------------------------------------------------------
; DATOS t_piezas: 69 piezas de 8 x 8 para los sprites fijos
;   0x9203..0x942b  (552 bytes)
DATA_t_piezas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9203  ........
	defb 000h,003h,003h,003h,003h,003h,003h,003h	; 920b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,003h	; 9213  ........
	defb 003h,003h,003h,003h,003h,003h,000h,000h	; 921b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,0fch	; 9223  ........
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh	; 922b  ........
	defb 000h,003h,003h,003h,003h,003h,003h,0ffh	; 9233  ........
	defb 07eh,0ffh,0ffh,0ffh,07eh,000h,000h,000h	; 923b  ~...~...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9243  ........
	defb 001h,001h,001h,001h,000h,0fch,0fch,000h	; 924b  ........
	defb 001h,001h,001h,001h,000h,000h,000h,000h	; 9253  ........
	defb 080h,080h,080h,080h,000h,03fh,03fh,000h	; 925b  .....??.
	defb 080h,080h,080h,080h,000h,000h,000h,000h	; 9263  ........
	defb 000h,000h,000h,000h,000h,001h,003h,007h	; 926b  ........
	defb 00fh,00ch,000h,000h,000h,000h,000h,000h	; 9273  ........
	defb 000h,000h,000h,000h,000h,080h,0c0h,0e0h	; 927b  ........
	defb 0f0h,030h,000h,000h,000h,000h,000h,000h	; 9283  .0......
	defb 000h,000h,00ch,00fh,007h,003h,001h,000h	; 928b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9293  ........
	defb 000h,000h,030h,0f0h,0e0h,0c0h,080h,000h	; 929b  ..0.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 92a3  ........
	defb 000h,000h,000h,000h,000h,000h,001h,003h	; 92ab  ........
	defb 003h,003h,001h,000h,000h,000h,000h,000h	; 92b3  ........
	defb 0fch,054h,0fch,0fch,054h,0fch,000h,000h	; 92bb  .T..T...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 92c3  ........
	defb 07eh,054h,07eh,07eh,054h,07eh,000h,000h	; 92cb  ~T~~T~..
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 92d3  ........
	defb 000h,0a8h,003h,001h,0a8h,001h,001h,000h	; 92db  ........
	defb 003h,007h,006h,007h,003h,000h,000h,000h	; 92e3  ........
	defb 000h,02ah,080h,000h,02ah,000h,000h,000h	; 92eb  .*..*...
	defb 080h,0c0h,0c0h,040h,080h,000h,000h,000h	; 92f3  ...@....
	defb 000h,0fch,054h,0fch,054h,000h,000h,000h	; 92fb  ..T.T...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9303  ........
	defb 000h,07eh,054h,07eh,054h,000h,000h,000h	; 930b  .~T~T...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9313  ........
	defb 000h,000h,0abh,001h,0a8h,001h,001h,000h	; 931b  ........
	defb 001h,003h,004h,002h,001h,000h,000h,000h	; 9323  ........
	defb 000h,000h,0aah,000h,02ah,000h,000h,000h	; 932b  ....*...
	defb 000h,080h,080h,080h,000h,000h,000h,000h	; 9333  ........
	defb 000h,000h,0fch,054h,000h,000h,000h,000h	; 933b  ...T....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9343  ........
	defb 000h,000h,07eh,054h,000h,000h,000h,000h	; 934b  ..~T....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9353  ........
	defb 000h,000h,003h,0a9h,000h,001h,001h,000h	; 935b  ........
	defb 001h,001h,007h,001h,001h,000h,000h,000h	; 9363  ........
	defb 000h,000h,080h,02ah,000h,000h,000h,000h	; 936b  ...*....
	defb 000h,000h,040h,000h,000h,000h,000h,000h	; 9373  ..@.....
	defb 000h,054h,0fch,054h,0fch,000h,000h,000h	; 937b  .T.T....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9383  ........
	defb 000h,054h,07eh,054h,07eh,000h,000h,000h	; 938b  .T~T~...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9393  ........
	defb 000h,0a8h,003h,0a9h,000h,001h,001h,000h	; 939b  ........
	defb 001h,003h,003h,003h,001h,000h,000h,000h	; 93a3  ........
	defb 000h,02ah,080h,02ah,000h,000h,000h,000h	; 93ab  .*.*....
	defb 000h,080h,0c0h,000h,000h,000h,000h,000h	; 93b3  ........
	defb 000h,000h,000h,000h,040h,0c0h,080h,080h	; 93bb  ....@...
	defb 080h,080h,080h,0c0h,040h,000h,000h,000h	; 93c3  ....@...
	defb 000h,000h,000h,000h,020h,030h,018h,01ch	; 93cb  .... 0..
	defb 01ch,01ch,018h,030h,020h,000h,000h,000h	; 93d3  ...0 ...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 93db  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 93e3  ........
	defb 000h,000h,000h,000h,003h,003h,005h,004h	; 93eb  ........
	defb 000h,01fh,022h,02fh,03fh,03fh,03fh,03fh	; 93f3  .."/????
	defb 000h,000h,000h,000h,0e0h,0f0h,0e8h,008h	; 93fb  ........
	defb 000h,0feh,031h,0fdh,0ffh,0fdh,0ffh,0ffh	; 9403  ..1.....
	defb 003h,003h,005h,004h,000h,01fh,022h,02fh	; 940b  ......"/
	defb 03fh,03fh,03fh,03fh,03fh,03fh,02eh,01fh	; 9413  ??????..
	defb 0e0h,0f0h,0e8h,008h,000h,0feh,031h,0fdh	; 941b  ......1.
	defb 0ffh,0fdh,0ffh,0ffh,0ffh,0fdh,0f9h,0feh	; 9423  ........

; ----------------------------------------------------------------------
; DATOS t_montaje: Que piezas lleva cada dibujo: 18 de tres y 24 de cuatro;
;   sobran 20 bytes
;   0x942b..0x94d5  (170 bytes)
DATA_t_montaje:
	defb 007h,000h,000h	; 942b
	defb 000h,000h,000h	; 942e
	defb 001h,000h,000h	; 9431
	defb 002h,003h,000h	; 9434
	defb 001h,003h,000h	; 9437
	defb 002h,000h,004h	; 943a
	defb 001h,000h,004h	; 943d
	defb 002h,003h,004h	; 9440
	defb 001h,003h,004h	; 9443
	defb 005h,000h,000h	; 9446
	defb 006h,000h,000h	; 9449
	defb 005h,003h,000h	; 944c
	defb 006h,003h,000h	; 944f
	defb 005h,000h,004h	; 9452
	defb 006h,000h,004h	; 9455
	defb 005h,003h,004h	; 9458
	defb 006h,003h,004h	; 945b
	defb 008h,000h,000h	; 945e
	defb 009h,00ah,00bh	; 9461
	defb 00ch,00dh,00eh	; 9464
	defb 00fh,010h,011h	; 9467
	defb 012h,013h,014h	; 946a
	defb 015h,016h,037h	; 946d
	defb 038h,039h,03ah	; 9470
	defb 03bh,03ch,017h	; 9473
	defb 018h,019h,01ah	; 9476
	defb 01bh,01ch,01dh	; 9479
	defb 01eh,01fh,020h	; 947c
	defb 021h,022h,023h	; 947f
	defb 024h,025h,026h	; 9482
	defb 027h,028h,029h	; 9485
	defb 02ah,02bh,02ch	; 9488
	defb 02dh,02eh,02fh	; 948b
	defb 030h,031h,032h	; 948e
	defb 033h,034h,035h	; 9491
	defb 036h,000h,03dh	; 9494
	defb 000h,03fh,000h	; 9497
	defb 041h,000h,043h	; 949a
	defb 03dh,03eh,03fh	; 949d
	defb 040h,041h,042h	; 94a0
	defb 043h,044h,000h	; 94a3
	defb 000h,000h,000h	; 94a6
	defb 000h,000h,000h	; 94a9
	defb 000h,000h,000h	; 94ac
	defb 000h,000h,000h	; 94af
	defb 000h,000h,000h	; 94b2
	defb 000h,000h,000h	; 94b5
	defb 000h,000h,000h	; 94b8
	defb 000h,000h,000h	; 94bb
	defb 000h,000h,000h	; 94be
	defb 000h,000h,000h	; 94c1
	defb 000h,000h,000h	; 94c4
	defb 000h,000h,000h	; 94c7
	defb 000h,000h,000h	; 94ca
	defb 000h,000h,000h	; 94cd
	defb 000h,000h,000h	; 94d0
	defb 000h,000h	; 94d3

; ======================================================================
; CODIGO 0x94d5..0x957b  (166 bytes)
; ======================================================================


pinta_cursor:		; El cursor del texto, sprite 0
	ld a,(0c314h)		;94d5   ; 0xC314 fila del texto
	cp 017h		;94d8
	jr c,L_94DE		;94da   ; no baja de la fila 23
	ld a,017h		;94dc   ; se queda en la 23
L_94DE:
	ld d,a			;94de
	add a,a			;94df   ; x 2
	add a,a			;94e0   ; x 4
	add a,a			;94e1   ; x 8
	add a,d			;94e2   ; x 9: lo que mide una fila
	dec a			;94e3
	ld d,a			;94e4
	ld a,(0c313h)		;94e5   ; 0xC313 columna del texto
	add a,a			;94e8   ; x 8
	add a,a			;94e9   ; x 4
	add a,a			;94ea   ; x 8
	ld e,a			;94eb
	ld b,044h		;94ec   ; el cuadro lleno
	ld c,021h		;94ee
	ld a,000h		;94f0
	jp sprite_un_color		;94f2   ; sprite_un_color: El sprite A en
pinta_mira:		; La mira del laser, sprite 1
	ld b,004h		;94f5   ; el dibujo 4: nada
	ld a,(0c307h)		;94f7   ; 0xC307 texto o paso en curso
	cp 006h		;94fa   ; antes de la prueba no se ve
	jr c,L_9506		;94fc
	ld a,(0c2eah)		;94fe   ; 0xC2EA reloj: sube cada 4 cuadros
	rrca			;9501   ; un cuadro si y otro no
	jr nc,L_9506		;9502
	ld b,048h		;9504   ; la mira
L_9506:
	ld a,(0c2f1h)		;9506   ; 0xC2F1 mira del laser, Y
	sub 02fh		;9509   ; el centro de la mira
	ld d,a			;950b
	ld a,(0c2f0h)		;950c   ; 0xC2F0 mira del laser, X
	sub 024h		;950f
	ld e,a			;9511
	ld c,022h		;9512
	ld a,001h		;9514
	jp sprite_un_color		;9516   ; sprite_un_color: El sprite A en
pinta_flecha:		; Enciende la flecha del rumbo y apaga la de antes
	ld a,(0c2edh)		;9519   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	ld hl,0c5cdh		;951c   ; 0xC5CD flecha encendida
	cp (hl)			;951f   ; 0xC5CD flecha encendida
	ret z			;9520   ; ya estaba
	ld b,a			;9521
	add a,a			;9522
	add a,b			;9523   ; x 3
	ld hl,0957bh		;9524   ; t_mano: Y, X y dibujo del puntero en cada rumbo
	add a,l			;9527   ; HL + A
	ld l,a			;9528
	jr nc,L_952C		;9529
	inc h			;952b   ; con su acarreo
L_952C:
	ld d,(hl)			;952c   ; Y
	inc hl			;952d
	ld e,(hl)			;952e   ; X
	inc hl			;952f
	ld b,(hl)			;9530   ; dibujo
	inc hl			;9531
	ld c,028h		;9532   ; color 8, naranja
	ld a,000h		;9534   ; sprite 0
	call sprite_un_color		;9536   ; sprite_un_color: El sprite A en
	ld hl,09587h		;9539   ; la de antes, apagada
	ld a,(0c5cdh)		;953c   ; 0xC5CD flecha encendida
	cp 0ffh		;953f
	call nz,copia_flecha		;9541   ; copia_flecha: La flecha A, de las cuatro de HL a la VRAM
	ld hl,0958fh		;9544   ; y la nueva, encendida
	ld a,(0c2edh)		;9547   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	ld (0c5cdh),a		;954a   ; 0xC5CD flecha encendida
copia_flecha:		; La flecha A, de las cuatro de HL a la VRAM
	add a,a			;954d
	ld c,a			;954e
	add a,l			;954f   ; HL + A
	ld l,a			;9550
	jr nc,L_9554		;9551
	inc h			;9553   ; con su acarreo
L_9554:
	ld e,(hl)			;9554   ; DE = la palabra
	inc hl			;9555
	ld d,(hl)			;9556
	ld a,c			;9557
	ld hl,09597h		;9558
	add a,l			;955b   ; HL + A
	ld l,a			;955c
	jr nc,L_9560		;955d
	inc h			;955f   ; con su acarreo
L_9560:
	ld a,(hl)			;9560   ; la direccion
	inc hl			;9561
	ld h,(hl)			;9562   ; de la tabla
	ld l,a			;9563
	ld c,080h		;9564   ; una linea mas abajo
	ld a,00eh		;9566   ; 14 lineas
L_9568:
	ex af,af'			;9568
	call vram_escribe		;9569   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld b,008h		;956c   ; 8 bytes: 16 puntos
L_956E:
	ld a,(de)			;956e
	inc de			;956f
	call 0f300h		;9570   ; OUT (datos del VDP), A
	djnz L_956E		;9573
	add hl,bc			;9575
	ex af,af'			;9576   ; la cuenta de lineas
	dec a			;9577
	jr nz,L_9568		;9578   ; otra
	ret			;957a

; ----------------------------------------------------------------------
; DATOS t_mano: Y, X y dibujo del puntero en cada rumbo
;   0x957b..0x9587  (12 bytes)
DATA_t_mano:
	defb 022h,0cdh,04ch	; 957b
	defb 035h,0cch,050h	; 957e
	defb 029h,0d9h,058h	; 9581
	defb 029h,0c4h,054h	; 9584

; ----------------------------------------------------------------------
; DATOS t_flechas: Las cuatro apagadas, las cuatro encendidas y su sitio en la
;   pantalla
;   0x9587..0x959f  (24 bytes)
DATA_t_flechas:
	defw 0959fh,0967fh,0975fh,0983fh	; 9587  -> DATA_d_flechas 0x967f 0x975f 0x983f
	defw 0960fh,096efh,097cfh,098afh	; 958f
	defw 00d66h,01ee6h,015eeh,0165eh	; 9597

; ----------------------------------------------------------------------
; DATOS d_flechas: Ocho flechas de 16 x 14 puntos
;   0x959f..0x991f  (896 bytes)
DATA_d_flechas:
	defb 006h,066h,0eeh,000h,000h,0e6h,066h,060h	; 959f  .f....f`
	defb 00eh,0eeh,0eeh,000h,000h,0eeh,0eeh,0e0h	; 95a7  ........
	defb 000h,0eeh,0eeh,0e0h,000h,00eh,0eeh,000h	; 95af  ........
	defb 0b0h,0eeh,0eeh,0e0h,000h,00eh,0eeh,000h	; 95b7  ........
	defb 0b0h,0eeh,0e0h,0eeh,000h,00eh,0eeh,000h	; 95bf  ........
	defb 000h,0eeh,0e0h,0eeh,000h,00eh,0eeh,000h	; 95c7  ........
	defb 000h,0eeh,0e0h,00eh,0e0h,00eh,0eeh,000h	; 95cf  ........
	defb 000h,0eeh,0e0h,00eh,0e0h,00eh,0eeh,000h	; 95d7  ........
	defb 000h,0eeh,0e0h,000h,0eeh,00eh,0eeh,000h	; 95df  ........
	defb 000h,0eeh,0e0h,000h,0eeh,00eh,0eeh,000h	; 95e7  ........
	defb 0c0h,0eeh,0e0h,000h,00eh,0eeh,0eeh,000h	; 95ef  ........
	defb 0c0h,0eeh,0e0h,000h,00eh,0eeh,0eeh,000h	; 95f7  ........
	defb 0ceh,0eeh,0eeh,000h,000h,0eeh,0eeh,0ebh	; 95ff  ........
	defb 0ceh,0eeh,0eeh,000h,000h,0eeh,0eeh,0ebh	; 9607  ........
	defb 00ch,0cch,011h,000h,000h,01ch,0cch,0c0h	; 960f  ........
	defb 001h,011h,011h,000h,000h,011h,011h,010h	; 9617  ........
	defb 000h,011h,011h,010h,000h,001h,011h,000h	; 961f  ........
	defb 0b0h,011h,011h,010h,000h,001h,011h,000h	; 9627  ........
	defb 0b0h,011h,010h,011h,000h,001h,011h,000h	; 962f  ........
	defb 000h,011h,010h,011h,000h,001h,011h,000h	; 9637  ........
	defb 000h,011h,010h,001h,010h,001h,011h,000h	; 963f  ........
	defb 000h,011h,010h,001h,010h,001h,011h,000h	; 9647  ........
	defb 000h,011h,010h,000h,011h,001h,011h,000h	; 964f  ........
	defb 000h,011h,010h,000h,011h,001h,011h,000h	; 9657  ........
	defb 0c0h,011h,010h,000h,001h,011h,011h,000h	; 965f  ........
	defb 0c0h,011h,010h,000h,001h,011h,011h,000h	; 9667  ........
	defb 0c1h,011h,011h,000h,000h,011h,011h,01bh	; 966f  ........
	defb 0c1h,011h,011h,000h,000h,011h,011h,01bh	; 9677  ........
	defb 0c0h,00eh,0eeh,0eeh,0eeh,0eeh,0e0h,00ch	; 967f  ........
	defb 0c0h,00eh,0eeh,0eeh,0eeh,0eeh,0e0h,00ch	; 9687  ........
	defb 0ceh,0eeh,0eeh,000h,000h,000h,0eeh,0e0h	; 968f  ........
	defb 0ceh,0eeh,0eeh,000h,000h,000h,0eeh,0e0h	; 9697  ........
	defb 00eh,0eeh,0eeh,000h,000h,000h,000h,000h	; 969f  ........
	defb 00eh,0eeh,0eeh,000h,000h,000h,000h,000h	; 96a7  ........
	defb 000h,00eh,0eeh,0eeh,0eeh,0eeh,000h,000h	; 96af  ........
	defb 000h,00eh,0eeh,0eeh,0eeh,0eeh,000h,000h	; 96b7  ........
	defb 00eh,000h,000h,000h,000h,0eeh,0eeh,0e0h	; 96bf  ........
	defb 0ceh,000h,000h,000h,000h,0eeh,0eeh,0e0h	; 96c7  ........
	defb 0ceh,0eeh,000h,000h,000h,0eeh,0eeh,0e0h	; 96cf  ........
	defb 00eh,0eeh,000h,000h,000h,0eeh,0eeh,0e0h	; 96d7  ........
	defb 000h,000h,0eeh,0eeh,0eeh,0eeh,0e0h,000h	; 96df  ........
	defb 000h,000h,0eeh,0eeh,0eeh,0eeh,0e0h,00dh	; 96e7  ........
	defb 0c0h,001h,011h,011h,011h,011h,010h,00ch	; 96ef  ........
	defb 0c0h,001h,011h,011h,011h,011h,010h,00ch	; 96f7  ........
	defb 0c1h,011h,011h,000h,000h,000h,011h,010h	; 96ff  ........
	defb 0c1h,011h,011h,000h,000h,000h,011h,010h	; 9707  ........
	defb 001h,011h,011h,000h,000h,000h,000h,000h	; 970f  ........
	defb 001h,011h,011h,000h,000h,000h,000h,000h	; 9717  ........
	defb 000h,001h,011h,011h,011h,011h,000h,000h	; 971f  ........
	defb 000h,001h,011h,011h,011h,011h,000h,000h	; 9727  ........
	defb 001h,000h,000h,000h,000h,011h,011h,010h	; 972f  ........
	defb 0c1h,000h,000h,000h,000h,011h,011h,010h	; 9737  ........
	defb 0c1h,011h,000h,000h,000h,011h,011h,010h	; 973f  ........
	defb 001h,011h,000h,000h,000h,011h,011h,010h	; 9747  ........
	defb 000h,000h,011h,011h,011h,011h,010h,000h	; 974f  ........
	defb 000h,000h,011h,011h,011h,011h,010h,000h	; 9757  ........
	defb 006h,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0e6h	; 975f  ........
	defb 006h,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0e6h	; 9767  ........
	defb 000h,00eh,0eeh,0eeh,000h,000h,000h,00eh	; 976f  ........
	defb 000h,00eh,0eeh,0eeh,000h,000h,000h,00eh	; 9777  ........
	defb 000h,00eh,0eeh,0eeh,000h,000h,0e0h,000h	; 977f  ........
	defb 000h,00eh,0eeh,0eeh,000h,000h,0e0h,000h	; 9787  ........
	defb 000h,00eh,0eeh,0eeh,0eeh,0eeh,0e0h,000h	; 978f  ........
	defb 000h,00eh,0eeh,0eeh,0eeh,0eeh,0e0h,000h	; 9797  ........
	defb 000h,00eh,0eeh,0eeh,000h,000h,0e0h,000h	; 979f  ........
	defb 000h,00eh,0eeh,0eeh,000h,000h,0e0h,000h	; 97a7  ........
	defb 000h,00eh,0eeh,0eeh,000h,000h,000h,00eh	; 97af  ........
	defb 000h,00eh,0eeh,0eeh,000h,000h,000h,00eh	; 97b7  ........
	defb 000h,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0e6h	; 97bf  ........
	defb 006h,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0e6h	; 97c7  ........
	defb 00ch,011h,011h,011h,011h,011h,011h,01ch	; 97cf  ........
	defb 00ch,011h,011h,011h,011h,011h,011h,01ch	; 97d7  ........
	defb 000h,001h,011h,011h,000h,000h,000h,001h	; 97df  ........
	defb 000h,001h,011h,011h,000h,000h,000h,001h	; 97e7  ........
	defb 000h,001h,011h,011h,000h,000h,010h,000h	; 97ef  ........
	defb 000h,001h,011h,011h,000h,000h,010h,000h	; 97f7  ........
	defb 000h,001h,011h,011h,011h,011h,010h,000h	; 97ff  ........
	defb 000h,001h,011h,011h,011h,011h,010h,000h	; 9807  ........
	defb 000h,001h,011h,011h,000h,000h,010h,000h	; 980f  ........
	defb 000h,001h,011h,011h,000h,000h,010h,000h	; 9817  ........
	defb 000h,001h,011h,011h,000h,000h,000h,001h	; 981f  ........
	defb 000h,001h,011h,011h,000h,000h,000h,001h	; 9827  ........
	defb 000h,011h,011h,011h,011h,011h,011h,01ch	; 982f  ........
	defb 00fh,011h,011h,011h,011h,011h,011h,01ch	; 9837  ........
	defb 066h,0eeh,0e0h,000h,00eh,0eeh,0eeh,0cch	; 983f  f.......
	defb 06eh,0eeh,0e0h,000h,00eh,0eeh,0eeh,000h	; 9847  n.......
	defb 00eh,0eeh,000h,000h,000h,0eeh,0e0h,000h	; 984f  ........
	defb 00eh,0eeh,000h,000h,000h,0eeh,0e0h,000h	; 9857  ........
	defb 00eh,0eeh,000h,0eeh,000h,0eeh,0e0h,000h	; 985f  ........
	defb 00eh,0eeh,000h,0eeh,000h,0eeh,0e0h,000h	; 9867  ........
	defb 00eh,0eeh,00eh,0eeh,0e0h,0eeh,0e0h,000h	; 986f  ........
	defb 00eh,0eeh,00eh,0eeh,0e0h,0eeh,0e0h,000h	; 9877  ........
	defb 000h,0eeh,0eeh,000h,0eeh,0eeh,000h,000h	; 987f  ........
	defb 000h,0eeh,0eeh,000h,0eeh,0eeh,000h,000h	; 9887  ........
	defb 000h,0eeh,0e0h,000h,00eh,0eeh,000h,000h	; 988f  ........
	defb 000h,0eeh,0e0h,000h,00eh,0eeh,000h,000h	; 9897  ........
	defb 000h,0eeh,0e0h,000h,00eh,0eeh,000h,0cch	; 989f  ........
	defb 000h,0eeh,0e0h,000h,00eh,0eeh,000h,0cch	; 98a7  ........
	defb 0cch,011h,010h,000h,001h,011h,011h,0cch	; 98af  ........
	defb 0c1h,011h,010h,000h,001h,011h,011h,000h	; 98b7  ........
	defb 001h,011h,000h,000h,000h,011h,010h,000h	; 98bf  ........
	defb 001h,011h,000h,000h,000h,011h,010h,000h	; 98c7  ........
	defb 001h,011h,000h,011h,000h,011h,010h,000h	; 98cf  ........
	defb 001h,011h,000h,011h,000h,011h,010h,000h	; 98d7  ........
	defb 001h,011h,001h,011h,010h,011h,010h,000h	; 98df  ........
	defb 001h,011h,001h,011h,010h,011h,010h,000h	; 98e7  ........
	defb 000h,011h,011h,000h,011h,011h,000h,000h	; 98ef  ........
	defb 000h,011h,011h,000h,011h,011h,000h,000h	; 98f7  ........
	defb 000h,011h,010h,000h,001h,011h,000h,000h	; 98ff  ........
	defb 000h,011h,010h,000h,001h,011h,000h,000h	; 9907  ........
	defb 000h,011h,010h,000h,001h,011h,000h,0cch	; 990f  ........
	defb 000h,011h,010h,000h,001h,011h,000h,0cch	; 9917  ........

; ======================================================================
; CODIGO 0x991f..0x9a9c  (381 bytes)
; ======================================================================


pinta_robot:		; El robot en el mapa, sprite 19
	ld a,(0c37ah)		;991f   ; 0xC37A X del robot en el mapa
	add a,040h		;9922   ; el margen del mapa
	ld l,a			;9924
	ld h,000h		;9925   ; a 16 bits
	jr nc,L_992A		;9927
	inc h			;9929
L_992A:
	ld a,(0c37ch)		;992a   ; 0xC37C Y del robot en el mapa
	add a,01fh		;992d   ; su Y
	call a_sprite		;992f   ; a_sprite: De X en HL y Y en A a X, Y y bit EC de sprite
	ld b,004h		;9932   ; el dibujo 4: nada
	ld a,(0c2eah)		;9934   ; 0xC2EA reloj: sube cada 4 cuadros
	and 004h		;9937   ; parpadea
	jr nz,L_994B		;9939
	ld a,(0c370h)		;993b   ; 0xC370 0xFF: el mapa ya no se ve
	or a			;993e   ; con el mapa estropeado no se ve
	jp m,L_994B		;993f
	ld a,(0c37eh)		;9942   ; ni fuera del panel
	and 0feh		;9945
	jr nz,L_994B		;9947
	ld b,000h		;9949   ; el dibujo 0: el robot
L_994B:
	ld a,c			;994b
	or 007h		;994c   ; color 7
	ld c,a			;994e
	ld a,013h		;994f
	jp sprite_un_color		;9951   ; sprite_un_color: El sprite A en
pinta_marca:		; La casilla marcada, sprite 20
	ld a,(0c37bh)		;9954   ; 0xC37B X de la marca
	add a,03dh		;9957   ; el margen del mapa
	ld l,a			;9959
	ld h,000h		;995a   ; a 16 bits
	jr nc,L_995F		;995c
	inc h			;995e
L_995F:
	ld a,(0c37dh)		;995f   ; 0xC37D Y de la marca
	add a,01ah		;9962   ; su Y
	call a_sprite		;9964   ; a_sprite: De X en HL y Y en A a X, Y y bit EC de sprite
	call casilla_marcada		;9967   ; casilla_marcada: HL = la casilla marcada, en el mapa de los tuneles
	ld a,(hl)			;996a
	and 00fh		;996b   ; la forma del tunel
	inc a			;996d
	add a,a			;996e
	add a,a			;996f
	call marca_a_ratos		;9970   ; marca_a_ratos: Dibujo A, o ninguno si el mapa falla
	ld a,b			;9973
	sub 004h		;9974   ; 0: no se ve
	ld (0c5cfh),a		;9976   ; 0 si no se ve
	ld a,c			;9979
	or 001h		;997a   ; color 1
	ld c,a			;997c
	ld a,014h		;997d
	jp sprite_un_color		;997f   ; sprite_un_color: El sprite A en
marca_a_ratos:		; Dibujo A, o ninguno si el mapa falla
	ld (0c5ceh),a		;9982   ; 0xC5CE dibujo de la marca
	ld b,004h		;9985   ; el dibujo 4: nada
	ld a,(0c37eh)		;9987   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	and 0feh		;998a
	ret nz			;998c
	ld a,(0c370h)		;998d   ; 0xC370 0xFF: el mapa ya no se ve
	or a			;9990
	ret m			;9991   ; bit 7: nada que hacer
	ld a,(0c371h)		;9992   ; 0xC371 0xFF: el mapa va a ratos
	or a			;9995
	jp p,L_99A6		;9996
	call azar		;9999   ; estropeado a medias
	rrca			;999c   ; la mitad de las veces no
	ret c			;999d
	ld a,(0c31eh)		;999e   ; 0xC31E casillas andadas: a las 174 se acaba
	and 00fh		;99a1   ; y solo cuatro casillas de cada dieciseis
	cp 004h		;99a3   ; 4 de cada 16
	ret nc			;99a5
L_99A6:
	ld a,(0c5ceh)		;99a6   ; 0xC5CE dibujo de la marca
	ld b,a			;99a9
	ret			;99aa
pinta_satelites:		; Los dos satelites, dos sprites cada uno
	ld a,(0c370h)		;99ab   ; 0xC370 0xFF: el mapa ya no se ve
	or a			;99ae
	jp m,L_99B8		;99af
	ld a,(0c37eh)		;99b2   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	or a			;99b5
	jr z,L_99BF		;99b6
L_99B8:
	ld d,0d8h		;99b8   ; fuera de la pantalla
	ld a,00fh		;99ba
	jp sprite_colores		;99bc   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
L_99BF:
	ld a,(0c2e4h)		;99bf   ; 0xC2E4 satelite 1, X
	add a,038h		;99c2   ; el margen del mapa
	ld l,a			;99c4
	ld h,000h		;99c5   ; a 16 bits
	jr nc,L_99CA		;99c7
	inc h			;99c9
L_99CA:
	ld a,(0c2e2h)		;99ca   ; 0xC2E2 satelite 1, Y
	and 07fh		;99cd   ; la Y va de 0 a 127: ida y vuelta
	cp 040h		;99cf   ; de 64 en adelante
	jr c,L_99D5		;99d1
	xor 07fh		;99d3   ; baja y sube
L_99D5:
	add a,0b2h		;99d5   ; su Y
	call a_sprite		;99d7   ; a_sprite: De X en HL y Y en A a X, Y y bit EC de sprite
	ld b,004h		;99da
	ld a,(0c2e7h)		;99dc   ; 0xC2E7 0xFF: satelites a la vista
	or a			;99df
	jr z,L_9A11		;99e0
	bit 0,c		;99e2   ; fuera por la izquierda
	jr nz,L_9A11		;99e4
	ld hl,09a9ch		;99e6   ; t_color_satelite: Colores de los cuatro dibujos, 32 lineas cada uno
	ld a,(0c2e6h)		;99e9   ; 0xC2E6 dibujo de los satelites
	and 003h		;99ec   ; cuatro dibujos
	add a,a			;99ee   ; x 2
	add a,a			;99ef   ; x 4
	add a,a			;99f0   ; x 8
	add a,a			;99f1   ; x 16
	add a,a			;99f2   ; x 32
	add a,l			;99f3   ; HL + A
	ld l,a			;99f4
	jr nc,L_99F8		;99f5
	inc h			;99f7   ; con su acarreo
L_99F8:
	push de			;99f8
	ld de,0c5d0h		;99f9   ; los colores, con el bit EC
	ld b,020h		;99fc   ; 32 lineas
L_99FE:
	ld a,(hl)			;99fe
	or c			;99ff
	ld (de),a			;9a00
	inc hl			;9a01
	inc de			;9a02
	djnz L_99FE		;9a03
	pop de			;9a05
	ld a,(0c2e6h)		;9a06   ; 0xC2E6 dibujo de los satelites
	and 003h		;9a09
	add a,a			;9a0b   ; x 2
	add a,a			;9a0c   ; x 4
	add a,a			;9a0d   ; x 8
	add a,05ch		;9a0e   ; desde el dibujo 0x5C
	ld b,a			;9a10
L_9A11:
	ld a,00fh		;9a11   ; sprite 15
	ld hl,0c5d0h		;9a13   ; colores en 0xC5D0
	call sprite_colores		;9a16   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ld a,b			;9a19
	cp 004h		;9a1a   ; si no se ve, igual
	jr z,L_9A25		;9a1c
	bit 0,c		;9a1e
	jr nz,L_9A25		;9a20
	add a,004h		;9a22   ; el dibujo siguiente
	ld b,a			;9a24
L_9A25:
	ld a,010h		;9a25   ; sprite 16
	ld hl,0c5e0h		;9a27   ; colores en 0xC5E0
	call sprite_colores		;9a2a   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ld a,(0c2e5h)		;9a2d   ; el segundo, igual
	add a,038h		;9a30   ; el margen del mapa
	ld l,a			;9a32
	ld h,000h		;9a33   ; a 16 bits
	jr nc,L_9A38		;9a35
	inc h			;9a37
L_9A38:
	ld a,(0c2e3h)		;9a38   ; 0xC2E3 satelite 2, Y
	and 07fh		;9a3b
	cp 040h		;9a3d   ; de 64 en adelante
	jr c,L_9A43		;9a3f
	xor 07fh		;9a41   ; baja y sube
L_9A43:
	add a,0b2h		;9a43   ; su Y
	call a_sprite		;9a45   ; a_sprite: De X en HL y Y en A a X, Y y bit EC de sprite
	ld b,004h		;9a48
	ld a,(0c2e7h)		;9a4a   ; 0xC2E7 0xFF: satelites a la vista
	or a			;9a4d
	jr z,L_9A7F		;9a4e
	bit 0,c		;9a50
	jr nz,L_9A7F		;9a52
	ld hl,09a9ch		;9a54   ; sus colores
	ld a,(0c2e6h)		;9a57   ; 0xC2E6 dibujo de los satelites
	and 003h		;9a5a
	add a,a			;9a5c   ; x 2
	add a,a			;9a5d   ; x 4
	add a,a			;9a5e   ; x 8
	add a,a			;9a5f   ; x 16
	add a,a			;9a60   ; x 32
	add a,l			;9a61   ; HL + A
	ld l,a			;9a62
	jr nc,L_9A66		;9a63
	inc h			;9a65   ; con su acarreo
L_9A66:
	push de			;9a66
	ld de,0c5d0h		;9a67   ; 0xC5D0 colores del satelite, primer sprite
	ld b,020h		;9a6a   ; 32 lineas
L_9A6C:
	ld a,(hl)			;9a6c
	or c			;9a6d
	ld (de),a			;9a6e
	inc hl			;9a6f
	inc de			;9a70
	djnz L_9A6C		;9a71
	pop de			;9a73
	ld a,(0c2e6h)		;9a74   ; 0xC2E6 dibujo de los satelites
	and 003h		;9a77
	add a,a			;9a79   ; x 2
	add a,a			;9a7a   ; x 4
	add a,a			;9a7b   ; x 8
	add a,05ch		;9a7c   ; desde el dibujo 0x5C
	ld b,a			;9a7e
L_9A7F:
	ld a,011h		;9a7f   ; sprite 17
	ld hl,0c5d0h		;9a81   ; colores en 0xC5D0
	call sprite_colores		;9a84   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ld a,b			;9a87
	cp 004h		;9a88
	jr z,L_9A93		;9a8a
	bit 0,c		;9a8c
	jr nz,L_9A93		;9a8e
	add a,004h		;9a90   ; el dibujo siguiente
	ld b,a			;9a92
L_9A93:
	ld a,012h		;9a93   ; sprite 18
	ld hl,0c5e0h		;9a95   ; colores en 0xC5E0
	call sprite_colores		;9a98   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ret			;9a9b

; ----------------------------------------------------------------------
; DATOS t_color_satelite: Colores de los cuatro dibujos, 32 lineas cada uno
;   0x9a9c..0x9b1c  (128 bytes)
DATA_t_color_satelite:
	defb 000h,00eh,00eh,00eh,00eh,00eh,00eh,00eh,003h,003h,001h,001h,001h,001h,001h,001h	; 9a9c  ................
	defb 00eh,001h,00fh,00ch,00ch,00fh,00ch,00ch,001h,00fh,00fh,00fh,00fh,001h,001h,001h	; 9aac  ................
	defb 001h,00eh,00eh,00eh,006h,006h,00eh,00eh,003h,003h,001h,001h,001h,001h,001h,001h	; 9abc  ................
	defb 00eh,001h,00fh,00ch,00ch,00ch,00ch,00ch,001h,00fh,00fh,00fh,00fh,001h,001h,001h	; 9acc  ................
	defb 001h,00eh,00eh,00eh,006h,00eh,00eh,003h,003h,001h,001h,001h,001h,001h,001h,00eh	; 9adc  ................
	defb 00eh,001h,00fh,00ch,00ch,00ch,00ch,00ch,001h,00fh,00fh,00fh,00fh,00fh,001h,001h	; 9aec  ................
	defb 001h,00eh,00eh,00eh,00eh,00eh,00eh,003h,003h,001h,001h,001h,001h,001h,001h,00eh	; 9afc  ................
	defb 00eh,001h,00ch,00ch,00ch,00ch,00ch,00ch,001h,00fh,00fh,00fh,00fh,00fh,001h,001h	; 9b0c  ................

; ----------------------------------------------------------------------
; DATOS sobra_9B1C: Un 1 suelto detras de la tabla
;   0x9b1c..0x9b1d  (1 bytes)
DATA_sobra_9B1C:
	defb 001h	; 9b1c

; ======================================================================
; CODIGO 0x9b1d..0x9c09  (236 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- El espia: doce sprites, recortados a la ventana ---
; ----------------------------------------------------------------------
pinta_espia:		; Cuerpo de 32 x 48 con dos planos, mas el maletin
	call recorta_espia		;9b1d   ; recorta_espia: Calcula lo que se ve y monta los 384 bytes de patrones
	ld a,(0c5f6h)		;9b20   ; 0xC5F6 color y bit EC
	ld c,a			;9b23
	cp 001h		;9b24   ; fuera por la derecha
	jr z,L_9B30		;9b26
	ld a,(0c5f5h)		;9b28   ; 0xC5F5 Y de los sprites del espia
	inc a			;9b2b
	cp 0c4h		;9b2c   ; o por la izquierda
	jr c,espia_dentro		;9b2e   ; espia_dentro: Los pone en su sitio
L_9B30:
	ld d,0d4h		;9b30   ; los diez, fuera
	ld a,002h		;9b32   ; sprite 2
L_9B34:
	push af			;9b34
	di			;9b35
	call sprite_un_color		;9b36   ; sprite_un_color: El sprite A en
	ei			;9b39
	pop af			;9b3a
	inc a			;9b3b
	cp 00ch		;9b3c   ; diez sprites: del 2 al 11
	jr nz,L_9B34		;9b3e
	ret			;9b40
espia_dentro:		; Los pone en su sitio
	ld de,03d6ah		;9b41   ; a mitad de la ventana
	ld c,022h		;9b44
	ld b,004h		;9b46
	ld a,(0c5f3h)		;9b48   ; 0xC5F3 postura del espia (dibujo)
	sub 004h		;9b4b   ; solo en las posturas 4 a 8
	cp 005h		;9b4d   ; el paso de la entrega
	jr nc,L_9B67		;9b4f
	cp 003h		;9b51   ; a la vuelta, los dibujos de la ida
	jr c,L_9B58		;9b53
	cpl			;9b55   ; ida y vuelta
	add a,007h		;9b56
L_9B58:
	add a,a			;9b58
	add a,a			;9b59
	add a,07ch		;9b5a   ; el maletin
	ld b,a			;9b5c
	ld c,020h		;9b5d   ; el objeto, si se ve
	ld hl,09b8dh		;9b5f
	add a,l			;9b62   ; HL + A
	ld l,a			;9b63
	jr nc,L_9B67		;9b64
	inc h			;9b66   ; con su acarreo
L_9B67:
	ld a,002h		;9b67   ; sprite 2
	call sprite_colores		;9b69   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ld a,c			;9b6c
	or 00bh		;9b6d   ; el contorno, color 11
	ld c,a			;9b6f
	ld de,(0c5f4h)		;9b70   ; seis sprites del primer plano: 32 x 48
	ld b,08ch		;9b74   ; dibujo 0x8C
	ld a,009h		;9b76   ; sprite 9
	call sprite_espia		;9b78   ; sprite_espia: El sprite, sin que se cuele la interrupcion
	ld a,e			;9b7b
	add a,010h		;9b7c   ; 16 a la derecha
	ld e,a			;9b7e
	ld b,090h		;9b7f   ; dibujo 0x90
	ld a,00ah		;9b81   ; sprite 10
	call sprite_espia		;9b83   ; sprite_espia: El sprite, sin que se cuele la interrupcion
	ld a,d			;9b86
	add a,010h		;9b87   ; 16 mas abajo
	ld d,a			;9b89
	ld b,098h		;9b8a   ; dibujo 0x98
	ld a,00bh		;9b8c   ; sprite 11
	call sprite_espia		;9b8e   ; sprite_espia: El sprite, sin que se cuele la interrupcion
	ld a,e			;9b91
	sub 010h		;9b92   ; otra vez a la izquierda
	ld e,a			;9b94
	ld b,094h		;9b95   ; dibujo 0x94
	ld a,00ch		;9b97   ; sprite 12
	call sprite_espia		;9b99   ; sprite_espia: El sprite, sin que se cuele la interrupcion
	ld a,d			;9b9c
	add a,010h		;9b9d   ; 16 mas abajo
	ld d,a			;9b9f
	ld b,09ch		;9ba0   ; dibujo 0x9C
	ld a,00dh		;9ba2   ; sprite 13
	call sprite_espia		;9ba4   ; sprite_espia: El sprite, sin que se cuele la interrupcion
	ld a,e			;9ba7
	add a,010h		;9ba8   ; a la derecha
	ld e,a			;9baa
	ld b,0a0h		;9bab   ; dibujo 0xA0
	ld a,00eh		;9bad   ; sprite 14
	call sprite_espia		;9baf   ; sprite_espia: El sprite, sin que se cuele la interrupcion
	ld a,c			;9bb2
	and 0f0h		;9bb3   ; y seis del segundo, por colores
	ld c,a			;9bb5
	ld de,(0c5f4h)		;9bb6   ; 0xC5F4 Y y X de los sprites del espia
	ld hl,09c25h		;9bba   ; colores en 0x9C25
	ld b,0a4h		;9bbd   ; dibujo 0xA4
	ld a,003h		;9bbf   ; sprite 3
	call sprite_colores		;9bc1   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ld a,d			;9bc4
	add a,010h		;9bc5   ; 16 mas abajo
	ld d,a			;9bc7
	ld b,0ach		;9bc8   ; dibujo 0xAC
	ld a,004h		;9bca   ; sprite 4
	call sprite_colores		;9bcc   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ld a,d			;9bcf
	add a,010h		;9bd0   ; 16 mas abajo
	ld d,a			;9bd2
	ld b,0b4h		;9bd3   ; dibujo 0xB4
	ld a,005h		;9bd5   ; sprite 5
	call sprite_colores		;9bd7   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ld hl,09c25h		;9bda   ; t_color_espia: Colores del segundo plano, 48 lineas
	ld a,d			;9bdd
	sub 020h		;9bde   ; arriba otra vez
	ld d,a			;9be0
	ld a,e			;9be1
	add a,010h		;9be2   ; a la derecha
	ld e,a			;9be4
	ld b,0a8h		;9be5   ; dibujo 0xA8
	ld a,006h		;9be7   ; sprite 6
	call sprite_colores		;9be9   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ld a,d			;9bec
	add a,010h		;9bed   ; 16 mas abajo
	ld d,a			;9bef
	ld b,0b0h		;9bf0   ; dibujo 0xB0
	ld a,007h		;9bf2   ; sprite 7
	call sprite_colores		;9bf4   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ld a,d			;9bf7
	add a,010h		;9bf8   ; 16 mas abajo
	ld d,a			;9bfa
	ld b,0b8h		;9bfb   ; dibujo 0xB8
	ld a,008h		;9bfd   ; sprite 8
	call sprite_colores		;9bff   ; sprite_colores: Lo mismo, con 16 colores en HL a los que se suma C
	ret			;9c02
sprite_espia:		; El sprite, sin que se cuele la interrupcion
	di			;9c03
	call sprite_un_color		;9c04   ; sprite_un_color: El sprite A en
	ei			;9c07
	ret			;9c08

; ----------------------------------------------------------------------
; DATOS t_color_objeto: Colores del objeto en cada paso
;   0x9c09..0x9c25  (28 bytes)
DATA_t_color_objeto:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,008h,008h,008h	; 9c09  ................
	defb 008h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h	; 9c19  ............

; ----------------------------------------------------------------------
; DATOS t_color_espia: Colores del segundo plano, 48 lineas
;   0x9c25..0x9c55  (48 bytes)
DATA_t_color_espia:
	defb 00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,009h,009h,009h,009h,00ah,00ah,00ah	; 9c25  ................
	defb 00ah,00ah,00ah,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch	; 9c35  ................
	defb 00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch	; 9c45  ................

; ======================================================================
; CODIGO 0x9c55..0x9daa  (341 bytes)
; ======================================================================


recorta_espia:		; Calcula lo que se ve y monta los 384 bytes de patrones
	ld hl,09dech		;9c55
	ld a,(0c5f3h)		;9c58   ; 0xC5F3 postura del espia (dibujo)
	or a			;9c5b
	jr z,L_9C61		;9c5c
	ld hl,09dbch		;9c5e   ; andando
L_9C61:
	ld (0c77ah),hl		;9c61   ; 0xC77A piezas de la postura
	ld hl,09db2h		;9c64   ; t_sube_espia: Lo que sube o baja cada postura
	add a,l			;9c67   ; HL + A
	ld l,a			;9c68
	jr nc,L_9C6C		;9c69
	inc h			;9c6b   ; con su acarreo
L_9C6C:
	ld a,(0c5f2h)		;9c6c   ; 0xC5F2 Y del espia
	add a,(hl)			;9c6f   ; cada postura sube o baja un poco
	add a,010h		;9c70
	ld hl,(0c5f0h)		;9c72   ; 0xC5F0 X del espia (x 2)
	call a_sprite_espia		;9c75   ; a_sprite_espia: La misma cuenta, otra vez
	ld (0c5f4h),de		;9c78   ; 0xC5F4 Y y X de los sprites del espia
	ld a,c			;9c7c
	ld (0c5f6h),a		;9c7d   ; 0xC5F6 color y bit EC
	ld a,04dh		;9c80   ; la acera
	sub d			;9c82
	cp 030h		;9c83
	jr c,L_9C89		;9c85   ; hasta 48 lineas
	ld a,030h		;9c87   ; se ve entero
L_9C89:
	ld b,a			;9c89
	bit 0,c		;9c8a   ; hay que recortar por los lados?
	ld c,000h		;9c8c
	jr nz,L_9CAD		;9c8e
	ld a,e			;9c90
	sub 039h		;9c91
	cp 06fh		;9c93   ; cabe en la ventana
	jr nc,L_9CAD		;9c95
	ld a,0a8h		;9c97   ; por la derecha
	sub e			;9c99
	ld c,a			;9c9a
	cp 020h		;9c9b
	jr c,L_9CAD		;9c9d
	ld c,020h		;9c9f   ; se ve entero
	ld a,058h		;9ca1   ; por la izquierda
	sub e			;9ca3
	jr z,L_9CAD		;9ca4
	cp 020h		;9ca6
	jr nc,L_9CAD		;9ca8
	or 080h		;9caa   ; bit 7: recorta por la izquierda
	ld c,a			;9cac
L_9CAD:
	ld hl,0c5f9h		;9cad   ; si no ha cambiado, no se rehace
	ld a,(0c77ah)		;9cb0   ; 0xC77A piezas de la postura
	cp (hl)			;9cb3   ; 0xC5F9 postura con que se pinto
	jr nz,L_9CC1		;9cb4
	ld a,(0c5f8h)		;9cb6   ; 0xC5F8 recorte de abajo con que se pinto
	cp b			;9cb9
	jr nz,L_9CC1		;9cba
	ld a,(0c5f7h)		;9cbc   ; 0xC5F7 recorte de los lados con que se pinto
	cp c			;9cbf
	ret z			;9cc0
L_9CC1:
	ld (0c5f7h),bc		;9cc1   ; 0xC5F7 recorte de los lados con que se pinto
	ld a,(0c77ah)		;9cc5   ; 0xC77A piezas de la postura
	ld (hl),a			;9cc8
	ld a,b			;9cc9
	ld (0c77ch),a		;9cca   ; 0xC77C lineas del espia que se ven
	ld e,0ffh		;9ccd   ; mascara llena
	bit 7,c		;9ccf
	jr z,L_9CD4		;9cd1
	inc e			;9cd3
L_9CD4:
	ld b,004h		;9cd4   ; cuatro columnas de mascara
	ld a,c			;9cd6
	and 07fh		;9cd7
	ld hl,0c2fch		;9cd9   ; 0xC2FC X del espia en la ventana
L_9CDC:
	dec b			;9cdc
	inc hl			;9cdd
	ld (hl),e			;9cde
	sub 008h		;9cdf   ; una columna menos
	jr nc,L_9CDC		;9ce1
	add a,008h		;9ce3
	ld de,09daah		;9ce5   ; la columna partida
	add a,e			;9ce8   ; DE + A
	ld e,a			;9ce9
	jr nc,L_9CED		;9cea
	inc d			;9cec   ; con su acarreo
L_9CED:
	ld a,(de)			;9ced
	bit 7,c		;9cee
	jr z,L_9CF3		;9cf0
	cpl			;9cf2   ; por el otro lado, al reves
L_9CF3:
	ld (hl),a			;9cf3
	xor a			;9cf4
	bit 7,c		;9cf5
	jr z,L_9CFA		;9cf7
	dec a			;9cf9
L_9CFA:
	dec b			;9cfa
	jp m,L_9D02		;9cfb
	inc hl			;9cfe
	ld (hl),a			;9cff
	jr L_9CFA		;9d00
L_9D02:
	ld de,0c5fah		;9d02   ; 0xC5FA patrones del espia ya recortados (384 bytes)
	ld hl,0c2fdh		;9d05   ; 0xC2FD mascara de recorte del espia
	exx			;9d08   ; el otro juego: piezas
	ld de,(0c77ah)		;9d09   ; 0xC77A piezas de la postura
	ld c,004h		;9d0d   ; cuatro columnas
L_9D0F:
	exx			;9d0f
	push de			;9d10
	exx			;9d11
	ld a,(0c77ch)		;9d12   ; 0xC77C lineas del espia que se ven
	ld (0c77dh),a		;9d15   ; 0xC77D lineas que quedan
	ld b,003h		;9d18   ; tres pares de piezas: el primer plano
L_9D1A:
	ld a,(de)			;9d1a
	inc de			;9d1b
	call pieza_recortada		;9d1c   ; pieza_recortada: Una pieza de 8 x 8 con su mascara y sus lineas
	ld a,(de)			;9d1f
	inc de			;9d20
	call pieza_recortada		;9d21   ; pieza_recortada: Una pieza de 8 x 8 con su mascara y sus lineas
	exx			;9d24
	ld a,030h		;9d25   ; a la fila de abajo: 64 en total
	add a,e			;9d27   ; DE + A
	ld e,a			;9d28
	jr nc,L_9D2C		;9d29
	inc d			;9d2b   ; con su acarreo
L_9D2C:
	exx			;9d2c
	djnz L_9D1A		;9d2d
	ld a,(0c77ch)		;9d2f   ; 0xC77C lineas del espia que se ven
	ld (0c77dh),a		;9d32   ; 0xC77D lineas que quedan
	ld b,003h		;9d35   ; y el segundo
L_9D37:
	ld a,(de)			;9d37
	inc de			;9d38
	call pieza_recortada		;9d39   ; pieza_recortada: Una pieza de 8 x 8 con su mascara y sus lineas
	ld a,(de)			;9d3c
	inc de			;9d3d
	call pieza_recortada		;9d3e   ; pieza_recortada: Una pieza de 8 x 8 con su mascara y sus lineas
	exx			;9d41
	ld a,030h		;9d42   ; igual
	add a,e			;9d44   ; DE + A
	ld e,a			;9d45
	jr nc,L_9D49		;9d46
	inc d			;9d48   ; con su acarreo
L_9D49:
	exx			;9d49
	djnz L_9D37		;9d4a
	exx			;9d4c
	inc hl			;9d4d
	pop de			;9d4e
	ld a,010h		;9d4f   ; la columna siguiente
	add a,e			;9d51   ; DE + A
	ld e,a			;9d52
	jr nc,L_9D56		;9d53
	inc d			;9d55   ; con su acarreo
L_9D56:
	exx			;9d56
	dec c			;9d57
	jp nz,L_9D0F		;9d58
	ld hl,0c5fah		;9d5b   ; 0xC5FA patrones del espia ya recortados (384 bytes)
	ld de,07c60h		;9d5e   ; patrones 0x8C en adelante
	ld bc,00180h		;9d61   ; 0x0180 bytes
	di			;9d64
	call vram_copia		;9d65   ; vram_copia: BC bytes de HL a la direccion DE de la VRAM
	ei			;9d68
	ret			;9d69
pieza_recortada:		; Una pieza de 8 x 8 con su mascara y sus lineas
	push af			;9d6a
	ld l,008h		;9d6b   ; ocho lineas
	ld a,(0c77dh)		;9d6d   ; 0xC77D lineas que quedan
	sub 008h		;9d70   ; una pieza, 8 lineas
	jr nc,L_9D78		;9d72
	add a,008h		;9d74
	ld l,a			;9d76
	xor a			;9d77
L_9D78:
	ld (0c77dh),a		;9d78   ; 0xC77D lineas que quedan
	ld a,l			;9d7b
	ld (0c77eh),a		;9d7c   ; 0xC77E lineas de la pieza
	pop af			;9d7f
	exx			;9d80
	push hl			;9d81
	ld l,a			;9d82
	ld h,000h		;9d83   ; a 16 bits
	add hl,hl			;9d85   ; x 2
	add hl,hl			;9d86   ; x 4
	add hl,hl			;9d87   ; x 8: bytes por letra
	ld bc,09fc8h		;9d88   ; las piezas del espia
	add hl,bc			;9d8b
	ld b,h			;9d8c
	ld c,l			;9d8d
	pop hl			;9d8e
	push hl			;9d8f
	ld h,(hl)			;9d90
	ld a,(0c77eh)		;9d91   ; 0xC77E lineas de la pieza
	ld l,a			;9d94
	xor a			;9d95
L_9D96:
	push af			;9d96
	cp l			;9d97
	ld a,000h		;9d98   ; de ahi para abajo no se ve
	jr nc,L_9D9E		;9d9a
	ld a,(bc)			;9d9c
	and h			;9d9d   ; recorte de los lados
L_9D9E:
	ld (de),a			;9d9e
	inc bc			;9d9f
	inc de			;9da0
	pop af			;9da1
	inc a			;9da2
	cp 008h		;9da3   ; ocho lineas
	jr nz,L_9D96		;9da5
	pop hl			;9da7
	exx			;9da8
	ret			;9da9

; ----------------------------------------------------------------------
; DATOS t_mascara: Recortes de 0 a 7 puntos
;   0x9daa..0x9db2  (8 bytes)
DATA_t_mascara:
	defb 000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh	; 9daa  ........

; ----------------------------------------------------------------------
; DATOS t_sube_espia: Lo que sube o baja cada postura
;   0x9db2..0x9dbc  (10 bytes)
DATA_t_sube_espia:
	defb 0fah,0fah,0fch,0feh,0fah,0fah,0fah,0fah,0fah,0fah	; 9db2  ..........

; ----------------------------------------------------------------------
; DATOS t_posturas: Las dos posturas del espia, 48 piezas cada una (dos planos
;   de 4 x 6)
;   0x9dbc..0x9e1c  (96 bytes)
DATA_t_posturas:
	defb 000h,000h,00ch,00dh,018h,018h,007h,000h,013h,014h,019h,019h	; 9dbc  ............
	defb 002h,003h,00eh,00fh,001h,001h,008h,009h,015h,016h,000h,000h	; 9dc8  ............
	defb 004h,005h,010h,001h,001h,001h,00ah,00bh,017h,000h,000h,000h	; 9dd4  ............
	defb 006h,000h,011h,012h,012h,012h,000h,000h,000h,000h,000h,000h	; 9de0  ............
	defb 000h,000h,000h,000h,02bh,02bh,01eh,000h,000h,027h,02ch,02ch	; 9dec  ....++...',,
	defb 01ah,01bh,022h,023h,001h,001h,01fh,020h,028h,029h,000h,000h	; 9df8  .."#... ()..
	defb 01ch,01dh,024h,001h,001h,001h,000h,021h,02ah,000h,000h,000h	; 9e04  ..$....!*...
	defb 006h,000h,025h,026h,026h,026h,000h,000h,000h,000h,000h,000h	; 9e10  ..%&&&......

; ======================================================================
; CODIGO 0x9e1c..0x9e68  (76 bytes)
; ======================================================================


a_sprite:		; De X en HL y Y en A a X, Y y bit EC de sprite
	ld d,a			;9e1c
	ld e,020h		;9e1d   ; color con el bit 5: sin choques
	ld bc,0ffe8h		;9e1f   ; 0xFFE8 RG9SAV
	add hl,bc			;9e22   ; el mapa empieza 24 puntos dentro
	jr z,L_9E2D		;9e23
	jr c,L_9E2D		;9e25
	ld e,0a0h		;9e27   ; sobra: EC y 32 puntos mas
	ld bc,00020h		;9e29
	add hl,bc			;9e2c
L_9E2D:
	ld a,h			;9e2d
	or a			;9e2e
	jr z,L_9E33		;9e2f
	ld e,001h		;9e31   ; no se ve
L_9E33:
	ld a,d			;9e33
	sub 033h		;9e34   ; el mapa empieza en la linea 51 menos
	ld h,a			;9e36
	ld c,e			;9e37
	ex de,hl			;9e38
	ret			;9e39
a_sprite_espia:		; La misma cuenta, otra vez
	ld d,a			;9e3a
	ld e,020h		;9e3b
	ld bc,0ffe8h		;9e3d   ; 0xFFE8 RG9SAV
L_9E40:
	add hl,bc			;9e40
	jr z,L_9E4B		;9e41
	jr c,L_9E4B		;9e43
	ld e,0a0h		;9e45   ; fuera por la izquierda: EC y 32 mas
	ld bc,00020h		;9e47
	add hl,bc			;9e4a
L_9E4B:
	ld a,h			;9e4b
	or a			;9e4c
	jr z,L_9E51		;9e4d
	ld e,001h		;9e4f
L_9E51:
	ld a,d			;9e51
	sub 033h		;9e52   ; igual que arriba
	ld h,a			;9e54
	ld c,e			;9e55
	ex de,hl			;9e56
	ret			;9e57
casilla_marcada:		; HL = la casilla marcada, en el mapa de los tuneles
	push de			;9e58
	ld hl,(0c376h)		;9e59   ; 0xC376 casilla marcada en el mapa
	ld de,0c173h		;9e5c   ; 0xC173 origen de la casilla del robot
	or a			;9e5f   ; sin acarreo
	sbc hl,de		;9e60
	ld de,l9e40h		;9e62   ; el mapa empieza en 0x9E40: la primera fila cae encima de este codigo y no se pisa
	add hl,de			;9e65
	pop de			;9e66
	ret			;9e67

; ----------------------------------------------------------------------
; DATOS mapa_tuneles: Los tuneles, 8 filas de 40: bits 0 norte, 1 sur, 2 este,
;   3 oeste
;   0x9e68..0x9fa8  (320 bytes)
DATA_mapa_tuneles:
	defb 002h,000h,006h,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ah,000h,006h,00ch,00ah,000h,006h,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00eh,00ch,00ah,000h	; 9e68  ........................................
	defb 003h,000h,003h,000h,004h,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00dh,00ch,00dh,00ch,00dh,00ch,009h,000h,006h,00ch,00ah,000h,006h,00ch,00ch,00ch,00ch,00ch,00ah,000h,003h,000h,003h,000h	; 9e90  ........................................
	defb 003h,000h,005h,00ch,00eh,00ch,00ch,00ch,00ah,000h,006h,00ch,00ch,00ch,00ah,000h,006h,00ch,008h,000h,004h,00ch,00ch,00ch,009h,000h,003h,000h,007h,00ch,00eh,00ch,00ah,000h,007h,00ch,00bh,000h,003h,000h	; 9eb8  ........................................
	defb 003h,000h,000h,000h,003h,000h,000h,000h,005h,00ch,00dh,00ch,00ch,00ch,00dh,00ch,00dh,00ch,00ch,00ch,00eh,00ch,00ch,00ch,00ch,00ch,00dh,00ch,009h,000h,003h,000h,003h,000h,007h,00ch,009h,000h,007h,008h	; 9ee0  ........................................
	defb 007h,00ch,00ch,00ch,00bh,000h,006h,00ch,00ch,00ch,00ah,000h,006h,00ch,00ch,00ch,00ah,000h,000h,000h,003h,000h,006h,00ch,00ch,00ch,00ch,00ch,00ch,00ch,009h,000h,003h,000h,003h,000h,006h,00ch,009h,000h	; 9f08  ........................................
	defb 003h,000h,006h,00ch,00fh,00ch,00fh,00ch,00ch,00ch,00dh,00ch,00fh,00ch,00ch,00ch,00fh,00ch,00ch,00ch,00bh,000h,003h,000h,006h,00ch,00eh,00ch,00ch,00ch,008h,000h,003h,000h,003h,000h,003h,000h,002h,000h	; 9f30  ........................................
	defb 003h,000h,005h,00ch,00bh,000h,005h,00ch,00ch,00ch,008h,000h,005h,00ch,00ah,000h,005h,00ch,00ch,00ch,009h,000h,003h,000h,005h,00ch,00dh,00ch,00ch,00ch,00ch,00ch,009h,000h,003h,000h,003h,000h,003h,000h	; 9f58  ........................................
	defb 005h,00ch,00ch,00ch,00dh,00ch,00ch,00ch,00ch,00ch,00ch,00ch,008h,000h,005h,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00dh,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00dh,00ch,00dh,00ch,009h,000h	; 9f80  ........................................

; ----------------------------------------------------------------------
; DATOS sobra_9FA8: 32 bytes detras del mapa: la primera casilla detras de la
;   fila 8
;   0x9fa8..0x9fc8  (32 bytes)
DATA_sobra_9FA8:
	defb 0ffh,002h,004h,008h,0e0h,0e7h,0e7h,0e7h,0ffh,0ffh,0ffh,0ffh,0f0h,0f0h,0f0h,0f0h	; 9fa8  ................
	defb 001h,002h,004h,008h,004h,008h,0ffh,0ffh,0ffh,0ffh,0ffh,007h,007h,0e7h,0e7h,0e7h	; 9fb8  ................

; ----------------------------------------------------------------------
; DATOS t_piezas_espia: 45 piezas de 8 x 8 del espia y sus objetos
;   0x9fc8..0xa130  (360 bytes)
DATA_t_piezas_espia:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9fc8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9fd0  ........
	defb 00fh,01fh,01fh,01fh,01fh,01fh,000h,08fh	; 9fd8  ........
	defb 070h,07fh,05fh,056h,04ch,020h,020h,021h	; 9fe0  p._VL  !
	defb 0f8h,0fch,0fch,0fch,0fch,0fch,07ch,0ffh	; 9fe8  ......|.
	defb 03ch,0fch,0f4h,0b4h,0e4h,08ch,088h,088h	; 9ff0  <.......
	defb 000h,000h,000h,000h,000h,000h,000h,080h	; 9ff8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,003h	; a000  ........
	defb 010h,020h,020h,020h,020h,020h,03fh,070h	; a008  .     ?p
	defb 00fh,000h,020h,029h,033h,01fh,01fh,01eh	; a010  .. )3...
	defb 000h,000h,000h,000h,000h,000h,080h,000h	; a018  ........
	defb 0c0h,000h,008h,048h,018h,070h,070h,070h	; a020  ...H.ppp
	defb 000h,000h,000h,000h,000h,000h,001h,003h	; a028  ........
	defb 003h,007h,007h,007h,007h,007h,007h,007h	; a030  ........
	defb 010h,008h,004h,003h,031h,07bh,0fah,0fch	; a038  ....1{..
	defb 0fch,0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh	; a040  ........
	defb 010h,030h,060h,0f8h,0bfh,0dfh,0ffh,0ffh	; a048  .0`.....
	defb 000h,000h,000h,000h,000h,0c0h,0e0h,0e0h	; a050  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a058  ........
	defb 000h,000h,000h,000h,001h,003h,006h,004h	; a060  ........
	defb 00ch,008h,008h,008h,008h,008h,008h,008h	; a068  ........
	defb 00fh,007h,00bh,01ch,0eeh,08ch,005h,003h	; a070  ........
	defb 003h,001h,001h,000h,000h,000h,000h,000h	; a078  ........
	defb 0e0h,0c0h,080h,040h,040h,020h,020h,000h	; a080  ...@@  .
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; a088  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; a090  ........
	defb 007h,00fh,00fh,00fh,00fh,00fh,000h,087h	; a098  ........
	defb 020h,03fh,03fh,037h,02dh,021h,021h,023h	; a0a0   ??7-!!#
	defb 0f8h,0fch,0fch,0fch,0fch,0fch,0fch,0ffh	; a0a8  ........
	defb 07ch,0fch,0ech,06ch,0cch,01ch,01ch,018h	; a0b0  |..l....
	defb 000h,000h,000h,000h,000h,000h,000h,001h	; a0b8  ........
	defb 008h,010h,010h,010h,010h,010h,01fh,078h	; a0c0  .......x
	defb 01fh,000h,000h,008h,012h,01eh,01eh,01ch	; a0c8  ........
	defb 080h,000h,010h,090h,030h,0e0h,0e0h,0e0h	; a0d0  ....0...
	defb 010h,008h,004h,007h,003h,01bh,03bh,07dh	; a0d8  .......}
	defb 07dh,0fdh,0fdh,0fdh,0ffh,0ffh,0ffh,0ffh	; a0e0  }.......
	defb 038h,07ch,0fch,0bch,03fh,09fh,0dfh,0ffh	; a0e8  8|..?...
	defb 000h,000h,000h,000h,000h,080h,0c0h,0c0h	; a0f0  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; a0f8  ........
	defb 000h,001h,001h,001h,001h,001h,001h,001h	; a100  ........
	defb 00fh,007h,003h,008h,03ch,064h,0c4h,082h	; a108  ....<d..
	defb 082h,002h,002h,002h,000h,000h,000h,000h	; a110  ........
	defb 0c0h,080h,000h,040h,0c0h,060h,020h,000h	; a118  ...@.` .
	defb 001h,001h,001h,001h,001h,001h,001h,001h	; a120  ........
	defb 002h,002h,002h,002h,002h,002h,002h,002h	; a128  ........

; ======================================================================
; CODIGO 0xa130..0xa1db  (171 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- La ventana del robot ---
; ----------------------------------------------------------------------
pinta_panel:		; El panel entero y las cuatro flechas
	ld a,0ffh		;a130   ; ningun dibujo en 0xD000
	ld (0c78fh),a		;a132   ; 0xC78F dibujo descomprimido
	ld a,00dh		;a135   ; el panel
	call saca_dibujo		;a137   ; saca_dibujo: El dibujo A
	ld a,0ffh		;a13a
	ld (0c5cdh),a		;a13c   ; 0xC5CD flecha encendida
	ld a,(0c2edh)		;a13f   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	push af			;a142
	ld a,004h		;a143   ; las cuatro, para que queden apagadas
L_A145:
	push af			;a145
	dec a			;a146
	ld (0c2edh),a		;a147   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	di			;a14a
	call pinta_flecha		;a14b   ; pinta_flecha: Enciende la flecha del rumbo y apaga la de antes
	ei			;a14e
	pop af			;a14f
	dec a			;a150
	jr nz,L_A145		;a151
	pop af			;a153
	ld (0c2edh),a		;a154   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	di			;a157
	call pinta_flecha		;a158   ; pinta_flecha: Enciende la flecha del rumbo y apaga la de antes
	ei			;a15b
	ld a,0ffh		;a15c   ; que se vuelva a pintar todo
	ld (0c797h),a		;a15e   ; 0xC797 piloto pintado
	ld (0c798h),a		;a161   ; 0xC798 casillas pintadas en la barra
	ld (0c5cdh),a		;a164   ; 0xC5CD flecha encendida
	jp deja_vista		;a167   ; deja_vista: Decorado del sitio y fase del panel
pon_mira:		; El panel de la prueba del laser
	ld de,00000h		;a16a   ; color 0, verde 0
	xor a			;a16d
	call paleta		;a16e   ; paleta: El color D
	xor a			;a171
	ld (0c375h),a		;a172   ; 0xC375 0xFF: falta pintar la mira
	inc a			;a175   ; el sonido del panel, callado
	ld (0c2ech),a		;a176   ; 0xC2EC sonido del panel: 0 y 1 suenan
	ld a,00eh		;a179
	jp saca_dibujo		;a17b   ; saca_dibujo: El dibujo A
pinta_choque:		; Los fotogramas de llegar a una pared
	call pon_choque		;a17e   ; pon_choque: Los fotogramas de la pared, dibujo 1
	ld a,(0c326h)		;a181   ; 0xC326 fotograma del choque con la pared
	ld hl,0a1e3h		;a184
	jr copia_fotograma		;a187   ; copia_fotograma: 80 x 56 puntos a la ventana
pinta_tunel:		; El fotograma del tunel
	call pon_tunel		;a189   ; pon_tunel: Los del tunel, dibujo 0
	ld a,(0c325h)		;a18c   ; 0xC325 fotograma del tunel
	and 003h		;a18f   ; cuatro, en rueda
	ld hl,0a1dbh		;a191   ; t_fotogramas: Los cuatro del tunel y, desde el segundo, los de llegar a la pared
copia_fotograma:		; 80 x 56 puntos a la ventana
	add a,a			;a194
	add a,l			;a195   ; HL + A
	ld l,a			;a196
	jr nc,L_A19A		;a197
	inc h			;a199   ; con su acarreo
L_A19A:
	ld e,(hl)			;a19a   ; DE = la palabra
	inc hl			;a19b
	ld d,(hl)			;a19c
	push de			;a19d
	ld a,(0c001h)		;a19e   ; 0xC001 ranura de la RAM en la pagina 1
	ld h,040h		;a1a1   ; pagina 1
	call 00024h		;a1a3   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	pop de			;a1a6
	ld hl,00b2ch		;a1a7   ; donde esta la ventana
	ld c,078h		;a1aa   ; 160 bytes por linea en la RAM de la pagina 1
	bit 7,d		;a1ac   ; en la RAM de la pagina 1?
	jr z,L_A1B2		;a1ae
	ld c,058h		;a1b0   ; y 128 en la de 0xD000
L_A1B2:
	ld a,038h		;a1b2   ; 56 lineas
L_A1B4:
	ex af,af'			;a1b4
	di			;a1b5
	call vram_escribe		;a1b6   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld b,028h		;a1b9   ; 40 bytes
L_A1BB:
	ld a,(de)			;a1bb
	inc de			;a1bc
	call 0f300h		;a1bd   ; OUT (datos del VDP), A
	djnz L_A1BB		;a1c0
	ei			;a1c2
	ex de,hl			;a1c3
	add hl,bc			;a1c4
	ex de,hl			;a1c5
	ld a,080h		;a1c6   ; 128 bytes: la linea de abajo
	add a,l			;a1c8
	ld l,a			;a1c9
	jr nc,L_A1CD		;a1ca
	inc h			;a1cc   ; con su acarreo
L_A1CD:
	ex af,af'			;a1cd   ; la cuenta de lineas
	dec a			;a1ce
	jr nz,L_A1B4		;a1cf   ; otra
	ld a,(0c000h)		;a1d1   ; 0xC000 ranura del cartucho en la pagina 1
	ld h,040h		;a1d4   ; pagina 1
	call 00024h		;a1d6   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;a1d9
	ret			;a1da

; ----------------------------------------------------------------------
; DATOS t_fotogramas: Los cuatro del tunel y, desde el segundo, los de llegar
;   a la pared
;   0xa1db..0xa1ed  (18 bytes)
DATA_t_fotogramas:
	defw 04000h,0d000h,0d028h,0d050h	; a1db
	defw 04000h,0d000h,0d028h,0d050h,04050h	; a1e3

; ======================================================================
; CODIGO 0xa1ed..0xa3b2  (453 bytes)
; ======================================================================


pinta_vista:		; Lo que se ve por la ventana: la calle, o el cruce
	ld a,(0c37eh)		;a1ed   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 006h		;a1f0   ; con el documento, nada
	ret z			;a1f2
	ld a,(0c329h)		;a1f3   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	cp 006h		;a1f6   ; 6: bajo tierra
	jr nz,L_A233		;a1f8
	call casilla_marcada		;a1fa   ; casilla_marcada: HL = la casilla marcada, en el mapa de los tuneles
	ld e,(hl)			;a1fd   ; que tuneles salen de la casilla
	ld d,000h		;a1fe
	ld a,(0c32ch)		;a200   ; 0xC32C angulo de la vista en el cruce
	ld b,a			;a203
	ld h,004h		;a204   ; mirando al este
	sub 01eh		;a206   ; de 30 a 50
	cp 015h		;a208
	jr c,L_A229		;a20a
	ld h,002h		;a20c   ; al sur
	ld a,b			;a20e
	sub 046h		;a20f   ; de 70 a 90
	cp 015h		;a211
	jr c,L_A229		;a213
	ld h,008h		;a215   ; al oeste
	ld a,b			;a217
	sub 06eh		;a218   ; de 110 a 130
	cp 015h		;a21a
	jr c,L_A229		;a21c
	ld h,001h		;a21e   ; al norte
	ld a,b			;a220
	cp 096h		;a221   ; a partir de 150
	jr nc,L_A229		;a223
	cp 00bh		;a225   ; y hasta 10
	jr nc,L_A22F		;a227
L_A229:
	ld a,e			;a229
	and h			;a22a   ; sale tunel por ahi?
	jr nz,L_A22F		;a22b   ; no hay tunel: pared
	ld d,080h		;a22d   ; cerrada
L_A22F:
	ld a,d			;a22f
	ld (0c77fh),a		;a230   ; 0xC77F 0x80: la boca del cruce esta cerrada
L_A233:
	call pon_decorado		;a233   ; el decorado del sitio
	ld de,0d000h		;a236   ; y su dibujo en 0xD000
	ld a,(0c32ah)		;a239   ; 4 bytes por paso de camara
	add a,a			;a23c
	add a,a			;a23d
	add a,e			;a23e   ; DE + A
	ld e,a			;a23f
	jr nc,L_A243		;a240
	inc d			;a242   ; con su acarreo
L_A243:
	ld hl,00b2ch		;a243   ; la ventana
	ld a,(0c324h)		;a246   ; 0xC324 columnas de la ventana que tapa el borde
	or a			;a249
	jp p,L_A24E		;a24a
	xor a			;a24d
L_A24E:
	add a,a			;a24e   ; 4 bytes por columna tapada
	add a,a			;a24f
	ld c,a			;a250
	ld a,028h		;a251   ; 40 bytes de ancho
	sub c			;a253
	ld b,a			;a254
	ld a,c			;a255
	or a			;a256
	jr z,L_A292		;a257
	push de			;a259   ; la puerta azul de MAGMA LTD, que tapa la ventana
	push hl			;a25a
	ld a,007h		;a25b   ; el banco 0x7
	ld (06000h),a		;a25d   ; mapper: ventana 0x4000
	ld de,05f0eh		;a260   ; en el banco 7
	ld a,b			;a263
	add a,e			;a264   ; DE + A
	ld e,a			;a265
	jr nc,L_A269		;a266
	inc d			;a268   ; con su acarreo
L_A269:
	ld a,038h		;a269   ; 56 lineas
L_A26B:
	ex af,af'			;a26b
	push bc			;a26c
	di			;a26d
	call vram_escribe		;a26e   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld b,c			;a271
L_A272:
	ld a,(de)			;a272
	inc de			;a273
	call 0f300h		;a274   ; OUT (datos del VDP), A
	djnz L_A272		;a277
	ei			;a279
	pop bc			;a27a
	ld a,b			;a27b
	add a,e			;a27c   ; DE + A
	ld e,a			;a27d
	jr nc,L_A281		;a27e
	inc d			;a280   ; con su acarreo
L_A281:
	ld a,080h		;a281   ; 128 bytes: la linea de abajo
	add a,l			;a283
	ld l,a			;a284
	jr nc,L_A288		;a285
	inc h			;a287   ; con su acarreo
L_A288:
	ex af,af'			;a288   ; la cuenta de lineas
	dec a			;a289
	jr nz,L_A26B		;a28a   ; otra
	xor a			;a28c   ; el banco 0
	ld (06000h),a		;a28d   ; mapper: vuelve el codigo a 0x4000
	pop hl			;a290
	pop de			;a291
L_A292:
	push bc			;a292   ; y la de la calle
	ld b,000h		;a293
	add hl,bc			;a295
	ex de,hl			;a296
	add hl,bc			;a297
	ex de,hl			;a298
	pop bc			;a299
	ld a,(0c2f3h)		;a29a   ; 0xC2F3 0x80: es de noche en el sitio
	or a			;a29d
	jp p,vista_de_dia		;a29e   ; vista_de_dia: La calle tal cual
	ld a,b			;a2a1   ; no queda sitio
	or a			;a2a2
	ret z			;a2a3   ; 0: nada que hacer
	ld a,(0c2f4h)		;a2a4   ; de noche hace falta la camara infrarroja
	or a			;a2a7
	jp m,vista_infrarroja		;a2a8   ; vista_infrarroja: La calle con los colores cambiados
	ld (0c78ch),a		;a2ab   ; 0xC78C camara con que se pinto
	dec de			;a2ae
	ld (0c781h),de		;a2af   ; 0xC781 lo ultimo que se pinto en la ventana
	ld c,038h		;a2b3   ; 56 lineas
L_A2B5:
	di			;a2b5
	call vram_escribe		;a2b6   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld e,b			;a2b9
L_A2BA:
	xor a			;a2ba   ; de noche, negro
	call 0f300h		;a2bb   ; OUT (datos del VDP), A
	dec e			;a2be
	jr nz,L_A2BA		;a2bf
	ei			;a2c1
	ld a,080h		;a2c2   ; 128 bytes: la linea de abajo
	add a,l			;a2c4
	ld l,a			;a2c5
	jr nc,L_A2C9		;a2c6
	inc h			;a2c8   ; con su acarreo
L_A2C9:
	dec c			;a2c9
	jr nz,L_A2B5		;a2ca
	ret			;a2cc
vista_infrarroja:		; La calle con los colores cambiados
	push hl			;a2cd
	ld a,(0c329h)		;a2ce   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	add a,a			;a2d1   ; los dos colores del sitio
	ld hl,0a3b2h		;a2d2   ; t_infrarrojo: Los dos colores que resalta la camara en cada sitio
	add a,l			;a2d5   ; HL + A
	ld l,a			;a2d6
	jr nc,L_A2DA		;a2d7
	inc h			;a2d9   ; con su acarreo
L_A2DA:
	ld (0c783h),hl		;a2da   ; 0xC783 los dos colores que resalta la camara infrarroja
	ld a,(0c2f4h)		;a2dd   ; 0xC2F4 0x80: camara infrarroja puesta
	ld hl,0c78ch		;a2e0   ; 0xC78C camara con que se pinto
	cp (hl)			;a2e3   ; 0xC78C camara con que se pinto
	jr nz,L_A312		;a2e4
	ld hl,(0c781h)		;a2e6   ; 0xC781 lo ultimo que se pinto en la ventana
	or a			;a2e9   ; sin acarreo
	sbc hl,de		;a2ea
	pop hl			;a2ec
	ret z			;a2ed
	ld (0c781h),de		;a2ee   ; corre el dibujo que ya esta y pinta solo la columna nueva
	jr nc,L_A308		;a2f2
	inc c			;a2f4
	dec c			;a2f5
	ret nz			;a2f6
	push de			;a2f7
	call corre_izquierda		;a2f8   ; corre_izquierda: La ventana, 8 puntos a la izquierda
	pop de			;a2fb
	ld a,024h		;a2fc   ; la ultima columna
	add a,e			;a2fe   ; DE + A
	ld e,a			;a2ff
	jr nc,L_A303		;a300
	inc d			;a302   ; con su acarreo
L_A303:
	ld hl,00b50h		;a303   ; la derecha de la ventana
	jr infrarroja_columna		;a306   ; infrarroja_columna: Una columna de 8 puntos
L_A308:
	push de			;a308
	call corre_derecha		;a309   ; corre_derecha: Y a la derecha
	pop de			;a30c
	ld hl,00b2ch		;a30d   ; la izquierda
	jr infrarroja_columna		;a310   ; infrarroja_columna: Una columna de 8 puntos
L_A312:
	ld (hl),a			;a312
	ld (0c781h),de		;a313   ; 0xC781 lo ultimo que se pinto en la ventana
	pop hl			;a317
	srl b		;a318
	srl b		;a31a
infrarroja_entera:		; Todas las columnas
	push bc			;a31c
	push de			;a31d
	push hl			;a31e
	call infrarroja_columna		;a31f   ; infrarroja_columna: Una columna de 8 puntos
	pop hl			;a322
	pop de			;a323
	ld bc,00004h		;a324
	add hl,bc			;a327
	ex de,hl			;a328
	add hl,bc			;a329
	ex de,hl			;a32a
	pop bc			;a32b
	djnz infrarroja_entera		;a32c   ; infrarroja_entera: Todas las columnas
	ret			;a32e
infrarroja_columna:		; Una columna de 8 puntos
	ld a,038h		;a32f   ; 56 lineas
L_A331:
	ex af,af'			;a331
	push de			;a332
	push hl			;a333
	ld hl,(0c783h)		;a334   ; 0xC783 los dos colores que resalta la camara infrarroja
	ld bc,0c787h		;a337   ; 0xC787 4 bytes de paso
	ld a,(de)			;a33a   ; cuatro bytes a la vez
	inc de			;a33b
	call cambia_dos_puntos		;a33c   ; cambia_dos_puntos: Los dos puntos de A
	ld (bc),a			;a33f
	inc bc			;a340
	ld a,(de)			;a341
	inc de			;a342
	call cambia_dos_puntos		;a343   ; cambia_dos_puntos: Los dos puntos de A
	ld (bc),a			;a346
	inc bc			;a347
	ld a,(de)			;a348
	inc de			;a349
	call cambia_dos_puntos		;a34a   ; cambia_dos_puntos: Los dos puntos de A
	ld (bc),a			;a34d
	inc bc			;a34e
	ld a,(de)			;a34f
	inc de			;a350
	call cambia_dos_puntos		;a351   ; cambia_dos_puntos: Los dos puntos de A
	ld (bc),a			;a354
	inc bc			;a355
	pop hl			;a356
	di			;a357
	call vram_escribe		;a358   ; y a la VRAM
	ld de,0c787h		;a35b   ; 0xC787 4 bytes de paso
	ld a,(de)			;a35e
	inc de			;a35f
	call 0f300h		;a360   ; OUT (datos del VDP), A
	ld a,(de)			;a363
	inc de			;a364
	call 0f300h		;a365   ; OUT (datos del VDP), A
	ld a,(de)			;a368
	inc de			;a369
	call 0f300h		;a36a   ; OUT (datos del VDP), A
	ld a,(de)			;a36d
	inc de			;a36e
	call 0f300h		;a36f   ; OUT (datos del VDP), A
	ei			;a372
	pop de			;a373
	ld a,080h		;a374   ; 128 bytes: la linea de abajo
	add a,l			;a376
	ld l,a			;a377
	jr nc,L_A37B		;a378
	inc h			;a37a   ; con su acarreo
L_A37B:
	ld a,080h		;a37b
	add a,e			;a37d   ; DE + A
	ld e,a			;a37e
	jr nc,L_A382		;a37f
	inc d			;a381   ; con su acarreo
L_A382:
	ex af,af'			;a382
	dec a			;a383
	jp nz,L_A331		;a384
	ret			;a387
cambia_dos_puntos:		; Los dos puntos de A
	push bc			;a388
	push af			;a389
	rrca			;a38a   ; el nibble alto
	rrca			;a38b
	rrca			;a38c
	rrca			;a38d
	call cambia_punto		;a38e   ; cambia_punto: El color 1 del sitio pasa a 0x0A, el 2 a 8, el resto a 2 y el 0 se que
	ld a,c			;a391
	rrca			;a392
	rrca			;a393
	rrca			;a394
	rrca			;a395
	ld b,a			;a396
	pop af			;a397
	call cambia_punto		;a398   ; cambia_punto: El color 1 del sitio pasa a 0x0A, el 2 a 8, el resto a 2 y el 0 se que
	ld a,c			;a39b
	or b			;a39c
	pop bc			;a39d
	ret			;a39e
cambia_punto:		; El color 1 del sitio pasa a 0x0A, el 2 a 8, el resto a 2 y el 0 se queda
	and 00fh		;a39f   ; un punto
	ld c,00ah		;a3a1   ; el primero, rosa
	cp (hl)			;a3a3
	ret z			;a3a4
	ld c,008h		;a3a5   ; el segundo, naranja
	inc hl			;a3a7
	cp (hl)			;a3a8
	dec hl			;a3a9
	ret z			;a3aa
	ld c,002h		;a3ab   ; los demas, rojo
	or a			;a3ad
	ret nz			;a3ae
	ld c,000h		;a3af   ; el negro
	ret			;a3b1

; ----------------------------------------------------------------------
; DATOS t_infrarrojo: Los dos colores que resalta la camara en cada sitio
;   0xa3b2..0xa3ca  (24 bytes)
DATA_t_infrarrojo:
	defb 00eh,005h	; a3b2
	defb 00ch,006h	; a3b4
	defb 00fh,00eh	; a3b6
	defb 00ch,007h	; a3b8
	defb 003h,00ch	; a3ba
	defb 00ah,005h	; a3bc
	defb 00ch,009h	; a3be
	defb 00ch,00fh	; a3c0
	defb 006h,003h	; a3c2
	defb 001h,00ch	; a3c4
	defb 00bh,00ch	; a3c6
	defb 003h,00ch	; a3c8

; ======================================================================
; CODIGO 0xa3ca..0xa6de  (788 bytes)
; ======================================================================


vista_de_dia:		; La calle tal cual
	ld a,(0c329h)		;a3ca   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	cp 006h		;a3cd
	jp z,vista_del_cruce		;a3cf   ; vista_del_cruce: La vuelta entera del cruce, 160 columnas
	push hl			;a3d2
	ld hl,(0c781h)		;a3d3   ; 0xC781 lo ultimo que se pinto en la ventana
	ld a,h			;a3d6
	inc a			;a3d7
	jr z,de_dia_entera		;a3d8   ; de_dia_entera: Todas las columnas
	or a			;a3da   ; sin acarreo
	sbc hl,de		;a3db
	pop hl			;a3dd
	ret z			;a3de   ; no se ha movido
	ld (0c781h),de		;a3df   ; 0xC781 lo ultimo que se pinto en la ventana
	jr nc,L_A3FC		;a3e3
	inc c			;a3e5
	dec c			;a3e6
	ret nz			;a3e7
	ld a,b			;a3e8
	or a			;a3e9
	ret z			;a3ea   ; 0: nada que hacer
	push de			;a3eb   ; corre la ventana y pinta la columna nueva
	call corre_izquierda		;a3ec   ; corre_izquierda: La ventana, 8 puntos a la izquierda
	pop de			;a3ef
	ld a,024h		;a3f0   ; la ultima columna
	add a,e			;a3f2   ; DE + A
	ld e,a			;a3f3
	jr nc,L_A3F7		;a3f4
	inc d			;a3f6   ; con su acarreo
L_A3F7:
	ld hl,00b50h		;a3f7
	jr columna_de_dia		;a3fa   ; columna_de_dia: Una columna de 8 puntos por 56 lineas
L_A3FC:
	push hl			;a3fc
	ld a,(0c324h)		;a3fd   ; 0xC324 columnas de la ventana que tapa el borde
	ld hl,0c78bh		;a400   ; 0xC78B borde con que se pinto
	cp (hl)			;a403   ; 0xC78B borde con que se pinto
	jr nz,L_A418		;a404
	inc c			;a406
	dec c			;a407
	jr nz,L_A418		;a408
	pop hl			;a40a
	ld a,b			;a40b
	or a			;a40c
	ret z			;a40d   ; 0: nada que hacer
	push de			;a40e
	call corre_derecha		;a40f   ; corre_derecha: Y a la derecha
	pop de			;a412
	ld hl,00b2ch		;a413
	jr columna_de_dia		;a416   ; columna_de_dia: Una columna de 8 puntos por 56 lineas
L_A418:
	ld (hl),a			;a418
	pop hl			;a419
	ld a,b			;a41a
	or a			;a41b
	ret z			;a41c   ; 0: nada que hacer
	jr columna_de_dia		;a41d   ; columna_de_dia: Una columna de 8 puntos por 56 lineas
de_dia_entera:		; Todas las columnas
	ld (0c781h),de		;a41f   ; 0xC781 lo ultimo que se pinto en la ventana
	pop hl			;a423
	srl b		;a424
	srl b		;a426
	ret z			;a428
L_A429:
	push bc			;a429
	push de			;a42a
	push hl			;a42b
	call columna_de_dia		;a42c   ; columna_de_dia: Una columna de 8 puntos por 56 lineas
	pop hl			;a42f
	pop de			;a430
	ld bc,00004h		;a431
	add hl,bc			;a434
	ex de,hl			;a435
	add hl,bc			;a436
	ex de,hl			;a437
	pop bc			;a438
	djnz L_A429		;a439
	ret			;a43b
columna_de_dia:		; Una columna de 8 puntos por 56 lineas
	ld b,038h		;a43c   ; 56 lineas
L_A43E:
	di			;a43e
	call vram_escribe		;a43f   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld a,(de)			;a442
	inc de			;a443
	call 0f300h		;a444   ; OUT (datos del VDP), A
	ld a,(de)			;a447
	inc de			;a448
	call 0f300h		;a449   ; OUT (datos del VDP), A
	ld a,(de)			;a44c
	inc de			;a44d
	call 0f300h		;a44e   ; OUT (datos del VDP), A
	ld a,(de)			;a451
	inc de			;a452
	call 0f300h		;a453   ; OUT (datos del VDP), A
	ei			;a456
	ld a,080h		;a457   ; 128 bytes: la linea de abajo
	add a,l			;a459
	ld l,a			;a45a
	jr nc,L_A45E		;a45b
	inc h			;a45d   ; con su acarreo
L_A45E:
	ld a,07ch		;a45e   ; 128 menos los cuatro ya leidos
	add a,e			;a460   ; DE + A
	ld e,a			;a461
	jr nc,L_A465		;a462
	inc d			;a464   ; con su acarreo
L_A465:
	djnz L_A43E		;a465
	ret			;a467
vista_del_cruce:		; La vuelta entera del cruce, 160 columnas
	ld a,b			;a468
	or a			;a469
	ret z			;a46a   ; 0: nada que hacer
	push hl			;a46b
	push bc			;a46c
	ld a,(0c001h)		;a46d   ; 0xC001 ranura de la RAM en la pagina 1
	ld h,040h		;a470   ; pagina 1
	call 00024h		;a472   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;a475
	pop bc			;a476
	srl c		;a477
	srl c		;a479
	ld hl,0c782h		;a47b   ; 0xC782 su byte alto
	ld a,(hl)			;a47e   ; 0xC782 su byte alto
	or a			;a47f   ; hay que pintarla entera
	jr nz,L_A4EF		;a480
	dec hl			;a482
	ld a,(0c32ch)		;a483   ; 0xC32C angulo de la vista en el cruce
	add a,c			;a486
	push af			;a487
	and (hl)			;a488   ; 0xC781 lo ultimo que se pinto en la ventana
	jr nz,L_A49F		;a489
	pop af			;a48b
	push af			;a48c
	add a,(hl)			;a48d   ; 0xC781 lo ultimo que se pinto en la ventana
	cp 09fh		;a48e   ; al pasar por el principio
	jr nz,L_A49F		;a490
	pop af			;a492
	cp (hl)			;a493   ; 0xC781 lo ultimo que se pinto en la ventana
	pop hl			;a494
	jp z,L_A515		;a495
	ld (0c781h),a		;a498   ; 0xC781 lo ultimo que se pinto en la ventana
	jr nc,L_A4C1		;a49b
	jr L_A4AA		;a49d
L_A49F:
	pop af			;a49f
	cp (hl)			;a4a0
	pop hl			;a4a1
	jp z,L_A515		;a4a2
	ld (0c781h),a		;a4a5   ; 0xC781 lo ultimo que se pinto en la ventana
	jr c,L_A4C1		;a4a8
L_A4AA:
	inc c			;a4aa
	dec c			;a4ab
	jr nz,L_A515		;a4ac
	call corre_izquierda		;a4ae   ; corre_izquierda: La ventana, 8 puntos a la izquierda
	ld a,(0c32ch)		;a4b1   ; 0xC32C angulo de la vista en el cruce
	add a,009h		;a4b4   ; la columna 10 de las 20
	call columna_del_cruce		;a4b6   ; columna_del_cruce: DE = la columna A, en la RAM de la pagina 1
	ld hl,00b50h		;a4b9
	call copia_columna		;a4bc   ; copia_columna: Una columna de 8 puntos, con 160 bytes por linea
	jr L_A515		;a4bf
L_A4C1:
	push hl			;a4c1
	ld a,(0c324h)		;a4c2   ; 0xC324 columnas de la ventana que tapa el borde
	ld hl,0c78bh		;a4c5   ; 0xC78B borde con que se pinto
	cp (hl)			;a4c8   ; 0xC78B borde con que se pinto
	jr nz,L_A4E1		;a4c9
	inc c			;a4cb
	dec c			;a4cc
	jr nz,L_A4E1		;a4cd
	pop hl			;a4cf
	call corre_derecha		;a4d0   ; corre_derecha: Y a la derecha
	ld a,(0c32ch)		;a4d3   ; 0xC32C angulo de la vista en el cruce
	call columna_del_cruce		;a4d6   ; columna_del_cruce: DE = la columna A, en la RAM de la pagina 1
	ld hl,00b2ch		;a4d9
	call copia_columna		;a4dc   ; copia_columna: Una columna de 8 puntos, con 160 bytes por linea
	jr L_A515		;a4df
L_A4E1:
	ld (hl),a			;a4e1
	ld a,(0c32ch)		;a4e2   ; 0xC32C angulo de la vista en el cruce
	add a,c			;a4e5
	call columna_del_cruce		;a4e6   ; columna_del_cruce: DE = la columna A, en la RAM de la pagina 1
	pop hl			;a4e9
	call copia_columna		;a4ea   ; copia_columna: Una columna de 8 puntos, con 160 bytes por linea
	jr L_A515		;a4ed
L_A4EF:
	push bc			;a4ef
	ld (hl),000h		;a4f0
	call repon_pagina_1		;a4f2   ; repon_pagina_1: Si la pagina 1 de la RAM se habia usado, saca otra vez el cruce
	pop bc			;a4f5
	pop hl			;a4f6
	ld a,(0c32ch)		;a4f7   ; 0xC32C angulo de la vista en el cruce
	add a,c			;a4fa
	ld (0c781h),a		;a4fb   ; 0xC781 lo ultimo que se pinto en la ventana
	ld c,a			;a4fe
	srl b		;a4ff
	srl b		;a501
L_A503:
	push bc			;a503
	push hl			;a504
	ld a,c			;a505
	call columna_del_cruce		;a506   ; columna_del_cruce: DE = la columna A, en la RAM de la pagina 1
	call copia_columna		;a509   ; copia_columna: Una columna de 8 puntos, con 160 bytes por linea
	pop hl			;a50c
	pop bc			;a50d
	inc hl			;a50e
	inc hl			;a50f
	inc hl			;a510
	inc hl			;a511
	inc c			;a512
	djnz L_A503		;a513
L_A515:
	ld a,(0c000h)		;a515   ; 0xC000 ranura del cartucho en la pagina 1
	ld h,040h		;a518   ; pagina 1
	call 00024h		;a51a   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;a51d
	ret			;a51e
columna_del_cruce:		; DE = la columna A, en la RAM de la pagina 1
	sub 028h		;a51f   ; de 40 en 40: las cuatro bocas son la misma
	jr nc,columna_del_cruce		;a521   ; columna_del_cruce: DE = la columna A, en la RAM de la pagina 1
	add a,028h		;a523
	ld d,a			;a525
	ld a,(0c77fh)		;a526   ; 0xC77F 0x80: la boca del cruce esta cerrada
	or a			;a529
	ld a,d			;a52a
	jp p,L_A53A		;a52b
	cp 00bh		;a52e   ; si esta cerrada, la pared
	jr nc,L_A534		;a530
	add a,014h		;a532   ; a la boca cerrada
L_A534:
	cp 027h		;a534   ; en su orilla
	jr c,L_A53A		;a536
	sub 00ah		;a538   ; sin pasarse del dibujo
L_A53A:
	add a,a			;a53a
	add a,a			;a53b
	ld de,04000h		;a53c   ; la RAM de la pagina 1
	add a,e			;a53f   ; DE + A
	ld e,a			;a540
	jr nc,L_A544		;a541
	inc d			;a543   ; con su acarreo
L_A544:
	ret			;a544
copia_columna:		; Una columna de 8 puntos, con 160 bytes por linea
	ld b,038h		;a545   ; 56 lineas
L_A547:
	di			;a547
	call vram_escribe		;a548   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld a,(de)			;a54b
	inc de			;a54c
	call 0f300h		;a54d   ; OUT (datos del VDP), A
	ld a,(de)			;a550
	inc de			;a551
	call 0f300h		;a552   ; OUT (datos del VDP), A
	ld a,(de)			;a555
	inc de			;a556
	call 0f300h		;a557   ; OUT (datos del VDP), A
	ld a,(de)			;a55a
	inc de			;a55b
	call 0f300h		;a55c   ; OUT (datos del VDP), A
	ei			;a55f
	ld a,09ch		;a560   ; 160 menos los cuatro ya leidos
	add a,e			;a562   ; DE + A
	ld e,a			;a563
	jr nc,L_A567		;a564
	inc d			;a566   ; con su acarreo
L_A567:
	ld a,080h		;a567   ; 128 bytes: la linea de abajo
	add a,l			;a569
	ld l,a			;a56a
	jr nc,L_A56E		;a56b
	inc h			;a56d   ; con su acarreo
L_A56E:
	djnz L_A547		;a56e
	ret			;a570
corre_izquierda:		; La ventana, 8 puntos a la izquierda
	ld h,060h		;a571   ; X de origen
	ld d,0a8h		;a573   ; hasta aqui
	ld b,058h		;a575   ; X de destino
	ld c,016h		;a577   ; Y
	ld e,04eh		;a579   ; 56 lineas
	jp copia_rect_igual_y		;a57b   ; copia_rect_igual_y: HMMM, sin cambiar de altura
corre_derecha:		; Y a la derecha
	ld h,09fh		;a57e   ; X de origen, por la derecha
	ld d,057h		;a580   ; hasta aqui
	ld b,0a7h		;a582   ; X de destino
	ld c,016h		;a584
	ld e,04eh		;a586
	jp copia_rect_igual_y		;a588   ; copia_rect_igual_y: HMMM, sin cambiar de altura
deja_vista:		; Decorado del sitio y fase del panel
	call pon_decorado		;a58b   ; pon_decorado: El decorado del sitio, si no esta ya en 0xD000
	xor a			;a58e
	ld (0c37eh),a		;a58f   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	ld (0c2f4h),a		;a592   ; 0xC2F4 0x80: camara infrarroja puesta
	ld a,004h		;a595
	ld (0c2f7h),a		;a597   ; 0xC2F7 espera
	ret			;a59a

; ----------------------------------------------------------------------
; --- La escritura en la pantalla ---
; ----------------------------------------------------------------------
escribe_letra:		; La letra de 0xC30F en el cursor; entiende el salto, el borrado y las marcas sonoras
	ld a,(0c30fh)		;a59b   ; 0xC30F letra que se pinta
	cp 0f0h		;a59e   ; las pausas no se pintan
	ret nc			;a5a0
	cp 080h		;a5a1
	ret z			;a5a3
	ld a,(0c314h)		;a5a4   ; 0xC314 fila del texto
	ld h,a			;a5a7
	ld d,a			;a5a8
	ld a,(0c313h)		;a5a9   ; 0xC313 columna del texto
	ld l,a			;a5ac
	add hl,hl			;a5ad   ; 4 bytes por columna
	add hl,hl			;a5ae
	ld a,(0c37eh)		;a5af   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 001h		;a5b2   ; la charla
	jr nz,L_A5BD		;a5b4
	ld a,011h		;a5b6   ; en la charla, el texto va mas a la derecha
	add a,l			;a5b8   ; HL + A
	ld l,a			;a5b9
	jr nc,L_A5BD		;a5ba
	inc h			;a5bc   ; con su acarreo
L_A5BD:
	ld e,000h		;a5bd
	srl d		;a5bf   ; la fila: x 0x400
	rr e		;a5c1
	add hl,de			;a5c3
	ld (0c78dh),hl		;a5c4   ; 0xC78D a donde va la letra
	ld a,(0c30fh)		;a5c7   ; 0xC30F letra que se pinta
	cp 07fh		;a5ca   ; 0x7F: borrar
	jr nz,no_es_borrar		;a5cc   ; no_es_borrar: Salto de linea
	ld a,(0c2f5h)		;a5ce   ; 0xC2F5 letras escritas
	dec a			;a5d1
	ret m			;a5d2
	ld (0c2f5h),a		;a5d3   ; 0xC2F5 letras escritas
	ld hl,0c349h		;a5d6   ; 0xC349 lo que se escribe
	add a,l			;a5d9   ; HL + A
	ld l,a			;a5da
	jr nc,L_A5DE		;a5db
	inc h			;a5dd   ; con su acarreo
L_A5DE:
	ld (hl),000h		;a5de
	ld a,(0c307h)		;a5e0   ; el nombre se guarda aparte
	cp 00dh		;a5e3   ; es el nombre
	jr nz,L_A5F4		;a5e5
	ld a,(0c2f5h)		;a5e7   ; 0xC2F5 letras escritas
	ld hl,0c331h		;a5ea   ; 0xC331 nombre del jugador
	add a,l			;a5ed   ; HL + A
	ld l,a			;a5ee
	jr nc,L_A5F2		;a5ef
	inc h			;a5f1   ; con su acarreo
L_A5F2:
	ld (hl),000h		;a5f2
L_A5F4:
	ld hl,0c313h		;a5f4   ; 0xC313 columna del texto
	dec (hl)			;a5f7   ; 0xC313 columna del texto
	ld hl,(0c78dh)		;a5f8   ; 0xC78D a donde va la letra
	dec hl			;a5fb
	dec hl			;a5fc
	dec hl			;a5fd
	dec hl			;a5fe
	ld a,020h		;a5ff   ; un espacio encima
	jp letra		;a601   ; letra: Pinta la letra A en HL y deja HL en la siguiente
no_es_borrar:		; Salto de linea
	cp 00dh		;a604   ; RETURN o boton
	jr nz,L_A613		;a606
	ld hl,0c314h		;a608   ; 0xC314 fila del texto
	inc (hl)			;a60b   ; 0xC314 fila del texto
	ld a,002h		;a60c   ; la primera columna
	ld (0c313h),a		;a60e   ; 0xC313 columna del texto
	jr sube_texto		;a611   ; sube_texto: Si se llega abajo, sube las lineas
L_A613:
	cp 020h		;a613   ; los demas controles no
	ret c			;a615
	cp 0deh		;a616   ; la marca sonora no se pinta: ya ha cambiado la letra
	ret z			;a618
	cp 0dfh		;a619
	ret z			;a61b
	ld a,(0c310h)		;a61c   ; 0xC310 la siguiente: por si es una marca sonora
	cp 0dfh		;a61f   ; semisonora: de HA a PA
	jr z,L_A634		;a621
	cp 0deh		;a623   ; sonora: de KA a GA
	ld a,(0c30fh)		;a625   ; 0xC30F letra que se pinta
	jr nz,L_A639		;a628
	cp 0cah		;a62a   ; la fila HA va detras
	jr c,L_A630		;a62c
	sub 005h		;a62e
L_A630:
	add a,02ah		;a630
	jr L_A639		;a632
L_A634:
	ld a,(0c30fh)		;a634   ; 0xC30F letra que se pinta
	add a,02ah		;a637
L_A639:
	call letra		;a639   ; letra: Pinta la letra A en HL y deja HL en la siguiente
	ld hl,0c313h		;a63c   ; 0xC313 columna del texto
	inc (hl)			;a63f   ; 0xC313 columna del texto
	ld a,(hl)			;a640   ; 0xC313 columna del texto
	cp 020h		;a641   ; 32 letras por linea
	ret c			;a643
	ld hl,0c314h		;a644   ; 0xC314 fila del texto
	inc (hl)			;a647   ; 0xC314 fila del texto
	call sube_texto		;a648   ; sube_texto: Si se llega abajo, sube las lineas
	ld a,002h		;a64b   ; el margen
	ld (0c313h),a		;a64d   ; 0xC313 columna del texto
	ret			;a650
sube_texto:		; Si se llega abajo, sube las lineas
	ld b,014h		;a651   ; 20 filas
	ld a,(0c37eh)		;a653   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 004h		;a656
	jr nz,L_A65C		;a658   ; con el mapa, 9
	ld b,009h		;a65a
L_A65C:
	ld hl,0c314h		;a65c   ; 0xC314 fila del texto
	ld a,(hl)			;a65f   ; 0xC314 fila del texto
	cp b			;a660
	ret c			;a661
	dec (hl)			;a662   ; 0xC314 fila del texto
	ld a,(0c37eh)		;a663   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 001h		;a666
	jr z,L_A670		;a668
	call donde_sube		;a66a   ; donde_sube: Los limites de lo que sube, segun la fase
	jp copia_en_y		;a66d   ; una linea arriba
L_A670:
	ld hl,03278h		;a670   ; en la charla, solo su recuadro
	ld de,0d2c8h		;a673
	ld bc,03270h		;a676   ; al recuadro, una linea mas arriba
	jp copia_rect		;a679   ; copia_rect: HMMM de
donde_sube:		; Los limites de lo que sube, segun la fase
	ld b,000h		;a67c
	ld d,b			;a67e
	ld l,080h		;a67f
	ld e,0c0h		;a681
	ld c,078h		;a683
	cp 003h		;a685   ; el laser
	ret z			;a687
	ld l,008h		;a688
	ld e,060h		;a68a
	ld c,000h		;a68c
	cp 004h		;a68e   ; el mapa
	ret z			;a690
	ld l,008h		;a691
	ld e,0c0h		;a693
	ld c,000h		;a695
	ret			;a697
pon_decorado:		; El decorado del sitio, si no esta ya en 0xD000
	ld a,(0c329h)		;a698   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	cp 00ch		;a69b
	ret nc			;a69d
	cp 006h		;a69e
	ret z			;a6a0
	jr c,L_A6A4		;a6a1   ; el 6 no tiene
	dec a			;a6a3
L_A6A4:
	add a,002h		;a6a4   ; los decorados, desde el 2
	ld hl,0c78fh		;a6a6   ; 0xC78F dibujo descomprimido
	cp (hl)			;a6a9   ; 0xC78F dibujo descomprimido
	ret z			;a6aa
	ld (hl),a			;a6ab   ; 0xC78F dibujo descomprimido
	jp saca_dibujo		;a6ac   ; saca_dibujo: El dibujo A
pon_choque:		; Los fotogramas de la pared, dibujo 1
	call repon_pagina_1		;a6af   ; repon_pagina_1: Si la pagina 1 de la RAM se habia usado, saca otra vez el cruce
	ld a,(0c326h)		;a6b2   ; 0xC326 fotograma del choque con la pared
	or a			;a6b5
	ret z			;a6b6   ; 0: nada que hacer
	cp 004h		;a6b7   ; la puerta cerrada ya esta en la pagina 1
	ret z			;a6b9
	ld hl,0c78fh		;a6ba   ; 0xC78F dibujo descomprimido
	ld a,(hl)			;a6bd   ; 0xC78F dibujo descomprimido
	cp 001h		;a6be
	ret z			;a6c0
	ld a,001h		;a6c1
	ld (hl),a			;a6c3   ; 0xC78F dibujo descomprimido
	call 0742fh		;a6c4   ; calla_motor: A b00
	jp saca_dibujo		;a6c7   ; saca_dibujo: El dibujo A
pon_tunel:		; Los del tunel, dibujo 0
	call repon_pagina_1		;a6ca   ; repon_pagina_1: Si la pagina 1 de la RAM se habia usado, saca otra vez el cruce
	ld a,(0c325h)		;a6cd   ; 0xC325 fotograma del tunel
	and 003h		;a6d0   ; el primero ya esta en la pagina 1
	ret z			;a6d2
	ld hl,0c78fh		;a6d3   ; 0xC78F dibujo descomprimido
	ld a,(hl)			;a6d6   ; 0xC78F dibujo descomprimido
	or a			;a6d7
	ret z			;a6d8   ; 0: nada que hacer
	xor a			;a6d9
	ld (hl),a			;a6da   ; 0xC78F dibujo descomprimido
	jp saca_dibujo		;a6db   ; saca_dibujo: El dibujo A

; ----------------------------------------------------------------------
; DATOS pon_marca_dibujo: Codigo que no llama nadie: si 0xC790 es 0, lo deja
;   en 0xFF y A = 4
;   0xa6de..0xa6ea  (12 bytes)
DATA_pon_marca_dibujo:
	defb 021h,090h,0c7h,07eh,0b7h,0c0h,03eh,0ffh,077h,03eh,004h,0c9h	; a6de  !..~..>.w>..

; ======================================================================
; CODIGO 0xa6ea..0xa7b7  (205 bytes)
; ======================================================================


repon_pagina_1:		; Si la pagina 1 de la RAM se habia usado, saca otra vez el cruce
	ld hl,0c790h		;a6ea   ; 0xC790 hay otro dibujo encima
	ld a,(hl)			;a6ed   ; 0xC790 hay otro dibujo encima
	or a			;a6ee
	ret z			;a6ef   ; 0: nada que hacer
	xor a			;a6f0
	ld (hl),a			;a6f1   ; 0xC790 hay otro dibujo encima
	ld a,00fh		;a6f2
	jp saca_dibujo		;a6f4   ; saca_dibujo: El dibujo A

; ----------------------------------------------------------------------
; --- Los botones y las barras ---
; ----------------------------------------------------------------------
pinta_mandos:		; Botones, piloto y barra PW
	ld a,(0c793h)		;a6f7   ; 0xC793 boton encendido
	or a			;a6fa
	jp m,L_A705		;a6fb
	ld a,(0c321h)		;a6fe   ; 0xC321 0xFF: hay un aviso y el robot no anda
	or a			;a701
	jp m,aviso_parpadea		;a702   ; hay aviso: el boton 5 parpadea
L_A705:
	call que_boton		;a705   ; que_boton: El que tiene que lucir
	call pinta_botones		;a708   ; pinta_botones: Todos, o solo el que cambia
	call pinta_piloto		;a70b   ; pinta_piloto: La luz del panel
	call pinta_barra		;a70e   ; pinta_barra: La barra PW
	ret			;a711
aviso_parpadea:		; 16 cuadros encendido y 16 apagado
	ld a,(0c315h)		;a712   ; 0xC315 0x80: el robot se mueve
	or a			;a715
	ret m			;a716   ; bit 7: nada que hacer
	ld hl,0c791h		;a717   ; 0xC791 el boton de aviso esta encendido
	ld a,(0c2eah)		;a71a   ; 0xC2EA reloj: sube cada 4 cuadros
	and 010h		;a71d   ; 32 cuadros la vuelta
	jr nz,L_A72B		;a71f
	ld a,(hl)			;a721   ; 0xC791 el boton de aviso esta encendido
	or a			;a722
	ret z			;a723   ; 0: nada que hacer
	ld (hl),000h		;a724   ; 0xC791 el boton de aviso esta encendido
	ld de,0ca00h		;a726   ; el normal
	jr L_A736		;a729
L_A72B:
	ld a,(hl)			;a72b
	or a			;a72c
	ret nz			;a72d   ; ya estaba
	ld (hl),001h		;a72e
	ld de,0caf0h		;a730   ; el rojo
	call 0745eh		;a733   ; suena_aviso: Al encenderse el boton 5
L_A736:
	ld c,000h		;a736
	ld a,005h		;a738   ; el boton 5
	jp pinta_boton		;a73a   ; pinta_boton: El boton A
que_boton:		; El que tiene que lucir
	ld a,(0c37eh)		;a73d   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 001h		;a740   ; la charla
	jr z,L_A74B		;a742
	ld a,(0c322h)		;a744   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	ld (0c792h),a		;a747   ; 0xC792 boton que tiene que lucir
	ret			;a74a
L_A74B:
	ld a,(0c3f4h)		;a74b   ; 0xC3F4 tecla de antes
	dec a			;a74e
	cp 006h		;a74f   ; en la charla, la tecla pulsada
	inc a			;a751
	jr c,L_A755		;a752
	xor a			;a754
L_A755:
	ld (0c792h),a		;a755   ; 0xC792 boton que tiene que lucir
	ret			;a758
pinta_botones:		; Todos, o solo el que cambia
	ld a,(0c795h)		;a759   ; 0xC795 paso de la persiana de los botones
	or a			;a75c
	jr nz,L_A785		;a75d
	ld a,(0c37eh)		;a75f   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	ld hl,0c794h		;a762   ; 0xC794 fase con que se pintaron los botones
	cp (hl)			;a765   ; ha cambiado la fase?
	jr nz,L_A770		;a766
	ld hl,0c793h		;a768   ; 0xC793 boton encendido
	ld a,(hl)			;a76b   ; 0xC793 boton encendido
	or a			;a76c
	jp p,cambia_boton		;a76d   ; cambia_boton: Apaga el de antes y enciende el nuevo
L_A770:
	ld a,(0c792h)		;a770   ; 0xC792 boton que tiene que lucir
	ld (0c793h),a		;a773   ; 0xC793 boton encendido
	ld a,(0c37fh)		;a776   ; 0xC37F protector de la pantalla
	or a			;a779
	jp p,L_A785		;a77a
	call cambia_juego		;a77d   ; cambia_juego: Los botones del panel o los de la charla
	ld c,000h		;a780
	jp L_A7A6		;a782
L_A785:
	ld hl,0c795h		;a785   ; la persiana
	ld a,(hl)			;a788   ; 0xC795 paso de la persiana de los botones
	cp 078h		;a789
	jr nz,L_A790		;a78b   ; 120 pasos
	xor a			;a78d
	ld (hl),a			;a78e   ; 0xC795 paso de la persiana de los botones
	ret			;a78f
L_A790:
	inc (hl)			;a790
	rrca			;a791
	rrca			;a792
	ld c,a			;a793
	and 0c0h		;a794
	ret nz			;a796
	ld a,c			;a797
	and 03fh		;a798
	cp 00fh		;a79a   ; primero se cierra
	jr c,L_A7A6		;a79c
	ld c,a			;a79e
	call z,cambia_juego		;a79f   ; y en medio cambia el juego de botones
	ld a,01dh		;a7a2   ; y luego se abre
	sub c			;a7a4
	ld c,a			;a7a5
L_A7A6:
	xor a			;a7a6
L_A7A7:
	push af			;a7a7
	push bc			;a7a8
	ld de,0ca00h		;a7a9
	call pinta_boton		;a7ac   ; pinta_boton: El boton A
	pop bc			;a7af
	pop af			;a7b0
	inc a			;a7b1
	cp 006h		;a7b2   ; los seis
	jr nz,L_A7A7		;a7b4
	ret			;a7b6

; ----------------------------------------------------------------------
; DATOS ret_suelto: Un `ret` al que no llega nadie
;   0xa7b7..0xa7b8  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; a7b7

; ======================================================================
; CODIGO 0xa7b8..0xa81e  (102 bytes)
; ======================================================================


cambia_boton:		; Apaga el de antes y enciende el nuevo
	ld a,(0c792h)		;a7b8   ; 0xC792 boton que tiene que lucir
	cp (hl)			;a7bb
	ret z			;a7bc
	call 07371h		;a7bd   ; suena_panel: Segun 0xC2EC
	ld a,(0c793h)		;a7c0   ; 0xC793 boton encendido
	ld de,0ca00h		;a7c3
	ld c,000h		;a7c6
	call pinta_boton		;a7c8   ; pinta_boton: El boton A
	ld a,(0c792h)		;a7cb   ; 0xC792 boton que tiene que lucir
	ld (0c793h),a		;a7ce   ; 0xC793 boton encendido
	ld de,0ca00h		;a7d1
	ld c,001h		;a7d4   ; hundido
pinta_boton:		; El boton A (1 a 5), corrido C bytes a la izquierda y con C columnas a cero a la derecha: hundido o cerrandose
	cp 006h		;a7d6
	ret nc			;a7d8
	or a			;a7d9   ; el 0 no tiene
	ret z			;a7da   ; 0: nada que hacer
	dec a			;a7db
	add a,a			;a7dc
	ld b,a			;a7dd
	ld hl,0a81eh		;a7de   ; t_sitio_boton: Donde esta cada boton en 0xCA00
	add a,l			;a7e1   ; HL + A
	ld l,a			;a7e2
	jr nc,L_A7E6		;a7e3
	inc h			;a7e5   ; con su acarreo
L_A7E6:
	ld a,(hl)			;a7e6   ; la direccion
	inc hl			;a7e7
	ld h,(hl)			;a7e8   ; de la tabla
	ld l,a			;a7e9
	add hl,de			;a7ea
	ld a,c			;a7eb
	add a,l			;a7ec   ; HL + A
	ld l,a			;a7ed
	jr nc,L_A7F1		;a7ee
	inc h			;a7f0   ; con su acarreo
L_A7F1:
	ex de,hl			;a7f1
	ld a,b			;a7f2
	add a,a			;a7f3
	add a,a			;a7f4
	ld hl,0050eh		;a7f5   ; el primero, en (28, 10); cada uno, 16 lineas mas
	add a,h			;a7f8
	ld h,a			;a7f9
	inc c			;a7fa
	ld a,010h		;a7fb   ; 16 lineas
L_A7FD:
	push af			;a7fd
	di			;a7fe
	call vram_escribe		;a7ff   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld b,00fh		;a802
L_A804:
	ld a,b			;a804
	cp c			;a805   ; las C columnas de la derecha
	ld a,000h		;a806
	jr c,L_A80B		;a808
	ld a,(de)			;a80a
L_A80B:
	call 0f300h		;a80b   ; 15 bytes
	inc de			;a80e
	djnz L_A804		;a80f
	ei			;a811
	ld a,080h		;a812   ; 128 bytes: la linea de abajo
	add a,l			;a814
	ld l,a			;a815
	jr nc,L_A819		;a816
	inc h			;a818   ; con su acarreo
L_A819:
	pop af			;a819
	dec a			;a81a
	jr nz,L_A7FD		;a81b
	ret			;a81d

; ----------------------------------------------------------------------
; DATOS t_sitio_boton: Donde esta cada boton en 0xCA00
;   0xa81e..0xa828  (10 bytes)
DATA_t_sitio_boton:
	defw 00000h,000f0h,001e0h,002d0h,003c0h	; a81e

; ======================================================================
; CODIGO 0xa828..0xa87d  (85 bytes)
; ======================================================================


cambia_juego:		; Los botones del panel o los de la charla
	push bc			;a828
	ld a,(0c37eh)		;a829   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	ld (0c794h),a		;a82c   ; 0xC794 fase con que se pintaron los botones
	cp 001h		;a82f   ; 1: la charla
	ld a,014h		;a831   ; el juego 0
	jr nz,L_A837		;a833
	ld a,015h		;a835   ; el juego 1
L_A837:
	ld hl,0c796h		;a837   ; 0xC796 juego de botones cargado
	cp (hl)			;a83a   ; 0xC796 juego de botones cargado
	jr z,L_A841		;a83b
	ld (hl),a			;a83d   ; 0xC796 juego de botones cargado
	call saca_dibujo		;a83e   ; saca_dibujo: El dibujo A
L_A841:
	pop bc			;a841
	ret			;a842
pinta_piloto:		; La luz del panel: verde si la marca se ve en el mapa, roja si no
	ld a,(0c5cfh)		;a843   ; 0xC5CF forma de la casilla marcada; 0 si no se ve
	ld hl,0c797h		;a846   ; 0xC797 piloto pintado
	cp (hl)			;a849   ; 0xC797 piloto pintado
	ret z			;a84a
	ld (hl),a			;a84b   ; 0xC797 piloto pintado
	ld de,0a87dh		;a84c   ; d_piloto: La luz roja y la verde, 8 x 7 puntos
	or a			;a84f
	jr z,L_A855		;a850
	ld de,0a899h		;a852
L_A855:
	ld hl,0295dh		;a855   ; VRAM 0x295D
	ld b,007h		;a858   ; 7 lineas
L_A85A:
	di			;a85a
	call vram_escribe		;a85b   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld a,(de)			;a85e
	inc de			;a85f
	call 0f300h		;a860   ; OUT (datos del VDP), A
	ld a,(de)			;a863
	inc de			;a864
	call 0f300h		;a865   ; OUT (datos del VDP), A
	ld a,(de)			;a868
	inc de			;a869
	call 0f300h		;a86a   ; OUT (datos del VDP), A
	ld a,(de)			;a86d
	inc de			;a86e
	call 0f300h		;a86f   ; OUT (datos del VDP), A
	ei			;a872
	ld a,080h		;a873   ; 128 bytes: la linea de abajo
	add a,l			;a875
	ld l,a			;a876
	jr nc,L_A87A		;a877
	inc h			;a879   ; con su acarreo
L_A87A:
	djnz L_A85A		;a87a
	ret			;a87c

; ----------------------------------------------------------------------
; DATOS d_piloto: La luz roja y la verde, 8 x 7 puntos
;   0xa87d..0xa8b5  (56 bytes)
DATA_d_piloto:
	defb 000h,022h,020h,000h	; a87d
	defb 002h,022h,022h,090h	; a881
	defb 022h,012h,022h,099h	; a885
	defb 022h,021h,009h,099h	; a889
	defb 022h,021h,000h,099h	; a88d
	defb 002h,020h,000h,090h	; a891
	defb 000h,022h,020h,000h	; a895
	defb 000h,055h,050h,000h	; a899
	defb 005h,055h,055h,060h	; a89d
	defb 055h,015h,055h,066h	; a8a1
	defb 055h,051h,006h,066h	; a8a5
	defb 055h,051h,000h,066h	; a8a9
	defb 005h,050h,000h,060h	; a8ad
	defb 000h,055h,050h,000h	; a8b1

; ======================================================================
; CODIGO 0xa8b5..0xa926  (113 bytes)
; ======================================================================


pinta_barra:		; La barra PW: baja una linea cada 4 casillas andadas
	ld a,(0c31eh)		;a8b5   ; 0xC31E casillas andadas: a las 174 se acaba
	ld hl,0c798h		;a8b8   ; 0xC798 casillas pintadas en la barra
	cp (hl)			;a8bb   ; 0xC798 casillas pintadas en la barra
	ret z			;a8bc
	ld (hl),a			;a8bd   ; 0xC798 casillas pintadas en la barra
	rrca			;a8be   ; x 1/4
	rrca			;a8bf
	and 03fh		;a8c0
	ld c,a			;a8c2
	ld a,02bh		;a8c3   ; 43 lineas
	sub c			;a8c5
	ld c,a			;a8c6
	ld hl,01321h		;a8c7
	ld b,02bh		;a8ca
L_A8CC:
	ld a,c			;a8cc
	cp b			;a8cd
	ld e,077h		;a8ce   ; dos puntos amarillos
	jr nc,L_A8D4		;a8d0
	ld e,000h		;a8d2   ; vacia
L_A8D4:
	di			;a8d4
	call vram_escribe		;a8d5   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld a,e			;a8d8
	call 0f300h		;a8d9   ; OUT (datos del VDP), A
	call 0f300h		;a8dc   ; OUT (datos del VDP), A
	ei			;a8df
	ld a,080h		;a8e0   ; 128 bytes: la linea de abajo
	add a,l			;a8e2
	ld l,a			;a8e3
	jr nc,L_A8E7		;a8e4
	inc h			;a8e6   ; con su acarreo
L_A8E7:
	djnz L_A8CC		;a8e7
	ret			;a8e9
pinta_calle:		; La vista y, si se ha llamado, el espia
	call pinta_vista		;a8ea   ; pinta_vista: Lo que se ve por la ventana
	ld a,(0c2deh)		;a8ed   ; 0xC2DE 0x80: mirando la calle, sin llamar al espia
	or a			;a8f0
	ret nz			;a8f1
	ld a,(0c37eh)		;a8f2   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 006h		;a8f5
	ret z			;a8f7
	ld a,(0c2fbh)		;a8f8   ; 0xC2FB Y del espia
	sub 011h		;a8fb   ; su altura
	ld (0c5f2h),a		;a8fd   ; 0xC5F2 Y del espia
	ld a,(0c32ah)		;a900   ; 0xC32A a donde mira la camara (0 a 22)
	add a,a			;a903   ; 4 puntos por paso de camara
	add a,a			;a904
	ld l,a			;a905
	ld a,(0c2fah)		;a906   ; 0xC2FA X del espia en la calle
	sub l			;a909
	ld (0c2fch),a		;a90a   ; 0xC2FC X del espia en la ventana
	ld l,a			;a90d
	ld h,000h		;a90e   ; a 16 bits
	add hl,hl			;a910   ; x 2
	ld (0c5f0h),hl		;a911   ; 0xC5F0 X del espia (x 2)
	ld a,(0c2f8h)		;a914   ; 0xC2F8 postura del espia
	ld hl,0a926h		;a917   ; t_paso_entrega: Que dibujo toca en cada paso de la entrega
	add a,l			;a91a   ; HL + A
	ld l,a			;a91b
	jr nc,L_A91F		;a91c
	inc h			;a91e   ; con su acarreo
L_A91F:
	ld a,(hl)			;a91f
	ld (0c5f3h),a		;a920   ; 0xC5F3 postura del espia (dibujo)
	jp pinta_espia		;a923   ; pinta_espia: Cuerpo de 32 x 48 con dos planos, mas el maletin

; ----------------------------------------------------------------------
; DATOS t_paso_entrega: Que dibujo toca en cada paso de la entrega
;   0xa926..0xa942  (28 bytes)
DATA_t_paso_entrega:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,008h,009h,009h,009h,009h,009h,009h	; a926  ................
	defb 009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h	; a936  ............

; ======================================================================
; CODIGO 0xa942..0xaaa1  (351 bytes)
; ======================================================================


limpia_todo:		; Pantalla vacia y cursor arriba
	di			;a942
	ld a,002h		;a943
	ld (0c313h),a		;a945   ; 0xC313 columna del texto
	ld a,001h		;a948
	ld (0c314h),a		;a94a   ; 0xC314 fila del texto
	call borra_pantalla		;a94d   ; borra_pantalla: Apaga, borra la pagina y los sprites
	ld a,0ffh		;a950
	ld (0c793h),a		;a952   ; 0xC793 boton encendido
	ld (0c2dbh),a		;a955   ; 0xC2DB hay que rehacer el mapa
	xor a			;a958
	ld (0c78ch),a		;a959   ; 0xC78C camara con que se pinto
	ld de,00000h		;a95c   ; texto desde el principio
	ld (0c309h),de		;a95f   ; 0xC309 por donde va el texto
	dec de			;a963
	ld (0c781h),de		;a964   ; 0xC781 lo ultimo que se pinto en la ventana
	ld a,(0c37fh)		;a968   ; 0xC37F protector de la pantalla
	or a			;a96b
	call p,enciende		;a96c   ; se enciende si no se ha pedido apagada
	ei			;a96f
	jp espera_cuadro		;a970   ; espera_cuadro: Espera a que suba el reloj
limpia_texto:		; Borra la parte del texto y pone el cursor en su fila
	ld a,002h		;a973
	ld (0c313h),a		;a975   ; 0xC313 columna del texto
	ld a,00eh		;a978   ; la fila 14
	ld (0c314h),a		;a97a   ; 0xC314 fila del texto
	ld a,(0c37eh)		;a97d   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 003h		;a980
	jr nz,L_A992		;a982
	ld hl,03c00h		;a984   ; con el laser, desde la linea 120
	ld bc,02800h		;a987   ; 0x2800 bytes
	xor a			;a98a
	di			;a98b
	call vram_rellena		;a98c   ; vram_rellena: BC bytes de A desde la direccion HL de la VRAM
	ei			;a98f
	jr L_A99D		;a990
L_A992:
	ld b,000h		;a992
	ld hl,03270h		;a994   ; en la charla, su recuadro
	ld de,0d2c8h		;a997
	call rellena_rect		;a99a   ; rellena_rect: HMMV
L_A99D:
	ld hl,00000h		;a99d
	ld (0c309h),hl		;a9a0   ; 0xC309 por donde va el texto
	ld (0c5f7h),hl		;a9a3   ; 0xC5F7 recorte de los lados con que se pinto
	ld a,h			;a9a6
	ld (0c5f9h),a		;a9a7   ; 0xC5F9 postura con que se pinto
	ex de,hl			;a9aa
	ld a,0ffh		;a9ab
	ld (0c2dbh),a		;a9ad   ; 0xC2DB hay que rehacer el mapa
	ret			;a9b0

; ----------------------------------------------------------------------
; --- El documento de Magma, por trozos ---
; ----------------------------------------------------------------------
pinta_documento:		; En SCREEN 6 (512 puntos y 4 colores): cada trozo se pinta si 0xC361 dice que se tiene
	ld hl,(0c2dch)		;a9b1   ; 0xC2DC lo ultimo que se pinto: si es el documento, no se repite
	ld bc,0ab06h		;a9b4   ; marca de "documento pintado"
	or a			;a9b7   ; sin acarreo
	sbc hl,bc		;a9b8
	ret z			;a9ba   ; ya esta pintado
	ld (0c2dch),bc		;a9bb   ; 0xC2DC lo ultimo que se pinto: si es el documento, no se repite
	call 077f5h		;a9bf   ; calla: Todo, menos los pasos si se esta leyendo el accidente
	di			;a9c2
	ld a,(0f3dfh)		;a9c3   ; 0xF3DF RG0SAV
	and 0f1h		;a9c6   ; R#0: SCREEN 6
	or 008h		;a9c8
	ld c,000h		;a9ca   ; R#0
	ld b,a			;a9cc
	call vdp_reg		;a9cd   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call borra_pantalla		;a9d0   ; borra_pantalla: Apaga, borra la pagina y los sprites
	ld de,00002h		;a9d3   ; color 0, verde 2
	ld a,022h		;a9d6   ; rojo y azul 0x22
	call paleta		;a9d8   ; el fondo, gris oscuro
	ld de,00104h		;a9db   ; color 1, verde 4
	ld a,044h		;a9de   ; rojo y azul 0x44
	call paleta		;a9e0   ; color 1, gris
	ld de,00200h		;a9e3   ; color 2, verde 0
	xor a			;a9e6
	call paleta		;a9e7   ; color 2, negro
	ld de,00306h		;a9ea   ; color 3, verde 6
	ld a,066h		;a9ed   ; rojo y azul 0x66
	call paleta		;a9ef   ; color 3, claro
	ld b,028h		;a9f2   ; 40 columnas
	ld hl,0c799h		;a9f4   ; 0xC799 columnas del documento ya pintadas (40)
L_A9F7:
	ld (hl),000h		;a9f7
	inc hl			;a9f9
	djnz L_A9F7		;a9fa
	ld de,0c36ch		;a9fc   ; 0xC36C trozo del sitio 0x0B
	ld b,00bh		;a9ff   ; 11 trozos, del ultimo al primero
L_AA01:
	push bc			;aa01
	push de			;aa02
	ld a,(de)			;aa03
	or a			;aa04
	jp z,L_AA95		;aa05   ; no se tiene
	ld a,b			;aa08
	cp 009h		;aa09   ; el 9 y el 6 no existen
	jp z,L_AA95		;aa0b
	cp 006h		;aa0e
	jp z,L_AA95		;aa10
	add a,a			;aa13
	ld hl,0aaa1h		;aa14   ; ancho y columna del trozo
	add a,l			;aa17   ; HL + A
	ld l,a			;aa18
	jr nc,L_AA1C		;aa19
	inc h			;aa1b   ; con su acarreo
L_AA1C:
	ld a,(hl)			;aa1c
	ld (0c7c1h),a		;aa1d   ; 0xC7C1 ancho del trozo
	inc hl			;aa20
	ld c,(hl)			;aa21
	add a,c			;aa22
	ld hl,0c799h		;aa23   ; 0xC799 columnas del documento ya pintadas (40)
	add a,l			;aa26   ; HL + A
	ld l,a			;aa27
	jr nc,L_AA2B		;aa28
	inc h			;aa2a   ; con su acarreo
L_AA2B:
	ld a,(hl)			;aa2b   ; hay algo a su derecha?
	ld (0c7c3h),a		;aa2c   ; 0xC7C3 el vecino ya esta pintado
	ld a,c			;aa2f
	ld hl,0c799h		;aa30   ; 0xC799 columnas del documento ya pintadas (40)
	add a,l			;aa33   ; HL + A
	ld l,a			;aa34
	jr nc,L_AA38		;aa35
	inc h			;aa37   ; con su acarreo
L_AA38:
	ld (hl),001h		;aa38
	ld a,c			;aa3a
	ld de,0ada6h		;aa3b   ; el documento, en letras
	add a,e			;aa3e   ; DE + A
	ld e,a			;aa3f
	jr nc,L_AA43		;aa40
	inc d			;aa42   ; con su acarreo
L_AA43:
	ld a,c			;aa43
	add a,a			;aa44
	ld hl,00018h		;aa45   ; 2 bytes por letra
	add a,l			;aa48   ; HL + A
	ld l,a			;aa49
	jr nc,L_AA4D		;aa4a
	inc h			;aa4c   ; con su acarreo
L_AA4D:
	ld a,022h		;aa4d   ; donde esta el borde roto
	sub c			;aa4f   ; el borde esta a 34 columnas
	ld (0c7c2h),a		;aa50   ; 0xC7C2 salto al borde del trozo
	ld b,019h		;aa53   ; 25 lineas
L_AA55:
	push bc			;aa55
	push de			;aa56
	push hl			;aa57
	push de			;aa58
	ld a,(0c7c2h)		;aa59   ; 0xC7C2 salto al borde del trozo
	add a,e			;aa5c   ; DE + A
	ld e,a			;aa5d
	jr nc,L_AA61		;aa5e
	inc d			;aa60   ; con su acarreo
L_AA61:
	ld a,(de)			;aa61
	ld (0c7c4h),a		;aa62   ; 0xC7C4 letra del borde roto
	pop de			;aa65
	ld a,(0c7c1h)		;aa66   ; 0xC7C1 ancho del trozo
L_AA69:
	ld (0c7c5h),a		;aa69   ; 0xC7C5 columnas que faltan
	ld a,(de)			;aa6c
	push de			;aa6d   ; una letra
	call letra_documento		;aa6e   ; letra_documento: Una pieza de 4 x 8 puntos de 2 bits, al doble de ancho
	pop de			;aa71
	inc de			;aa72
	ld a,(0c7c5h)		;aa73   ; 0xC7C5 columnas que faltan
	dec a			;aa76
	jr nz,L_AA69		;aa77
	ld a,(0c7c3h)		;aa79   ; 0xC7C3 el vecino ya esta pintado
	or a			;aa7c
	jr nz,L_AA85		;aa7d   ; el borde roto solo si no esta el vecino
	ld a,(0c7c4h)		;aa7f   ; 0xC7C4 letra del borde roto
	call letra_documento		;aa82   ; letra_documento: Una pieza de 4 x 8 puntos de 2 bits, al doble de ancho
L_AA85:
	pop hl			;aa85
	ld bc,00400h		;aa86   ; 8 lineas mas abajo
	add hl,bc			;aa89
	pop de			;aa8a
	ld a,028h		;aa8b   ; 40 letras por linea
	add a,e			;aa8d   ; DE + A
	ld e,a			;aa8e
	jr nc,L_AA92		;aa8f
	inc d			;aa91   ; con su acarreo
L_AA92:
	pop bc			;aa92
	djnz L_AA55		;aa93
L_AA95:
	pop de			;aa95
	dec de			;aa96
	pop bc			;aa97
	dec b			;aa98
	jp p,L_AA01		;aa99
	call enciende		;aa9c   ; enciende: Pantalla y sprites a la vista
	ei			;aa9f
	ret			;aaa0

; ----------------------------------------------------------------------
; DATOS t_trozos: De cada trozo, ancho y columna
;   0xaaa1..0xaab9  (24 bytes)
DATA_t_trozos:
	defb 002h,015h	; aaa1
	defb 002h,010h	; aaa3
	defb 003h,01ch	; aaa5
	defb 003h,008h	; aaa7
	defb 003h,00dh	; aaa9
	defb 002h,01ah	; aaab
	defb 002h,000h	; aaad
	defb 003h,012h	; aaaf
	defb 002h,00bh	; aab1
	defb 002h,000h	; aab3
	defb 003h,017h	; aab5
	defb 003h,01fh	; aab7

; ======================================================================
; CODIGO 0xaab9..0xab06  (77 bytes)
; ======================================================================


letra_documento:		; Una pieza de 4 x 8 puntos de 2 bits, al doble de ancho
	ex de,hl			;aab9
	ld l,a			;aaba
	ld h,000h		;aabb   ; a 16 bits
	add hl,hl			;aabd   ; x 2
	add hl,hl			;aabe   ; x 4
	add hl,hl			;aabf   ; x 8: bytes por letra
	ld bc,0ab06h		;aac0   ; las piezas
	add hl,bc			;aac3
	ex de,hl			;aac4
	ld a,008h		;aac5
L_AAC7:
	ex af,af'			;aac7
	call vram_escribe		;aac8   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld a,(de)			;aacb
	ld c,a			;aacc
	inc de			;aacd
	call un_nibble		;aace   ; dos bytes por linea
	call 0f300h		;aad1   ; OUT (datos del VDP), A
	call un_nibble		;aad4   ; un_nibble: Dos puntos de C, cada uno doble
	call 0f300h		;aad7   ; OUT (datos del VDP), A
	ld a,080h		;aada   ; 128 bytes: la linea de abajo
	add a,l			;aadc
	ld l,a			;aadd
	jr nc,L_AAE1		;aade
	inc h			;aae0   ; con su acarreo
L_AAE1:
	ex af,af'			;aae1   ; la cuenta de lineas
	dec a			;aae2
	jr nz,L_AAC7		;aae3   ; otra
	ld bc,0fc02h		;aae5   ; 0x400 lineas atras y 2 bytes a la derecha: la letra siguiente
	add hl,bc			;aae8
	ret			;aae9
un_nibble:		; Dos puntos de C, cada uno doble: cuatro en B
	ld b,000h		;aaea
	call dos_bits		;aaec   ; dos_bits: Saca de C un punto de 2 bits y lo mete dos veces en B
dos_bits:		; Saca de C un punto de 2 bits y lo mete dos veces en B
	rlc c		;aaef
	rlc c		;aaf1
	rlc b		;aaf3
	rlc b		;aaf5
	ld a,c			;aaf7
	and 003h		;aaf8
	or b			;aafa
	ld b,a			;aafb
	rlc b		;aafc
	rlc b		;aafe
	ld a,c			;ab00
	and 003h		;ab01
	or b			;ab03
	ld b,a			;ab04
	ret			;ab05

; ----------------------------------------------------------------------
; DATOS d_documento: 84 piezas de 4 x 8 puntos de 2 bits: letras del documento
;   y bordes rotos
;   0xab06..0xada6  (672 bytes)
DATA_d_documento:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ab06  ........
	defb 055h,06ah,06ah,068h,06ah,06ah,06ah,06ah	; ab0e  Ujjhjjjj
	defb 055h,0aah,0aah,008h,022h,0a8h,0aah,0aah	; ab16  U..."...
	defb 055h,0aah,0aah,008h,022h,088h,0aah,0a8h	; ab1e  U..."...
	defb 055h,0aah,0aah,008h,002h,028h,0a0h,08ah	; ab26  U....(..
	defb 055h,0aah,0aah,008h,002h,0a8h,082h,0aah	; ab2e  U.......
	defb 055h,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; ab36  U.......
	defb 040h,040h,040h,040h,040h,055h,055h,055h	; ab3e  @@@@@UUU
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; ab46  jjjjjjjj
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; ab4e  ........
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,0a9h	; ab56  ........
	defb 0aah,0a9h,0a9h,0a7h,097h,09dh,075h,0f5h	; ab5e  ......u.
	defb 05ah,0f6h,0fdh,0fdh,0ffh,0dfh,07dh,0fdh	; ab66  Z.....}.
	defb 0aah,0aah,0aah,0aah,06ah,05ah,05ah,056h	; ab6e  ....jZZV
	defb 095h,095h,095h,099h,099h,099h,099h,099h	; ab76  ........
	defb 055h,055h,055h,065h,065h,065h,065h,065h	; ab7e  UUUeeeee
	defb 0a5h,0a5h,0a5h,0a6h,0a6h,0a5h,0a5h,0a5h	; ab86  ........
	defb 055h,055h,055h,0a5h,0a5h,055h,055h,055h	; ab8e  UUU..UUU
	defb 0a5h,0a5h,0a5h,0a6h,0a6h,0a6h,0a6h,0a6h	; ab96  ........
	defb 055h,055h,055h,0a5h,0aah,0aah,095h,095h	; ab9e  UUU.....
	defb 055h,055h,055h,059h,059h,059h,059h,059h	; aba6  UUUYYYYY
	defb 069h,069h,069h,069h,069h,069h,069h,069h	; abae  iiiiiiii
	defb 055h,055h,055h,0a9h,0a9h,055h,055h,055h	; abb6  UUU..UUU
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,05ah	; abbe  .......Z
	defb 055h,055h,055h,055h,055h,055h,055h,055h	; abc6  UUUUUUUU
	defb 0aah,0aah,0aah,0aah,0a9h,0a7h,095h,055h	; abce  .......U
	defb 0a7h,0a7h,09fh,05dh,075h,055h,055h,055h	; abd6  ...]uUUU
	defb 0d7h,0fdh,05fh,0d7h,055h,05dh,055h,055h	; abde  .._.U]UU
	defb 05fh,05fh,05fh,057h,05fh,05fh,0fdh,075h	; abe6  ___W__.u
	defb 0d6h,0fdh,0d5h,0d5h,0f5h,05dh,05dh,057h	; abee  .....]]W
	defb 0aah,0aah,06ah,05ah,056h,055h,055h,0d5h	; abf6  ..jZVUU.
	defb 099h,099h,099h,099h,0aah,0aah,0aah,06ah	; abfe  .......j
	defb 065h,065h,065h,065h,0aah,0aah,0aah,0aah	; ac06  eeee....
	defb 0a6h,0a6h,0a6h,0a6h,0aah,0aah,0aah,0aah	; ac0e  ........
	defb 0a5h,0a5h,0a5h,0a5h,0aah,0aah,0aah,0aah	; ac16  ........
	defb 0a6h,0a5h,0a5h,0a5h,0aah,0aah,0aah,0aah	; ac1e  ........
	defb 0a5h,055h,055h,055h,0aah,0aah,0aah,0aah	; ac26  .UUU....
	defb 059h,059h,059h,059h,0aah,0aah,0aah,0aah	; ac2e  YYYY....
	defb 069h,069h,069h,069h,0aah,0aah,0aah,0aah	; ac36  iiii....
	defb 0a9h,0a9h,0a9h,0a9h,0aah,0aah,0aah,0aah	; ac3e  ........
	defb 06ah,06ah,069h,069h,0aah,0a9h,0a5h,0aah	; ac46  jjii....
	defb 0aah,0aah,06ah,06ah,06ah,06ah,0aah,0aah	; ac4e  ..jjjj..
	defb 0a9h,0aah,06ah,06ah,0aah,0aah,0aah,0aah	; ac56  ..jj....
	defb 05ah,06ah,06ah,06ah,0aah,0aah,0aah,0aah	; ac5e  Zjjj....
	defb 056h,066h,056h,05ah,0aah,0aah,0aah,0aah	; ac66  VfVZ....
	defb 0aah,0aah,09ah,09ah,0aah,0aah,0aah,0aah	; ac6e  ........
	defb 069h,065h,06ah,06ah,06ah,06ah,06ah,06ah	; ac76  iejjjjjj
	defb 055h,055h,0aah,0aah,0aah,0aah,0aah,0aah	; ac7e  UU......
	defb 057h,055h,0aah,0aah,0aah,0aah,0aah,0aah	; ac86  WU......
	defb 0f5h,0ffh,0aah,0aah,0aah,0aah,0aah,0aah	; ac8e  ........
	defb 05ah,0ffh,0aah,0aah,0aah,0aah,0aah,0aah	; ac96  Z.......
	defb 0aah,0ffh,0aah,0aah,0aah,0aah,0aah,0aah	; ac9e  ........
	defb 0aah,0fah,0aah,0aah,0aah,0aah,0aah,0aah	; aca6  ........
	defb 056h,056h,06ah,06ah,06ah,056h,056h,0aah	; acae  VVjjjVV.
	defb 056h,066h,066h,066h,066h,066h,056h,0aah	; acb6  VfffffV.
	defb 056h,056h,066h,066h,066h,066h,066h,0aah	; acbe  VVfffff.
	defb 056h,06ah,06ah,05ah,06ah,06ah,06ah,0aah	; acc6  VjjZjjj.
	defb 056h,09ah,09ah,09ah,09ah,09ah,056h,0aah	; acce  V.....V.
	defb 05ah,066h,066h,066h,066h,066h,05ah,0aah	; acd6  ZfffffZ.
	defb 056h,06ah,06ah,05ah,06ah,06ah,056h,0aah	; acde  VjjZjjV.
	defb 056h,09ah,09ah,09ah,09ah,09ah,09ah,0aah	; ace6  V.......
	defb 056h,066h,066h,056h,066h,066h,066h,0aah	; acee  VffVfff.
	defb 06ah,06ah,06ah,06ah,06ah,06ah,056h,0aah	; acf6  jjjjjjV.
	defb 0aah,05ah,05ah,0aah,05ah,05ah,0aah,0aah	; acfe  .ZZ.ZZ..
	defb 056h,06ah,06ah,056h,0a6h,0a6h,056h,0aah	; ad06  VjjV..V.
	defb 066h,066h,066h,056h,066h,066h,066h,0aah	; ad0e  fffVfff.
	defb 056h,066h,066h,05ah,066h,066h,066h,0aah	; ad16  VffZfff.
	defb 056h,06ah,06ah,06ah,066h,066h,056h,0aah	; ad1e  VjjjffV.
	defb 056h,06ah,06ah,06ah,06ah,06ah,056h,0aah	; ad26  VjjjjjV.
	defb 066h,056h,056h,066h,066h,066h,066h,0aah	; ad2e  fVVffff.
	defb 056h,066h,066h,056h,06ah,06ah,06ah,0aah	; ad36  VffVjjj.
	defb 0aah,0aah,0aah,0aah,0aah,05ah,05ah,0aah	; ad3e  .....ZZ.
	defb 066h,066h,066h,066h,066h,066h,056h,0aah	; ad46  ffffffV.
	defb 066h,066h,066h,066h,066h,056h,09ah,0aah	; ad4e  fffffV..
	defb 066h,066h,066h,066h,056h,056h,066h,0aah	; ad56  ffffVVf.
	defb 066h,066h,056h,09ah,056h,066h,066h,0aah	; ad5e  ffV.Vff.
	defb 0aah,0aah,0aah,0aah,0aah,096h,096h,0aah	; ad66  ........
	defb 0aah,0aah,0aah,0aah,0aah,0a5h,0a5h,0aah	; ad6e  ........
	defb 0aah,0aah,0aah,0aah,0aah,0a9h,0a9h,0aah	; ad76  ........
	defb 0aah,0aah,0aah,0aah,0aah,06ah,06ah,0aah	; ad7e  .....jj.
	defb 066h,066h,066h,056h,09ah,09ah,09ah,0aah	; ad86  fffV....
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,055h	; ad8e  jjjjjjjU
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,055h	; ad96  .......U
	defb 055h,055h,055h,055h,055h,000h,000h,000h	; ad9e  UUUUU...

; ----------------------------------------------------------------------
; DATOS t_documento: El documento, 25 lineas de 40
;   0xada6..0xb18e  (1000 bytes)
DATA_t_documento:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ada6  ........................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adce  ........................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,003h,004h,005h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,007h,000h,000h,000h,000h,000h	; adf6  ........................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,00ah,00bh,00ch,00dh,009h,00eh,00fh,010h,011h,012h,013h,012h,014h,015h,016h,008h,009h,00ah,00ah,017h,017h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; ae1e  ........................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,019h,01ah,01bh,01ch,01dh,01eh,01fh,020h,021h,022h,023h,024h,021h,025h,026h,027h,028h,029h,027h,02ah,02bh,02ch,02dh,009h,009h,018h,000h,000h,000h,000h,000h	; ae46  ................ !"#$!%&'()'*+,-........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,02eh,02fh,02fh,030h,02fh,030h,031h,032h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,034h,009h,018h,000h,000h,000h,000h,000h	; ae6e  .........//0/01233333333333333334.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; ae96  ........................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,035h,036h,037h,038h,039h,03ah,03bh,037h,03ch,039h,03dh,03eh,03fh,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; aebe  ..........56789:.7<9=>?.................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; aee6  ........................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,03ch,03bh,040h,03ch,009h,041h,036h,03eh,03bh,009h,037h,03bh,03dh,042h,039h,037h,043h,009h,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; af0e  ..........<.@<.A6>..7.=B97C.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,044h,036h,045h,046h,03eh,03bh,03ch,039h,036h,037h,047h,009h,03ch,03bh,045h,046h,03bh,042h,03dh,03ch,048h,042h,03bh,009h,018h,000h,000h,000h,000h,000h	; af36  ..........D6EF>.<967G.<.EF.B=<HB........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,03ah,039h,038h,038h,03bh,042h,03bh,037h,03ch,039h,03dh,03eh,009h,042h,03bh,03dh,044h,041h,039h,037h,043h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; af5e  ..........:988.B.7<9=>.B.=DA97C.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,044h,042h,039h,03ch,039h,044h,03dh,03eh,009h,03eh,03bh,049h,03bh,03eh,047h,009h,038h,039h,037h,03dh,03eh,009h,009h,009h,018h,000h,000h,000h,000h,000h	; af86  ..........DB9<9D=>.>.I.>G.897=>.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,044h,036h,048h,037h,03ch,03ah,036h,04ah,037h,009h,036h,037h,009h,040h,044h,041h,03bh,03ah,048h,03eh,03bh,047h,009h,009h,018h,000h,000h,000h,000h,000h	; afae  ..........D6H7<:6J7.67.@DA.:H>.G........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,03dh,03eh,03eh,009h,048h,037h,039h,03ch,040h,009h,03bh,049h,03dh,044h,048h,03dh,03ch,03bh,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; afd6  ..........=>>.H79<@..I=DH=<.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,03dh,048h,040h,03ch,042h,03dh,03eh,039h,03dh,037h,009h,037h,03bh,04bh,048h,040h,04ch,04dh,04eh,04fh,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; affe  ..........=H@<B=>9=7.7.KH@LMNO..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,03ch,041h,03bh,042h,045h,03dh,03eh,009h,042h,048h,037h,03dh,04ah,03dh,050h,009h,009h,009h,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; b026  ..........<A.BE=>.BH7=J=P...............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,045h,03dh,050h,009h,044h,03dh,048h,040h,03bh,009h,044h,036h,037h,03ch,039h,037h,03bh,037h,03ch,03dh,03eh,009h,009h,009h,018h,000h,000h,000h,000h,000h	; b04e  ..........E=P.D=H@..D67<97.7<=>.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,03ah,03bh,040h,03ch,042h,048h,044h,03ch,039h,036h,037h,047h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; b076  ..........:.@<BHD<967G..................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; b09e  ........................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; b0c6  ........................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; b0ee  ........................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,018h,000h,000h,000h,000h,000h	; b116  ........................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,051h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,052h,018h,000h,000h,000h,000h,000h	; b13e  ........QRRRRRRRRRRRRRRRRRRRRRRRRR......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,053h,000h,000h,000h,000h,000h	; b166  .........SSSSSSSSSSSSSSSSSSSSSSSSSS.....

; ======================================================================
; CODIGO 0xb18e..0xb278  (234 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- La noticia del final ---
; ----------------------------------------------------------------------
noticia:		; El periodico del dia siguiente, con el nombre del jugador
	di			;b18e
	call borra_pantalla		;b18f   ; borra_pantalla: Apaga, borra la pagina y los sprites
	ld a,(0f3dfh)		;b192   ; 0xF3DF RG0SAV
	and 0f1h		;b195
	or 008h		;b197   ; R#0: SCREEN 6
	ld c,000h		;b199   ; R#0
	ld b,a			;b19b
	call vdp_reg		;b19c   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ld de,00000h		;b19f   ; fondo negro
	ld a,000h		;b1a2   ; rojo y azul 0x00
	call paleta		;b1a4   ; paleta: El color D
	ld de,00104h		;b1a7   ; color 1, gris
	ld a,044h		;b1aa   ; rojo y azul 0x44
	call paleta		;b1ac   ; paleta: El color D
	ld de,00307h		;b1af   ; color 3, blanco
	ld a,077h		;b1b2   ; rojo y azul 0x77
	call paleta		;b1b4   ; paleta: El color D
	ld hl,0c331h		;b1b7   ; 0xC331 nombre del jugador
	ld b,011h		;b1ba   ; hay nombre?
L_B1BC:
	ld a,(hl)			;b1bc
	inc hl			;b1bd
	or a			;b1be
	jr nz,L_B1C5		;b1bf
	djnz L_B1BC		;b1c1
	jr L_B1FA		;b1c3   ; sin nombre, se queda el texto de siempre
L_B1C5:
	ld hl,0c331h		;b1c5   ; aqui quiere meter el nombre en la noticia
	ld de,0ba91h		;b1c8   ; pero escribe en la ROM: no cambia nada
	ld bc,00011h		;b1cb
	ldir		;b1ce
	ld hl,0c341h		;b1d0   ; y otra vez, sin los espacios del final
	ld b,011h		;b1d3   ; desde el final
L_B1D5:
	ld a,(hl)			;b1d5
	dec hl			;b1d6
	cp 020h		;b1d7
	jr z,L_B1DD		;b1d9
	djnz L_B1D5		;b1db
L_B1DD:
	inc hl			;b1dd
	ld de,0bcf7h		;b1de
	ld c,000h		;b1e1
L_B1E3:
	ld a,(hl)			;b1e3
	inc hl			;b1e4
	ld (de),a			;b1e5   ; tambien en la ROM
	inc de			;b1e6
	inc c			;b1e7
	inc b			;b1e8
	ld a,b			;b1e9
	cp 011h		;b1ea
	jr c,L_B1E3		;b1ec
L_B1EE:
	ld a,c			;b1ee
	cp 011h		;b1ef   ; rellena hasta 17
	jr nc,L_B1FA		;b1f1
	ld a,020h		;b1f3
	ld (de),a			;b1f5
	inc de			;b1f6
	inc c			;b1f7
	jr L_B1EE		;b1f8
L_B1FA:
	call enciende		;b1fa   ; enciende: Pantalla y sprites a la vista
	call cabecera		;b1fd   ; cabecera: La cabecera del periodico, dibujada
	ld hl,01418h		;b200   ; debajo de la cabecera
	ld de,0becah		;b203   ; el titular
L_B206:
	ld a,(de)			;b206
	inc de			;b207
	or a			;b208
	jp m,L_B211		;b209
	call letra_noticia		;b20c   ; letra_noticia: Una letra de la noticia
	jr L_B206		;b20f
L_B211:
	ld de,0ba66h		;b211   ; la columna de la izquierda
	ld a,01eh		;b214   ; 30 letras por linea
	ld hl,01802h		;b216
	call columna_noticia		;b219   ; columna_noticia: Pinta A letras por linea y 20 lineas desde DE
	ld a,01eh		;b21c   ; la segunda sigue donde acaba la primera
	ld hl,01842h		;b21e
	call columna_noticia		;b221   ; columna_noticia: Pinta A letras por linea y 20 lineas desde DE
	ld a,(0c30dh)		;b224   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	cp 059h		;b227   ; 'Y': la imprime
	call z,imprime_pantalla		;b229   ; imprime_pantalla: La noticia a la impresora, punto a punto
L_B22C:
	call lee_teclas		;b22c   ; lee_teclas: Deja en 0xC30D la tecla recien pulsada
	ld a,(0c30dh)		;b22f   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	cp 00dh		;b232   ; espera RETURN o boton
	jr nz,L_B22C		;b234
	di			;b236
	call borra_pantalla		;b237   ; borra_pantalla: Apaga, borra la pagina y los sprites
	call enciende		;b23a   ; enciende: Pantalla y sprites a la vista
	ld hl,0b278h		;b23d   ; la despedida
	call texto_noticia		;b240   ; texto_noticia: Direccion y cadena acabada en 0
	ei			;b243
	ld hl,0c2eah		;b244   ; 0xC2EA reloj: sube cada 4 cuadros
	ld a,(hl)			;b247   ; 0xC2EA reloj: sube cada 4 cuadros
	add a,03ch		;b248   ; 60 cuadros
L_B24A:
	cp (hl)			;b24a
	jr nz,L_B24A		;b24b
	di			;b24d
	ld a,(0f3dfh)		;b24e   ; 0xF3DF RG0SAV
	and 0f1h		;b251   ; vuelve al SCREEN 5
	or 006h		;b253
	ld c,000h		;b255   ; R#0
	ld b,a			;b257
	call vdp_reg		;b258   ; vdp_reg: Escribe B en el registro C del VDP y guarda copia
	call paleta_juego		;b25b   ; paleta_juego: La paleta de siempre
	ei			;b25e
	ld a,(0c2e0h)		;b25f   ; 0xC2E0 0xFF: noticia del final; 0xF0: la clave ONNIJ
	cp 0f0h		;b262   ; se entro con la clave ONNIJ?
L_B264:
	jr nz,L_B264		;b264   ; si no, se queda aqui para siempre
	xor a			;b266
	ld (0c30dh),a		;b267   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld (0c2e0h),a		;b26a   ; 0xC2E0 0xFF: noticia del final; 0xF0: la clave ONNIJ
	ld a,022h		;b26d   ; otra vez la portada
	ld (0c307h),a		;b26f   ; 0xC307 texto o paso en curso
	ld a,002h		;b272
	ld (0c37eh),a		;b274   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	ret			;b277

; ----------------------------------------------------------------------
; DATOS s_despedida: Direccion de la VRAM y "Good-Bye."
;   0xb278..0xb283  (11 bytes)
DATA_s_despedida:
	defb 030h,030h,047h,06fh,06fh,064h,02dh,042h,079h,065h,000h	; b278  00Good-Bye.

; ======================================================================
; CODIGO 0xb283..0xb37e  (251 bytes)
; ======================================================================


columna_noticia:		; Pinta A letras por linea y 20 lineas desde DE
	ld (0c7cch),a		;b283   ; 0xC7CC letras por linea
	ld a,014h		;b286   ; 20 lineas
L_B288:
	ld (0c7cbh),a		;b288   ; 0xC7CB lineas que faltan
	push hl			;b28b
	ld a,(0c7cch)		;b28c   ; 0xC7CC letras por linea
L_B28F:
	ld (0c7cah),a		;b28f   ; 0xC7CA letras que faltan
	ld a,(de)			;b292
	inc de			;b293
	cp 00dh		;b294   ; salto de linea
	jr z,L_B2AA		;b296
	cp 0ffh		;b298   ; fin
	jr z,L_B2B6		;b29a
	or a			;b29c   ; 0: un hueco
	jr nz,L_B2A1		;b29d
	ld a,020h		;b29f   ; un espacio
L_B2A1:
	call letra_noticia		;b2a1   ; letra_noticia: Una letra de la noticia
	ld a,(0c7cah)		;b2a4   ; 0xC7CA letras que faltan
	dec a			;b2a7
	jr nz,L_B28F		;b2a8
L_B2AA:
	pop hl			;b2aa
	ld bc,00400h		;b2ab   ; 8 lineas mas abajo
	add hl,bc			;b2ae
	ld a,(0c7cbh)		;b2af   ; 0xC7CB lineas que faltan
	dec a			;b2b2
	jr nz,L_B288		;b2b3
	ret			;b2b5
L_B2B6:
	pop hl			;b2b6
	ret			;b2b7
cabecera:		; La cabecera del periodico, dibujada
	ld de,0b39eh		;b2b8   ; d_cabecera: La cabecera del periodico, comprimida
	ld hl,0c800h		;b2bb
	call abre_cabecera		;b2be   ; abre_cabecera: 0x55 y n
	ld hl,00018h		;b2c1   ; 40 columnas x 5
	ld de,0c800h		;b2c4
	ld a,005h		;b2c7   ; cinco filas
L_B2C9:
	ld (0c7c8h),a		;b2c9   ; 0xC7C8 filas que faltan
	ld a,028h		;b2cc
L_B2CE:
	ld (0c7c9h),a		;b2ce   ; 0xC7C9 columnas que faltan
	call pieza_cabecera		;b2d1   ; pieza_cabecera: Una pieza de 8 x 8
	ld a,(0c7c9h)		;b2d4   ; 0xC7C9 columnas que faltan
	dec a			;b2d7
	jr nz,L_B2CE		;b2d8
	ld bc,003b0h		;b2da   ; ocho lineas mas abajo, al margen
	add hl,bc			;b2dd
	ld a,(0c7c8h)		;b2de   ; 0xC7C8 filas que faltan
	dec a			;b2e1
	jr nz,L_B2C9		;b2e2
	ret			;b2e4
abre_cabecera:		; 0x55 y n: n ceros; 0xAA: fin
	ld a,(de)			;b2e5
	inc de			;b2e6
	cp 0aah		;b2e7   ; fin
	ret z			;b2e9
	cp 055h		;b2ea   ; ceros
	jr nz,L_B2F8		;b2ec
	ld a,(de)			;b2ee
	ld b,a			;b2ef
	inc de			;b2f0
L_B2F1:
	ld (hl),000h		;b2f1
	inc hl			;b2f3
	djnz L_B2F1		;b2f4
	jr abre_cabecera		;b2f6   ; abre_cabecera: 0x55 y n
L_B2F8:
	ld (hl),a			;b2f8
	inc hl			;b2f9
	jr abre_cabecera		;b2fa   ; abre_cabecera: 0x55 y n
pieza_cabecera:		; Una pieza de 8 x 8
	ld a,008h		;b2fc   ; ocho lineas
L_B2FE:
	ex af,af'			;b2fe
	call vram_escribe		;b2ff   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld a,(de)			;b302
	inc de			;b303
	call byte_doble		;b304   ; byte_doble: Cada bit, dos puntos
	ld a,080h		;b307   ; 128 bytes: la linea de abajo
	add a,l			;b309
	ld l,a			;b30a
	jr nc,L_B30E		;b30b
	inc h			;b30d   ; con su acarreo
L_B30E:
	ex af,af'			;b30e   ; la cuenta de lineas
	dec a			;b30f
	jr nz,L_B2FE		;b310   ; otra
	ld bc,0fc02h		;b312   ; 0x400 lineas atras y 2 bytes a la derecha: la letra siguiente
	add hl,bc			;b315
	ret			;b316
byte_doble:		; Cada bit, dos puntos
	push af			;b317
	rrca			;b318   ; el nibble alto
	rrca			;b319
	rrca			;b31a
	rrca			;b31b
	call nibble_cabecera		;b31c   ; nibble_cabecera: De cuatro bits a cuatro puntos de 2 colores
	pop af			;b31f
nibble_cabecera:		; De cuatro bits a cuatro puntos de 2 colores
	and 00fh		;b320
	ld bc,0b37eh		;b322   ; t_nibble_cabecera: Color 1 y 0
	add a,c			;b325   ; BC + A
	ld c,a			;b326
	jr nc,L_B32A		;b327
	inc b			;b329   ; con su acarreo
L_B32A:
	ld a,(bc)			;b32a
	jp 0f300h		;b32b   ; OUT (datos del VDP), A
texto_noticia:		; Direccion y cadena acabada en 0
	ld e,(hl)			;b32e   ; DE = la palabra
	inc hl			;b32f
	ld d,(hl)			;b330
	inc hl			;b331
	ex de,hl			;b332
L_B333:
	ld a,(de)			;b333
	or a			;b334
	ret z			;b335   ; 0: nada que hacer
	inc de			;b336
	call letra_noticia		;b337   ; letra_noticia: Una letra de la noticia
	jr L_B333		;b33a
letra_noticia:		; Una letra de la noticia
	push de			;b33c
	sub 020h		;b33d   ; del espacio
	ex de,hl			;b33f
	ld l,a			;b340
	ld h,000h		;b341   ; a 16 bits
	add hl,hl			;b343   ; x 2
	add hl,hl			;b344   ; x 4
	add hl,hl			;b345   ; x 8: bytes por letra
	ld bc,0b78eh		;b346   ; las letras
	add hl,bc			;b349
	ex de,hl			;b34a
	ld a,008h		;b34b
L_B34D:
	ex af,af'			;b34d
	call vram_escribe		;b34e   ; vram_escribe: Prepara la VRAM para escribir en HL
	ld a,(de)			;b351
	inc de			;b352
	call byte_letra		;b353   ; byte_letra: Los dos nibbles de una linea
	ld a,080h		;b356   ; 128 bytes: la linea de abajo
	add a,l			;b358
	ld l,a			;b359
	jr nc,L_B35D		;b35a
	inc h			;b35c   ; con su acarreo
L_B35D:
	ex af,af'			;b35d   ; la cuenta de lineas
	dec a			;b35e
	jr nz,L_B34D		;b35f   ; otra
	ld bc,0fc02h		;b361   ; 0x400 lineas atras y 2 bytes a la derecha: la letra siguiente
	add hl,bc			;b364
	pop de			;b365
	ret			;b366
byte_letra:		; Los dos nibbles de una linea
	push af			;b367
	call nibble_letra		;b368   ; nibble_letra: De cuatro bits a cuatro puntos
	pop af			;b36b
	rrca			;b36c
	rrca			;b36d
	rrca			;b36e
	rrca			;b36f
nibble_letra:		; De cuatro bits a cuatro puntos
	and 00fh		;b370
	ld bc,0b38eh		;b372   ; t_nibble_letra: Color 3 y 0
	add a,c			;b375   ; BC + A
	ld c,a			;b376
	jr nc,L_B37A		;b377
	inc b			;b379   ; con su acarreo
L_B37A:
	ld a,(bc)			;b37a
	jp 0f300h		;b37b   ; OUT (datos del VDP), A

; ----------------------------------------------------------------------
; DATOS t_nibble_cabecera: Color 1 y 0
;   0xb37e..0xb38e  (16 bytes)
DATA_t_nibble_cabecera:
	defb 000h,001h,004h,005h,010h,011h,014h,015h,040h,041h,044h,045h,050h,051h,054h,055h	; b37e  ........@ADEPQTU

; ----------------------------------------------------------------------
; DATOS t_nibble_letra: Color 3 y 0
;   0xb38e..0xb39e  (16 bytes)
DATA_t_nibble_letra:
	defb 000h,0c0h,030h,0f0h,00ch,0cch,03ch,0fch,003h,0c3h,033h,0f3h,00fh,0cfh,03fh,0ffh	; b38e  ..0...<...3...?.

; ----------------------------------------------------------------------
; DATOS d_cabecera: La cabecera del periodico, comprimida
;   0xb39e..0xb78e  (1008 bytes)
DATA_d_cabecera:
	defb 055h,027h,001h,055h,006h,07fh,0ffh,055h,006h,001h,0ffh,055h,006h,084h,08ch,055h	; b39e  U'.U...U...U...U
	defb 01ah,006h,01eh,01ch,01eh,00fh,00fh,055h,005h,002h,006h,08fh,055h,005h,001h,003h	; b3ae  .......U....U...
	defb 007h,055h,007h,080h,055h,01eh,010h,030h,055h,007h,001h,055h,007h,080h,055h,01eh	; b3be  .U..U..0U..U..U.
	defb 008h,018h,055h,026h,007h,01fh,055h,006h,007h,00fh,055h,007h,080h,055h,01eh,020h	; b3ce  ..U&..U...U..U.
	defb 060h,055h,024h,001h,055h,001h,001h,055h,005h,065h,055h,001h,096h,055h,005h,089h	; b3de  `U$.U..U.eU..U..
	defb 055h,001h,046h,055h,009h,003h,003h,055h,002h,001h,003h,003h,003h,083h,055h,001h	; b3ee  U.FU...U......U.
	defb 061h,0e3h,0c3h,0c3h,083h,083h,0fch,055h,001h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,01ch	; b3fe  a......U........
	defb 01ch,01ch,01ch,01dh,01dh,01ch,01ch,055h,003h,0e0h,0f0h,078h,038h,038h,055h,003h	; b40e  .......U...x88U.
	defb 01eh,07fh,0f7h,0e3h,0e3h,055h,005h,080h,080h,080h,00fh,00fh,00fh,00fh,00fh,01fh	; b41e  .....U..........
	defb 07fh,07fh,09fh,087h,083h,083h,083h,083h,083h,083h,08fh,0c3h,0c1h,0c1h,0c1h,0c1h	; b42e  ................
	defb 0c1h,0c1h,0c0h,0e0h,0e0h,0e0h,0e1h,0e3h,0e3h,0e3h,055h,003h,0fch,0feh,0cfh,087h	; b43e  ..........U.....
	defb 087h,055h,003h,003h,006h,00eh,00eh,00eh,055h,003h,0ech,0f8h,055h,002h,078h,070h	; b44e  .U......U...U.xp
	defb 070h,070h,073h,077h,075h,070h,070h,003h,001h,055h,001h,08fh,0c7h,0e3h,0e1h,0e1h	; b45e  ppswupp..U......
	defb 0c0h,080h,055h,001h,007h,08fh,0cbh,0c1h,0c1h,055h,003h,00eh,09fh,0d7h,0c3h,0c3h	; b46e  ..U......U......
	defb 055h,003h,003h,007h,087h,087h,087h,055h,003h,078h,03ch,01eh,00eh,00eh,038h,038h	; b47e  U......U.x<...88
	defb 038h,07eh,0fch,038h,038h,038h,055h,003h,007h,013h,031h,070h,070h,055h,003h,083h	; b48e  8~.888U...1ppU..
	defb 0c7h,0e5h,0e0h,0e0h,055h,003h,087h,0cfh,0ebh,0e1h,0e1h,055h,004h,080h,0c0h,0c0h	; b49e  ....U......U....
	defb 0c0h,02fh,007h,003h,003h,003h,01fh,03fh,023h,097h,0c3h,0c1h,0c1h,0c1h,0c1h,0c1h	; b4ae  ./.....?#.......
	defb 0c1h,0c0h,0e0h,0e0h,0e0h,0e0h,0e1h,0e3h,0e3h,055h,003h,03ch,09eh,08fh,087h,087h	; b4be  .........U.<....
	defb 055h,003h,00fh,01bh,038h,038h,039h,055h,003h,0b1h,0e3h,055h,002h,0e0h,0e0h,0e0h	; b4ce  U...889U...U....
	defb 0e0h,0f8h,0f0h,0e0h,0e0h,0e0h,055h,00ch,034h,055h,001h,032h,055h,005h,0bdh,055h	; b4de  ......U.4U.2U..U
	defb 001h,0ceh,055h,005h,020h,055h,001h,0c0h,055h,001h,001h,055h,001h,001h,055h,001h	; b4ee  ..U. U..U..U..U.
	defb 001h,055h,003h,04ch,055h,001h,0b4h,055h,001h,095h,055h,003h,063h,055h,001h,0cch	; b4fe  .U.LU..U..U.cU..
	defb 055h,001h,099h,055h,005h,080h,055h,005h,003h,003h,003h,001h,055h,004h,083h,083h	; b50e  U..U..U.....U...
	defb 0c3h,0e0h,0f0h,07fh,03fh,00fh,0c0h,0c0h,080h,055h,001h,01fh,0ffh,0f8h,0f0h,01ch	; b51e  ....?....U......
	defb 01ch,01ch,01ch,01ch,03eh,01ch,008h,038h,038h,038h,038h,038h,038h,038h,070h,0e6h	; b52e  ....>..8888888p.
	defb 0ech,0f8h,0e0h,0e1h,07bh,03eh,01ch,055h,004h,080h,055h,003h,067h,007h,007h,007h	; b53e  ....{>.U..U.g...
	defb 007h,003h,001h,055h,001h,083h,083h,083h,083h,0c3h,0e5h,0f8h,0f0h,0c1h,0c1h,0c1h	; b54e  ...U............
	defb 0c1h,0e1h,0f1h,0ffh,07eh,0e3h,0e3h,0e3h,0e3h,0c3h,083h,001h,055h,001h,087h,087h	; b55e  ....~.......U...
	defb 087h,087h,087h,0c7h,0f3h,0e1h,00fh,00fh,007h,055h,002h,080h,0e7h,0cdh,0fch,0fch	; b56e  .........U......
	defb 09ch,01ch,01ch,01ch,0b8h,0f0h,070h,070h,070h,070h,070h,078h,070h,021h,0e1h,0e1h	; b57e  ......pppppxp!..
	defb 0e1h,0e1h,0e1h,0e1h,0e0h,0c0h,0c1h,0c1h,0c1h,0c1h,0c1h,0e3h,0f1h,078h,0c3h,0c3h	; b58e  .............x..
	defb 0c3h,0c3h,0c3h,0e3h,0c1h,080h,087h,087h,087h,087h,087h,0c7h,0e3h,0c1h,00eh,00eh	; b59e  ................
	defb 00eh,00eh,00eh,08eh,0ceh,0eeh,038h,038h,038h,038h,038h,03ch,01eh,00fh,070h,070h	; b5ae  ......88888<..pp
	defb 070h,070h,070h,078h,03ch,01eh,0e0h,0e0h,0e0h,0e0h,0e0h,0c1h,080h,055h,001h,0e1h	; b5be  pppx<........U..
	defb 0e1h,0e1h,0e1h,0e1h,0f1h,0e0h,040h,0c0h,0c0h,0c0h,0c0h,0c0h,0e0h,0f0h,060h,003h	; b5ce  ......@.......`.
	defb 003h,003h,003h,00fh,01bh,003h,003h,0c1h,0c1h,0c1h,0c1h,0d1h,0dbh,0cfh,0c3h,0e3h	; b5de  ................
	defb 0e3h,0e3h,0e3h,0e3h,0c3h,081h,055h,001h,087h,087h,087h,087h,087h,0c6h,0e4h,0f0h	; b5ee  ......U.........
	defb 03fh,03fh,01eh,055h,003h,01eh,037h,0f0h,0f0h,070h,070h,070h,070h,0e0h,0c0h,0e0h	; b5fe  ??.U..7..pppp...
	defb 0e0h,0e0h,0e0h,0e0h,0f0h,078h,03ch,055h,008h,039h,055h,001h,03bh,055h,001h,033h	; b60e  .....x<U.9U..U.3
	defb 055h,003h,09eh,055h,001h,099h,055h,001h,0b7h,055h,003h,060h,055h,001h,090h,055h	; b61e  U..U..U..U.`U..U
	defb 001h,030h,055h,00ah,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h	; b62e  .0U..U..U..U..U.
	defb 0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,001h,001h,055h,005h,0ffh,0e0h,055h,006h	; b63e  .U..U..U..U...U.
	defb 0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh	; b64e  .U..U..U..U..U..
	defb 055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,003h,004h,055h,005h	; b65e  U..U..U..U....U.
	defb 0ffh,080h,055h,006h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,003h,003h,055h,003h	; b66e  ..U..U..U..U..U.
	defb 0ffh,00eh,00eh,006h,0cch,0f8h,055h,002h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h	; b67e  ......U..U..U..U
	defb 007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,003h,003h,003h,003h,003h,002h,055h,001h	; b68e  ..U..U........U.
	defb 0ffh,0c0h,0c0h,0c0h,080h,055h,003h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h	; b69e  .....U..U..U..U.
	defb 0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh	; b6ae  .U..U..U..U..U..
	defb 055h,007h,0ffh,055h,001h,017h,015h,017h,055h,001h,0ffh,055h,003h,070h,072h,012h	; b6be  U..U....U..U.pr.
	defb 055h,001h,0ffh,055h,004h,080h,080h,055h,001h,0ffh,055h,003h,015h,01dh,015h,055h	; b6ce  U..U...U..U....U
	defb 001h,0ffh,055h,003h,0c2h,042h,0d2h,055h,001h,0ffh,055h,003h,0c0h,040h,040h,055h	; b6de  ..U..B.U..U..@@U
	defb 001h,0ffh,055h,004h,02dh,055h,002h,0ffh,055h,004h,020h,055h,002h,0ffh,055h,007h	; b6ee  ..U.-U..U. U..U.
	defb 0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh	; b6fe  .U..U..U..U..U..
	defb 055h,007h,0ffh,055h,007h,0ffh,055h,003h,005h,007h,005h,055h,001h,0ffh,055h,003h	; b70e  U..U..U....U..U.
	defb 06ah,04eh,06ah,055h,001h,0ffh,055h,003h,0d9h,095h,0d9h,055h,001h,0ffh,055h,003h	; b71e  jNjU..U....U..U.
	defb 0d4h,0c8h,048h,055h,001h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h	; b72e  ..HU..U..U..U..U
	defb 007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h,007h	; b73e  ..U..U..U..U..U.
	defb 0ffh,055h,004h,001h,055h,002h,0ffh,055h,004h,094h,055h,002h,0ffh,055h,004h,06ah	; b74e  .U..U..U..U..U.j
	defb 055h,002h,0ffh,055h,004h,0c0h,055h,002h,0ffh,055h,007h,0ffh,055h,007h,0ffh,055h	; b75e  U..U..U..U..U..U
	defb 007h,0ffh,055h,003h,003h,055h,001h,003h,055h,001h,0ffh,055h,003h,0b9h,091h,039h	; b76e  ..U..U..U..U...9
	defb 055h,001h,0ffh,055h,003h,080h,055h,001h,080h,055h,001h,0ffh,055h,007h,0ffh,0aah	; b77e  U..U..U..U..U...

; ----------------------------------------------------------------------
; DATOS t_letras_noticia: 91 letras de 8 x 8
;   0xb78e..0xba66  (728 bytes)
DATA_t_letras_noticia:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b78e  ........
	defb 008h,008h,008h,008h,000h,000h,008h,000h	; b796  ........
	defb 024h,024h,024h,000h,000h,000h,000h,000h	; b79e  $$$.....
	defb 014h,014h,03eh,014h,03eh,014h,014h,000h	; b7a6  ..>.>...
	defb 008h,03ch,00ah,01ch,028h,01eh,008h,000h	; b7ae  .<..(...
	defb 000h,023h,013h,008h,004h,032h,031h,000h	; b7b6  .#...21.
	defb 008h,014h,014h,004h,02ah,012h,02ch,000h	; b7be  ....*.,.
	defb 008h,008h,004h,000h,000h,000h,000h,000h	; b7c6  ........
	defb 010h,008h,004h,004h,004h,008h,010h,000h	; b7ce  ........
	defb 004h,008h,010h,010h,010h,008h,004h,000h	; b7d6  ........
	defb 008h,02ah,01ch,03eh,01ch,02ah,008h,000h	; b7de  .*.>.*..
	defb 000h,008h,008h,03eh,008h,008h,000h,000h	; b7e6  ...>....
	defb 000h,000h,000h,000h,000h,008h,008h,004h	; b7ee  ........
	defb 000h,000h,000h,03eh,000h,000h,000h,000h	; b7f6  ...>....
	defb 000h,000h,000h,000h,000h,00ch,00ch,000h	; b7fe  ........
	defb 000h,020h,010h,008h,004h,002h,001h,000h	; b806  . ......
	defb 01ch,022h,032h,02ah,026h,022h,01ch,000h	; b80e  ."2*&"..
	defb 00ch,008h,008h,008h,008h,008h,03eh,000h	; b816  ......>.
	defb 01ch,022h,020h,018h,004h,022h,03eh,000h	; b81e  ." ..">.
	defb 01ch,022h,020h,018h,020h,022h,01ch,000h	; b826  ." . "..
	defb 010h,018h,014h,012h,03fh,010h,038h,000h	; b82e  ....?.8.
	defb 03eh,022h,002h,01eh,020h,022h,01ch,000h	; b836  >".. "..
	defb 01ch,022h,002h,01eh,022h,022h,01ch,000h	; b83e  ."..""..
	defb 03eh,022h,010h,008h,008h,008h,008h,000h	; b846  >"......
	defb 01ch,022h,022h,01ch,022h,022h,01ch,000h	; b84e  ."".""..
	defb 01ch,022h,022h,03ch,020h,022h,01ch,000h	; b856  .""< "..
	defb 000h,000h,008h,000h,000h,008h,000h,000h	; b85e  ........
	defb 000h,000h,008h,000h,000h,008h,008h,004h	; b866  ........
	defb 030h,008h,004h,002h,004h,008h,030h,000h	; b86e  0.....0.
	defb 000h,000h,03eh,000h,03eh,000h,000h,000h	; b876  ..>.>...
	defb 006h,008h,010h,020h,010h,008h,006h,000h	; b87e  ... ....
	defb 01ch,022h,020h,010h,008h,000h,008h,000h	; b886  ." .....
	defb 01eh,021h,02dh,033h,01dh,001h,03eh,000h	; b88e  .!-3..>.
	defb 008h,014h,022h,03eh,022h,022h,077h,000h	; b896  ..">""w.
	defb 01fh,022h,022h,01eh,022h,022h,01fh,000h	; b89e  ."".""..
	defb 01ch,022h,002h,002h,002h,022h,01ch,000h	; b8a6  ."..."..
	defb 01fh,022h,022h,022h,022h,022h,01fh,000h	; b8ae  ."""""..
	defb 03fh,022h,00ah,00eh,00ah,022h,03fh,000h	; b8b6  ?"..."?.
	defb 03fh,022h,012h,01eh,012h,002h,007h,000h	; b8be  ?"......
	defb 01ch,022h,002h,072h,022h,022h,01ch,000h	; b8c6  .".r""..
	defb 077h,022h,022h,03eh,022h,022h,077h,000h	; b8ce  w"">""w.
	defb 01ch,008h,008h,008h,008h,008h,01ch,000h	; b8d6  ........
	defb 038h,010h,010h,010h,011h,011h,00eh,000h	; b8de  8.......
	defb 063h,012h,00ah,006h,00ah,012h,067h,000h	; b8e6  c.....g.
	defb 007h,002h,002h,002h,002h,022h,03fh,000h	; b8ee  ....."?.
	defb 063h,036h,02ah,02ah,022h,022h,077h,000h	; b8f6  c6**""w.
	defb 023h,026h,02ah,032h,022h,022h,077h,000h	; b8fe  #&*2""w.
	defb 01ch,022h,022h,022h,022h,022h,01ch,000h	; b906  ."""""..
	defb 01fh,022h,022h,01eh,002h,002h,007h,000h	; b90e  ."".....
	defb 01eh,021h,021h,021h,029h,011h,02eh,000h	; b916  .!!!)...
	defb 01fh,022h,022h,01eh,012h,022h,077h,000h	; b91e  ."".."w.
	defb 01eh,031h,001h,01eh,020h,023h,01eh,000h	; b926  .1.. #..
	defb 07fh,049h,008h,008h,008h,008h,01ch,000h	; b92e  .I......
	defb 077h,022h,022h,022h,022h,022h,01ch,000h	; b936  w"""""..
	defb 077h,022h,022h,022h,022h,014h,008h,000h	; b93e  w""""...
	defb 063h,022h,022h,02ah,02ah,036h,022h,000h	; b946  c""**6".
	defb 063h,022h,014h,008h,014h,022h,063h,000h	; b94e  c"..."c.
	defb 077h,022h,022h,014h,008h,008h,01ch,000h	; b956  w"".....
	defb 03eh,022h,010h,008h,004h,022h,03eh,000h	; b95e  >"...">.
	defb 01eh,002h,002h,002h,002h,002h,01eh,000h	; b966  ........
	defb 000h,001h,002h,004h,008h,010h,020h,000h	; b96e  ...... .
	defb 01eh,010h,010h,010h,010h,010h,01eh,000h	; b976  ........
	defb 008h,014h,022h,000h,000h,000h,000h,000h	; b97e  ..".....
	defb 000h,000h,000h,000h,000h,000h,000h,07fh	; b986  ........
	defb 004h,008h,010h,000h,000h,000h,000h,000h	; b98e  ........
	defb 000h,000h,00eh,010h,01eh,011h,02eh,000h	; b996  ........
	defb 003h,002h,01ah,026h,022h,026h,01bh,000h	; b99e  ...&"&..
	defb 000h,000h,01ch,022h,002h,022h,01ch,000h	; b9a6  ..."."..
	defb 060h,020h,02ch,032h,022h,032h,06ch,000h	; b9ae  ` ,2"2l.
	defb 000h,000h,01ch,022h,03eh,002h,03ch,000h	; b9b6  ...">.<.
	defb 018h,024h,004h,01eh,004h,004h,00eh,000h	; b9be  .$......
	defb 000h,000h,02ch,032h,032h,02ch,020h,01eh	; b9c6  ..,22, .
	defb 003h,002h,01ah,026h,022h,022h,077h,000h	; b9ce  ...&""w.
	defb 008h,000h,00ch,008h,008h,008h,01ch,000h	; b9d6  ........
	defb 020h,000h,030h,020h,020h,020h,022h,01ch	; b9de   .0   ".
	defb 003h,002h,032h,012h,00ah,016h,023h,000h	; b9e6  ..2...#.
	defb 00ch,008h,008h,008h,008h,008h,01ch,000h	; b9ee  ........
	defb 000h,000h,01fh,02ah,02ah,02ah,02bh,000h	; b9f6  ...***+.
	defb 000h,000h,01bh,026h,022h,022h,023h,000h	; b9fe  ...&""#.
	defb 000h,000h,01ch,022h,022h,022h,01ch,000h	; ba06  ..."""..
	defb 000h,000h,01bh,026h,026h,01ah,002h,003h	; ba0e  ...&&...
	defb 000h,000h,06ch,032h,032h,02ch,020h,060h	; ba16  ..l22, `
	defb 000h,000h,01bh,026h,002h,002h,007h,000h	; ba1e  ...&....
	defb 000h,000h,03ch,002h,01ch,020h,01eh,000h	; ba26  ..<.. ..
	defb 004h,004h,01fh,004h,004h,024h,018h,000h	; ba2e  .....$..
	defb 000h,000h,067h,022h,022h,032h,06ch,000h	; ba36  ..g""2l.
	defb 000h,000h,067h,022h,022h,014h,008h,000h	; ba3e  ..g""...
	defb 000h,000h,063h,02ah,02ah,02ah,036h,000h	; ba46  ..c***6.
	defb 000h,000h,063h,014h,008h,014h,063h,000h	; ba4e  ..c...c.
	defb 000h,000h,067h,022h,022h,03ch,020h,01eh	; ba56  ..g""< .
	defb 000h,000h,03eh,012h,008h,024h,03eh,000h	; ba5e  ..>..$>.

; ----------------------------------------------------------------------
; DATOS s_noticia: El texto de la noticia
;   0xba66..0xbeca  (1124 bytes)
DATA_s_noticia:
	defb 020h,057h,041h,053h,048h,049h,04eh,047h,054h,04fh,04eh,020h,02dh,020h,054h,068h	; ba66   WASHINGTON - Th
	defb 065h,020h,020h,050h,06fh,073h,074h,020h,020h,068h,061h,073h,020h,020h,06ch,065h	; ba76  e  Post  has  le
	defb 061h,072h,06eh,065h,064h,020h,074h,068h,061h,074h,020h,061h,06eh,020h,061h,06eh	; ba86  arned that an an
	defb 06fh,06eh,079h,06dh,06fh,075h,073h,020h,068h,065h,072h,06fh,068h,061h,073h,020h	; ba96  onymous herohas
	defb 075h,073h,065h,064h,020h,061h,020h,068h,06fh,06dh,065h,020h,063h,06fh,06dh,070h	; baa6  used a home comp
	defb 075h,074h,065h,072h,020h,074h,06fh,020h,020h,020h,075h,06eh,063h,06fh,076h,065h	; bab6  uter to   uncove
	defb 072h,020h,061h,020h,073h,065h,072h,069h,06fh,075h,073h,020h,074h,068h,072h,065h	; bac6  r a serious thre
	defb 061h,074h,020h,074h,06fh,020h,020h,020h,077h,06fh,072h,06ch,064h,020h,073h,065h	; bad6  at to   world se
	defb 063h,075h,072h,069h,074h,079h,02eh,020h,045h,076h,069h,064h,065h,06eh,063h,065h	; bae6  curity. Evidence
	defb 020h,077h,061h,073h,020h,020h,064h,065h,06ch,069h,076h,065h,072h,065h,064h,020h	; baf6   was  delivered
	defb 074h,06fh,020h,020h,046h,020h,042h,020h,049h,020h,020h,061h,067h,065h,06eh,074h	; bb06  to  F B I  agent
	defb 073h,020h,020h,020h,065h,078h,070h,06fh,073h,069h,06eh,067h,020h,061h,020h,073h	; bb16  s   exposing a s
	defb 065h,063h,072h,065h,074h,020h,070h,06ch,061h,06eh,020h,077h,068h,069h,063h,068h	; bb26  ecret plan which
	defb 020h,020h,063h,06fh,075h,06ch,064h,020h,068h,061h,076h,065h,020h,072h,065h,073h	; bb36    could have res
	defb 075h,06ch,074h,065h,064h,020h,069h,06eh,00dh,064h,020h,069h,020h,073h,020h,061h	; bb46  ulted in.d i s a
	defb 020h,073h,020h,074h,020h,065h,020h,072h,02eh,00dh,020h,049h,074h,020h,061h,070h	; bb56   s t e r.. It ap
	defb 070h,065h,061h,072h,073h,020h,020h,074h,068h,061h,074h,020h,020h,04dh,061h,067h	; bb66  pears  that  Mag
	defb 06dh,061h,02ch,04ch,074h,064h,02eh,020h,068h,061h,064h,020h,062h,065h,065h,06eh	; bb76  ma,Ltd. had been
	defb 020h,064h,072h,069h,06ch,06ch,069h,06eh,067h,020h,074h,068h,072h,06fh,075h,067h	; bb86   drilling throug
	defb 068h,020h,074h,068h,065h,020h,065h,061h,072h,074h,068h,027h,073h,020h,020h,063h	; bb96  h the earth's  c
	defb 072h,075h,073h,074h,020h,069h,06eh,020h,061h,06eh,020h,061h,074h,074h,065h,06dh	; bba6  rust in an attem
	defb 070h,074h,020h,020h,074h,06fh,020h,074h,061h,070h,020h,074h,068h,065h,020h,074h	; bbb6  pt  to tap the t
	defb 065h,06dh,070h,065h,072h,061h,074h,075h,072h,065h,020h,064h,069h,066h,066h,065h	; bbc6  emperature diffe
	defb 02dh,020h,072h,065h,06eh,074h,069h,061h,06ch,020h,062h,065h,074h,077h,065h,065h	; bbd6  - rential betwee
	defb 06eh,020h,074h,068h,065h,020h,073h,075h,072h,066h,061h,063h,065h,020h,020h,020h	; bbe6  n the surface
	defb 061h,06eh,064h,020h,06dh,061h,067h,06dh,061h,020h,06ch,061h,079h,065h,072h,073h	; bbf6  and magma layers
	defb 02eh,020h,020h,04eh,06fh,074h,020h,020h,06fh,06eh,06ch,079h,020h,020h,063h,06fh	; bc06  .  Not  only  co
	defb 075h,06ch,064h,020h,074h,068h,069h,073h,020h,068h,061h,076h,065h,020h,020h,06ch	; bc16  uld this have  l
	defb 065h,064h,020h,020h,074h,06fh,020h,020h,061h,06eh,020h,020h,075h,06eh,06ch,069h	; bc26  ed  to  an  unli
	defb 06dh,069h,074h,065h,064h,020h,065h,06eh,065h,072h,067h,079h,020h,073h,06fh,075h	; bc36  mited energy sou
	defb 072h,063h,065h,020h,061h,06eh,064h,020h,020h,020h,063h,065h,072h,074h,061h,069h	; bc46  rce and   certai
	defb 06eh,020h,077h,06fh,072h,06ch,064h,020h,064h,06fh,06dh,069h,06eh,061h,074h,069h	; bc56  n world dominati
	defb 06fh,06eh,02ch,020h,062h,075h,074h,020h,073h,063h,069h,065h,06eh,074h,069h,073h	; bc66  on, but scientis
	defb 074h,073h,020h,062h,065h,06ch,069h,065h,076h,065h,020h,074h,068h,061h,074h,020h	; bc76  ts believe that
	defb 061h,020h,020h,020h,020h,020h,06dh,069h,073h,063h,061h,06ch,063h,075h,06ch,061h	; bc86  a     miscalcula
	defb 074h,069h,06fh,06eh,020h,020h,063h,06fh,075h,06ch,064h,020h,068h,061h,076h,065h	; bc96  tion  could have
	defb 020h,020h,020h,020h,074h,072h,069h,067h,067h,065h,072h,065h,064h,020h,074h,068h	; bca6      triggered th
	defb 065h,072h,06dh,061h,06ch,020h,072h,075h,06eh,061h,077h,061h,079h,02ch,020h,020h	; bcb6  ermal runaway,
	defb 020h,020h,072h,065h,073h,075h,06ch,074h,069h,06eh,067h,020h,069h,06eh,020h,074h	; bcc6    resulting in t
	defb 068h,065h,020h,064h,065h,073h,074h,072h,075h,063h,074h,069h,06fh,06eh,020h,020h	; bcd6  he destruction
	defb 06fh,066h,020h,061h,020h,063h,06fh,06eh,074h,069h,06eh,065h,06eh,074h,02eh,00dh	; bce6  of a continent..
	defb 020h,054h,068h,069h,073h,020h,043h,06fh,06dh,070h,075h,074h,065h,072h,057h,068h	; bcf6   This ComputerWh
	defb 069h,07ah,020h,020h,020h,020h,067h,061h,069h,06eh,065h,064h,020h,020h,061h,063h	; bd06  iz    gained  ac
	defb 063h,065h,073h,073h,020h,074h,06fh,020h,074h,068h,065h,020h,063h,06fh,06dh,070h	; bd16  cess to the comp
	defb 061h,06eh,079h,027h,073h,00dh,063h,06fh,06dh,070h,075h,074h,065h,072h,020h,073h	; bd26  any's.computer s
	defb 079h,073h,074h,065h,06dh,02ch,061h,06eh,064h,020h,064h,069h,073h,063h,06fh,076h	; bd36  ystem,and discov
	defb 065h,072h,02dh,020h,065h,064h,020h,061h,020h,06eh,065h,074h,077h,06fh,072h,06bh	; bd46  er- ed a network
	defb 020h,075h,073h,065h,064h,020h,074h,06fh,020h,063h,06fh,06eh,074h,072h,06fh,06ch	; bd56   used to control
	defb 020h,020h,072h,06fh,062h,06fh,074h,020h,06dh,065h,073h,073h,065h,06eh,067h,065h	; bd66    robot messenge
	defb 072h,073h,02eh,00dh,041h,06ch,074h,068h,06fh,075h,067h,068h,020h,064h,065h,074h	; bd76  rs..Although det
	defb 061h,069h,06ch,073h,020h,061h,072h,065h,020h,073h,074h,069h,06ch,06ch,00dh,073h	; bd86  ails are still.s
	defb 06bh,065h,074h,063h,068h,079h,020h,061h,074h,020h,074h,068h,069h,073h,020h,074h	; bd96  ketchy at this t
	defb 069h,06dh,065h,02ch,020h,069h,074h,00dh,061h,070h,070h,065h,061h,072h,073h,020h	; bda6  ime, it.appears
	defb 074h,068h,061h,074h,020h,06fh,06eh,065h,020h,06fh,066h,020h,074h,068h,065h,00dh	; bdb6  that one of the.
	defb 072h,06fh,062h,06fh,074h,073h,020h,077h,061h,073h,020h,075h,073h,065h,064h,020h	; bdc6  robots was used
	defb 074h,06fh,020h,067h,061h,074h,068h,065h,072h,00dh,065h,076h,069h,064h,065h,06eh	; bdd6  to gather.eviden
	defb 063h,065h,020h,06fh,06eh,020h,04dh,061h,067h,06dh,061h,02ch,04ch,074h,064h,02eh	; bde6  ce on Magma,Ltd.
	defb 061h,06eh,064h,020h,069h,074h,073h,020h,073h,065h,063h,072h,065h,074h,020h,070h	; bdf6  and its secret p
	defb 06ch,061h,06eh,02eh,020h,020h,054h,068h,069h,073h,020h,065h,076h,069h,064h,065h	; be06  lan.  This evide
	defb 06eh,063h,065h,020h,020h,020h,061h,069h,064h,065h,064h,020h,074h,068h,065h,020h	; be16  nce   aided the
	defb 046h,042h,049h,020h,069h,06eh,020h,061h,076h,065h,072h,074h,069h,06eh,067h,020h	; be26  FBI in averting
	defb 061h,020h,020h,020h,077h,06fh,072h,06ch,064h,077h,069h,064h,065h,020h,063h,061h	; be36  a   worldwide ca
	defb 074h,061h,073h,074h,072h,06fh,070h,068h,065h,02eh,00dh,020h,053h,06fh,075h,072h	; be46  tastrophe.. Sour
	defb 063h,065h,073h,020h,069h,06eh,064h,069h,063h,061h,074h,065h,020h,074h,068h,061h	; be56  ces indicate tha
	defb 074h,020h,073h,065h,076h,065h,072h,061h,06ch,06dh,061h,06ah,06fh,072h,020h,048h	; be66  t severalmajor H
	defb 06fh,020h,06ch,020h,06ch,020h,079h,020h,077h,020h,06fh,020h,06fh,064h,020h,073h	; be76  o l l y w o od s
	defb 074h,075h,064h,069h,06fh,073h,020h,069h,06eh,074h,065h,072h,065h,073h,074h,065h	; be86  tudios intereste
	defb 064h,020h,069h,06eh,020h,073h,065h,063h,075h,072h,069h,06eh,067h,020h,054h,056h	; be96  d in securing TV
	defb 020h,061h,06eh,064h,020h,06dh,06fh,076h,069h,065h,020h,072h,069h,067h,068h,074h	; bea6   and movie right
	defb 073h,020h,077h,069h,06ch,06ch,020h,028h,063h,06fh,06eh,074h,069h,06eh,075h,065h	; beb6  s will (continue
	defb 064h,029h,020h,0ffh	; bec6

; ----------------------------------------------------------------------
; DATOS s_titular: "COMPUTER WHIZ HELPS FBI SAVE WORLD"
;   0xbeca..0xbeed  (35 bytes)
DATA_s_titular:
	defb 043h,04fh,04dh,050h,055h,054h,045h,052h,020h,057h,048h,049h,05ah,020h,048h,045h	; beca  COMPUTER WHIZ HE
	defb 04ch,050h,053h,020h,046h,042h,049h,020h,053h,041h,056h,045h,020h,057h,04fh,052h	; beda  LPS FBI SAVE WOR
	defb 04ch,044h,0ffh	; beea

; ======================================================================
; CODIGO 0xbeed..0xbf8a  (157 bytes)
; ======================================================================


imprime_pantalla:		; La noticia a la impresora, punto a punto
	ld de,0bf8ah		;beed   ; espacio entre lineas
	call imprime		;bef0   ; imprime: La cadena de DE, hasta el 0
	ld de,0bf97h		;bef3   ; la cadena de 0xBF97
	call imprime		;bef6   ; imprime: La cadena de DE, hasta el 0
	ld hl,00000h		;bef9
	ld e,034h		;befc   ; 52 pasadas de cuatro lineas
L_BEFE:
	push de			;befe
	ld a,e			;beff
	srl a		;bf00
	jr c,L_BF10		;bf02
	sub 014h		;bf04   ; en dos de ellas sobra un avance
	cp 002h		;bf06   ; las pasadas 40 y 42
	jr nc,L_BF10		;bf08
	ld de,0bf97h		;bf0a   ; la cadena de 0xBF97
	call imprime		;bf0d   ; imprime: La cadena de DE, hasta el 0
L_BF10:
	ld de,0bf90h		;bf10   ; modo grafico, 512 bytes
	call imprime		;bf13   ; imprime: La cadena de DE, hasta el 0
	ld d,080h		;bf16   ; 128 bytes de la VRAM
L_BF18:
	push hl			;bf18
	call lee_cuatro_lineas		;bf19   ; lee_cuatro_lineas: Un byte de cada una de las cuatro lineas
	call cuatro_golpes		;bf1c   ; cuatro_golpes: Los cuatro puntos del byte
	pop hl			;bf1f
	inc hl			;bf20
	dec d			;bf21
	jp nz,L_BF18		;bf22
	ld de,0bf97h		;bf25   ; la cadena de 0xBF97
	call imprime		;bf28   ; imprime: La cadena de DE, hasta el 0
	ld bc,00180h		;bf2b   ; ya lleva una linea: tres mas
	add hl,bc			;bf2e
	pop de			;bf2f
	dec e			;bf30
	jp nz,L_BEFE		;bf31
	ld de,0bf97h		;bf34   ; la cadena de 0xBF97
	call imprime		;bf37   ; imprime: La cadena de DE, hasta el 0
	ret			;bf3a
lee_cuatro_lineas:		; Un byte de cada una de las cuatro lineas
	push bc			;bf3b
	push de			;bf3c
	ld bc,00080h		;bf3d   ; 128 bytes por linea
	ld de,0c7cdh		;bf40   ; 0xC7CD 4 bytes para la impresora
	call vram_leer		;bf43   ; vram_leer: Prepara la VRAM para leer de HL
	call 0f303h		;bf46   ; el de la primera
	ld (de),a			;bf49
	inc de			;bf4a
	add hl,bc			;bf4b
	call vram_leer		;bf4c   ; vram_leer: Prepara la VRAM para leer de HL
	call 0f303h		;bf4f   ; el de la segunda
	ld (de),a			;bf52
	inc de			;bf53
	add hl,bc			;bf54
	call vram_leer		;bf55   ; vram_leer: Prepara la VRAM para leer de HL
	call 0f303h		;bf58   ; el de la tercera
	ld (de),a			;bf5b
	inc de			;bf5c
	add hl,bc			;bf5d
	call vram_leer		;bf5e   ; vram_leer: Prepara la VRAM para leer de HL
	call 0f303h		;bf61   ; el de la cuarta
	ld (de),a			;bf64
	inc de			;bf65
	add hl,bc			;bf66
	pop de			;bf67
	pop bc			;bf68
	ret			;bf69
cuatro_golpes:		; Los cuatro puntos del byte
	call dos_golpes		;bf6a   ; dos_golpes: Entra dos veces en la de abajo
dos_golpes:		; Entra dos veces en la de abajo
	call un_golpe		;bf6d   ; un_golpe: Un punto de cada linea, en vertical
un_golpe:		; Un punto de cada linea, en vertical
	ld hl,0c7cdh		;bf70   ; 0xC7CD 4 bytes para la impresora
	ld b,004h		;bf73   ; cuatro lineas
L_BF75:
	srl c		;bf75   ; dos agujas por linea
	srl c		;bf77
	rlc (hl)		;bf79
	rlc (hl)		;bf7b
	jr nc,L_BF83		;bf7d   ; punto encendido
	ld a,c			;bf7f
	or 0c0h		;bf80   ; los dos de arriba
	ld c,a			;bf82
L_BF83:
	inc hl			;bf83
	djnz L_BF75		;bf84
	ld a,c			;bf86
	jp 000a5h		;bf87   ; BIOS LPTOUT - Sends one character to printer | LPTOUT

; ----------------------------------------------------------------------
; DATOS s_impresora: ESC T 12; ESC S 0512; salto de linea con cinco espacios
;   0xbf8a..0xbfa0  (22 bytes)
DATA_s_impresora:
	defb 00eh,01bh,054h,031h,032h,000h,01bh,053h,030h,035h,031h,032h,000h,00dh,00ah,020h	; bf8a  ..T12..S0512...
	defb 020h,020h,020h,020h,020h,000h	; bf9a

; ======================================================================
; CODIGO 0xbfa0..0xbfe1  (65 bytes)
; ======================================================================


imprime:		; La cadena de DE, hasta el 0
	ld a,(de)			;bfa0
	or a			;bfa1
	ret z			;bfa2   ; 0: nada que hacer
	inc de			;bfa3
	call 000a5h		;bfa4   ; BIOS LPTOUT - Sends one character to printer | LPTOUT
	jr imprime		;bfa7   ; imprime: La cadena de DE, hasta el 0
lee_casilla:		; Copia a 0xC7D1 la casilla HL del mapa del mundo (banco 6)
	ld b,0ffh		;bfa9
	ld de,00028h		;bfab   ; 40 por fila
	or a			;bfae   ; sin acarreo
L_BFAF:
	sbc hl,de		;bfaf
	inc b			;bfb1
	jr nc,L_BFAF		;bfb2
	add hl,de			;bfb4
	ld h,b			;bfb5   ; fila x 640
	add hl,hl			;bfb6
	ld c,000h		;bfb7
	srl b		;bfb9
	rr c		;bfbb
	add hl,bc			;bfbd
	ld bc,06560h		;bfbe   ; el mapa, en b06:6560
	add hl,bc			;bfc1
	ld de,0c7d1h		;bfc2   ; 0xC7D1 una casilla del mapa (16 bytes)
	ld a,006h		;bfc5   ; el banco 0x6
	ld (06000h),a		;bfc7   ; mapper: ventana 0x4000
	ld b,008h		;bfca   ; 8 lineas de 2 bytes
L_BFCC:
	ld a,(hl)			;bfcc
	ld (de),a			;bfcd
	inc de			;bfce
	inc hl			;bfcf
	ld a,(hl)			;bfd0
	ld (de),a			;bfd1
	inc de			;bfd2
	ld a,04fh		;bfd3   ; 80 bytes por linea
	add a,l			;bfd5   ; HL + A
	ld l,a			;bfd6
	jr nc,L_BFDA		;bfd7
	inc h			;bfd9   ; con su acarreo
L_BFDA:
	djnz L_BFCC		;bfda
	xor a			;bfdc   ; el banco 0
	ld (06000h),a		;bfdd   ; mapper: vuelve el codigo a 0x4000
	ret			;bfe0

; ----------------------------------------------------------------------
; DATOS sobra_BFE1: 31 bytes que no lee nadie
;   0xbfe1..0xc000  (31 bytes)
DATA_sobra_BFE1:
	defb 040h,050h,099h,022h,000h,002h,002h,069h,0aeh,009h,080h,00ah,021h,029h,097h,048h	; bfe1  @P."...i....!).H
	defb 063h,00ch,00ah,008h,081h,011h,0f4h,085h,047h,00dh,03ah,025h,000h,042h,004h	; bff1  c.......G.:%.B.
