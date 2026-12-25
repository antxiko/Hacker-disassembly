; ==========================================================================
; Hacker - Activision / Pony Canyon - MSX2 - MegaROM de 128 KB (ASCII 16 KB) - banco 00
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la entrada, 0x4010; nada mas
;   0x4000..0x4010  (16 bytes)

; ----------------------------------------------------------------------
; ===== BANCO 0: siempre en 0x4000, menos cuando se asoma un banco de dibujos. El terminal, los espias, el robot, el mapa, los sonidos y la portada =====
; ----------------------------------------------------------------------
DATA_cabecera:
	defb 041h,042h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............

; ======================================================================
; CODIGO 0x4010..0x41c8  (440 bytes)
; ======================================================================


entrada:		; Lo que llama la BIOS: busca las ranuras y salta al banco 1
	di			;4010
	ld sp,0f37fh		;4011   ; la pila, justo debajo de la RAM de la BIOS
	call pagina_2		;4014   ; pagina_2: El cartucho tambien en 0x8000, y la ranura de la RAM
	jp 08003h		;4017   ; b01 arranca: Viene de b00
pagina_2:		; El cartucho tambien en 0x8000, y la ranura de la RAM
	call ranura_del_cartucho		;401a   ; ranura_del_cartucho: La de la pagina 1
	ld (0c000h),a		;401d   ; 0xC000 ranura del cartucho en la pagina 1
	ld h,080h		;4020
	call 00024h		;4022   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ld a,001h		;4025   ; el banco 1, en 0x8000; ya no se mueve
	ld (07000h),a		;4027
	call ranura_de_la_ram		;402a   ; ranura_de_la_ram: La de la pagina 3, que es donde esta la RAM
	ld (0c001h),a		;402d   ; 0xC001 ranura de la RAM en la pagina 1
	ret			;4030
ranura_del_cartucho:		; La de la pagina 1
	call 00138h		;4031   ; BIOS RSLREG - Reads the primary slot register | RSLREG
	rrca			;4034   ; bits 2 y 3
	rrca			;4035
	and 003h		;4036   ; dos bits: la ranura
	ld c,a			;4038
	ld hl,0fcc1h		;4039   ; esta ampliada?
	add a,l			;403c   ; HL + A
	ld l,a			;403d
	jr nc,L_4041		;403e
	inc h			;4040   ; con su acarreo
L_4041:
	ld a,c			;4041
	or (hl)			;4042
	ret p			;4043   ; no: basta la primaria
	ld c,a			;4044
	inc hl			;4045   ; la copia del registro de subranuras
	inc hl			;4046
	inc hl			;4047
	inc hl			;4048
	ld a,(hl)			;4049
	and 00ch		;404a   ; la de la pagina 1
	or c			;404c   ; F000SSPP, como lo quiere ENASLT
	ret			;404d
ranura_de_la_ram:		; La de la pagina 3, que es donde esta la RAM
	call 00138h		;404e   ; BIOS RSLREG - Reads the primary slot register | RSLREG
	rlca			;4051   ; bits 6 y 7
	rlca			;4052
	and 003h		;4053
	ld c,a			;4055
	ld hl,0fcc1h		;4056   ; esta ampliada?
	add a,l			;4059   ; HL + A
	ld l,a			;405a
	jr nc,L_405E		;405b
	inc h			;405d   ; con su acarreo
L_405E:
	ld a,c			;405e
	or (hl)			;405f
	ret p			;4060   ; no
	ld c,a			;4061
	inc hl			;4062
	inc hl			;4063
	inc hl			;4064
	inc hl			;4065
	ld a,(hl)			;4066
	rlca			;4067   ; la de la pagina 3
	rlca			;4068
	rlca			;4069
	rlca			;406a
	and 00ch		;406b
	or c			;406d   ; F000SSPP
	ret			;406e

; ----------------------------------------------------------------------
; --- El terminal: 0xC307 dice que texto se escribe y que se espera detras ---
; ----------------------------------------------------------------------
terminal:		; Escribe una letra del texto en curso; DE es por donde va
	ld a,(0c307h)		;406f   ; 0xC307 texto o paso en curso
	cp 022h		;4072   ; 0x22: la portada
	jp z,portada		;4074   ; portada: Letreros, dibujo, tres voces y tres colores que corren
	ld a,(0c2ebh)		;4077   ; una letra por cuadro como mucho
	or a			;407a
	ret nz			;407b
	ld a,(0c307h)		;407c   ; 0xC307 texto o paso en curso
	cp 011h		;407f   ; el del accidente
	jr nz,L_4089		;4081
	ld a,e			;4083
	sub 0a6h		;4084   ; al llegar al "accidente"
	call z,suena_alarma		;4086   ; suena la alarma
L_4089:
	ld a,(0c32bh)		;4089   ; 0xC32B espera entre letras
	or a			;408c
	jr z,L_4095		;408d
	sub 004h		;408f   ; cuatro cuadros menos
	ld (0c32bh),a		;4091   ; 0xC32B espera entre letras
	ret			;4094
L_4095:
	ld hl,0c307h		;4095   ; 0xC307 texto o paso en curso
	ld a,(hl)			;4098   ; 0xC307 texto o paso en curso
	cp 00ch		;4099   ; el del diagnostico
	jr nz,L_40B0		;409b
	ld a,e			;409d
	cp 004h		;409e   ; en su cuarta letra
	jr nz,L_40B0		;40a0
	ld a,(0c2efh)		;40a2   ; 0xC2EF 1: hubo un fallo en la prueba del laser
	or a			;40a5   ; si hubo un fallo con el laser
	jr z,L_40B0		;40a6
	ld (hl),021h		;40a8   ; hay que repetir la prueba
	xor a			;40aa   ; el texto, desde el principio
	ld e,a			;40ab
	ld d,a			;40ac
	ld (0c2efh),a		;40ad   ; 0xC2EF 1: hubo un fallo en la prueba del laser
L_40B0:
	ld a,(hl)			;40b0
	cp 004h		;40b1   ; el de la clave rechazada
	jr nz,L_4106		;40b3
	ld a,d			;40b5
	cp 000h		;40b6   ; hasta el final de la cuenta atras
	jr nz,L_40D4		;40b8
	ld a,e			;40ba
	cp 0d8h		;40bb
	jr nz,L_40D4		;40bd
	ld a,007h		;40bf   ; rojo y azul 0x07
	ld de,00000h		;40c1   ; el fondo vuelve a azul
	di			;40c4
	call 083adh		;40c5   ; b01 paleta: El color D
	ei			;40c8
	call calla		;40c9   ; callado
	call 0a942h		;40cc   ; y borrada
	ld de,000d9h		;40cf   ; y sigue
	jr L_4106		;40d2
L_40D4:
	push hl			;40d4
	ld hl,00094h		;40d5   ; el trozo de la basura: letras 0x95 a 0xD7
	or a			;40d8   ; sin acarreo
	sbc hl,de		;40d9
	pop hl			;40db
	jr nc,L_4106		;40dc
	push hl			;40de
	ld hl,000d8h		;40df
	or a			;40e2   ; sin acarreo
	sbc hl,de		;40e3
	pop hl			;40e5
	jr c,L_4106		;40e6
	push de			;40e8
	call 082eeh		;40e9   ; el fondo, de un color al azar en cada letra
	and 007h		;40ec   ; azul
	ld d,a			;40ee
	call 082eeh		;40ef   ; b01 azar: Un numero al azar en L
	and 007h		;40f2   ; verde
	ld e,a			;40f4
	call 082eeh		;40f5   ; b01 azar: Un numero al azar en L
	and 070h		;40f8   ; rojo
	or d			;40fa
	ld d,000h		;40fb   ; el fondo
	di			;40fd
	call 083adh		;40fe   ; b01 paleta: El color D
	ei			;4101
	call ruido_basura		;4102   ; y un ruido al azar
	pop de			;4105
L_4106:
	ld a,(0c307h)		;4106   ; 0xC307 texto o paso en curso
	add a,a			;4109   ; la direccion del texto
	ld hl,04539h		;410a   ; t_textos: Los 34 textos del terminal
	add a,l			;410d   ; HL + A
	ld l,a			;410e
	jr nc,L_4112		;410f
	inc h			;4111   ; con su acarreo
L_4112:
	ld a,(hl)			;4112   ; la direccion
	inc hl			;4113
	ld h,(hl)			;4114   ; de la tabla
	ld l,a			;4115
	add hl,de			;4116   ; + por donde va
	ld a,(hl)			;4117
	cp 0ffh		;4118   ; 0xFF: se ha acabado
	jr z,fin_del_texto		;411a   ; fin_del_texto: Ya esta escrito
	xor a			;411c   ; las teclas de antes no valen
	ld (0c30dh),a		;411d   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld a,(hl)			;4120
	or a			;4121
	jr z,L_4136		;4122   ; el 0 y el espacio salen sin esperar
	cp 020h		;4124   ; 0x20: espacio
	jr z,L_4136		;4126
	ld a,(0c2dfh)		;4128   ; 0xC2DF 0xFF: textos deprisa; lo ponen AUSTRALIA, TITLE y la prueba del laser
	or a			;412b
	jp m,L_4135		;412c   ; desde la prueba del laser, o con AUSTRALIA o TITLE, tampoco se espera
	ld a,(0c2eah)		;412f   ; 0xC2EA reloj: sube cada 4 cuadros
	and 003h		;4132   ; si no, una letra cada 4 cuadros
	ret nz			;4134
L_4135:
	ld a,(hl)			;4135
L_4136:
	cp 080h		;4136   ; una pausa
	jr z,L_413E		;4138
	cp 0fch		;413a   ; pausa larga
	jr nz,L_4143		;413c
L_413E:
	ld (0c32bh),a		;413e   ; 0xC32B espera entre letras
	jr L_415D		;4141
L_4143:
	inc hl			;4143   ; la letra siguiente, por si es una marca sonora
	ld h,(hl)			;4144
	ld l,a			;4145
	ld (0c30fh),hl		;4146   ; 0xC30F letra que se pinta
	cp 07fh		;4149   ; un borrado
	jr nz,L_4152		;414b
	ld a,001h		;414d   ; para que el borrado no se pase
	ld (0c2f5h),a		;414f   ; 0xC2F5 letras escritas
L_4152:
	call calla		;4152   ; cada letra corta lo que suene
	push de			;4155
	call 0a59bh		;4156   ; b01 escribe_letra: La letra de 0xC30F en el cursor
	call suena_letra		;4159   ; suena_letra: El golpe de cada letra
	pop de			;415c
L_415D:
	inc de			;415d   ; y su marca, si la lleva
	ld a,(0c310h)		;415e   ; 0xC310 la siguiente: por si es una marca sonora
	cp 0deh		;4161   ; 0xDE: sonora
	jr z,L_4168		;4163
	cp 0dfh		;4165   ; 0xDF: semisonora
	ret nz			;4167
L_4168:
	inc de			;4168
	ret			;4169
fin_del_texto:		; Ya esta escrito: que se espera ahora
	ld a,(0c307h)		;416a   ; 0xC307 texto o paso en curso
	cp 022h		;416d   ; la portada
	jp z,a_la_portada		;416f   ; a_la_portada: Fase del terminal y texto 0x22
	cp 020h		;4172   ; 0x20: fallo del laser
	jr nz,L_4180		;4174
	ld a,(0c2f6h)		;4176   ; 0xC2F6 texto al que se vuelve
	ld (0c307h),a		;4179   ; vuelve al texto de la prueba
	ld de,00003h		;417c   ; ya empezado
	ret			;417f
L_4180:
	sub 007h		;4180   ; 7 a 0x0B: las cinco pruebas del laser
	cp 005h		;4182   ; 0x0C en adelante no
	jr nc,$+78		;4184
	ld a,(0c373h)		;4186   ; 0xC373 mando: un 0 en cada direccion o boton
	and 010h		;4189   ; dispara el boton
	ret nz			;418b
	call suena_disparo		;418c   ; suena_disparo: El laser de la prueba
	ld a,080h		;418f   ; pausa
	ld (0c32bh),a		;4191   ; 0xC32B espera entre letras
	ld a,(0c307h)		;4194   ; 0xC307 texto o paso en curso
	sub 007h		;4197
	add a,a			;4199   ; la X y la Y de su blanco
	ld hl,041c8h		;419a   ; t_blancos: X e Y de los cinco blancos del laser
	add a,l			;419d   ; HL + A
	ld l,a			;419e
	jr nc,L_41A2		;419f
	inc h			;41a1   ; con su acarreo
L_41A2:
	ld a,(0c2f0h)		;41a2   ; 0xC2F0 mira del laser, X
	sub (hl)			;41a5   ; a menos de 14 puntos en X
	cp 00eh		;41a6
	jr nc,L_41B4		;41a8
	inc hl			;41aa
	ld a,(0c2f1h)		;41ab   ; 0xC2F1 mira del laser, Y
	sub (hl)			;41ae   ; y en Y
	cp 00eh		;41af
	jp c,siguiente_texto		;41b1   ; acierto: el siguiente
L_41B4:
	ld a,(0c307h)		;41b4   ; 0xC307 texto o paso en curso
	ld (0c2f6h),a		;41b7   ; fallo: el aviso
	ld a,020h		;41ba   ; "laser desajustado"
	ld (0c307h),a		;41bc   ; 0xC307 texto o paso en curso
	ld de,00000h		;41bf
	ld a,001h		;41c2   ; hay que repetir
	ld (0c2efh),a		;41c4   ; 0xC2EF 1: hubo un fallo en la prueba del laser
	ret			;41c7

; ----------------------------------------------------------------------
; DATOS t_blancos: X e Y de los cinco blancos del laser
;   0x41c8..0x41d2  (10 bytes)
DATA_t_blancos:
	defb 058h,046h	; 41c8
	defb 08bh,05ch	; 41ca
	defb 05ah,059h	; 41cc
	defb 02eh,082h	; 41ce
	defb 03dh,060h	; 41d0

; ======================================================================
; CODIGO 0x41d2..0x434a  (376 bytes)
; ======================================================================


ajusta_hora:		; Texto 0x0E: izquierda y derecha mueven la hora, el boton la deja fija
	ld a,(0c307h)		;41d2   ; 0xC307 texto o paso en curso
	cp 00eh		;41d5   ; el texto de la hora
	jr nz,repite_prueba		;41d7   ; repite_prueba: 0x21
	ld a,(0c2f2h)		;41d9   ; 0xC2F2 hora (0 a 47, de media en media)
	ld c,a			;41dc
	ld a,(0c373h)		;41dd   ; 0xC373 mando: un 0 en cada direccion o boton
	and 004h		;41e0   ; izquierda
	jr nz,L_41EC		;41e2
	inc c			;41e4
	ld a,c			;41e5
	cp 030h		;41e6   ; 48 medias horas
	jr c,L_41EC		;41e8
	ld c,000h		;41ea   ; da la vuelta
L_41EC:
	ld a,(0c373h)		;41ec   ; 0xC373 mando: un 0 en cada direccion o boton
	and 008h		;41ef   ; derecha
	jr nz,L_41F9		;41f1
	dec c			;41f3
	jp p,L_41F9		;41f4
	ld c,02fh		;41f7   ; da la vuelta por el otro lado
L_41F9:
	ld a,c			;41f9
	ld (0c2f2h),a		;41fa   ; 0xC2F2 hora (0 a 47, de media en media)
	push de			;41fd
	call cambia_hora		;41fe   ; repinta los relojes y las columnas que cambian
	pop de			;4201
	ld c,000h		;4202
	ld a,(0c373h)		;4204   ; 0xC373 mando: un 0 en cada direccion o boton
	cp 00fh		;4207   ; solo el boton
	jr z,L_4211		;4209
	cp 01fh		;420b   ; nada
	jr z,L_4218		;420d
	ld c,001h		;420f   ; suena mientras se mueve
L_4211:
	ld a,c			;4211
	ld (0c2ech),a		;4212   ; 0xC2EC sonido del panel: 0 y 1 suenan
	call suena_panel		;4215   ; suena_panel: Segun 0xC2EC
L_4218:
	ld a,(0c373h)		;4218   ; 0xC373 mando: un 0 en cada direccion o boton
	and 010h		;421b   ; el boton
	jp z,siguiente_texto		;421d   ; siguiente_texto: Pasa al texto que sigue
	ret			;4220
repite_prueba:		; 0x21: otra vez desde las ordenes
	ld a,(0c307h)		;4221   ; 0xC307 texto o paso en curso
	cp 021h		;4224   ; "prueba acabada con fallos"
	jr nz,espera_return		;4226   ; espera_return: Los textos que acaban con
	ld a,006h		;4228   ; las ordenes, otra vez
	ld (0c307h),a		;422a   ; 0xC307 texto o paso en curso
	call 0a973h		;422d   ; b01 limpia_texto: Borra la parte del texto y pone el cursor en su fila
	ld hl,0c314h		;4230   ; 0xC314 fila del texto
	inc (hl)			;4233   ; 0xC314 fila del texto
	inc (hl)			;4234   ; 0xC314 fila del texto
	jp siguiente_texto		;4235   ; siguiente_texto: Pasa al texto que sigue
espera_return:		; Los textos que acaban con (RETURN)
	ld a,(0c307h)		;4238   ; 0xC307 texto o paso en curso
	ld b,006h		;423b   ; seis avisos
	ld hl,06a94h		;423d   ; los seis avisos de la partida
L_4240:
	cp (hl)			;4240
	jr z,L_4248		;4241
	inc hl			;4243
	djnz L_4240		;4244
	jr respuestas		;4246   ; respuestas: Los que esperan una respuesta
L_4248:
	ld a,(0c30dh)		;4248   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	cp 00dh		;424b   ; hace falta RETURN
	ret nz			;424d
avisos:		; Que pasa al leer cada aviso
	ld a,(0c307h)		;424e   ; 0xC307 texto o paso en curso
	cp 010h		;4251   ; el primero lleva detras las ordenes del rescate
	jr nz,vuelve_al_robot		;4253   ; vuelve_al_robot: Las casillas marcadas y no andadas se pierden
	call 0a942h		;4255   ; b01 limpia_todo: Pantalla vacia y cursor arriba
	ld a,01fh		;4258   ; las ordenes del rescate
	ld (0c307h),a		;425a   ; 0xC307 texto o paso en curso
	xor a			;425d
	ld d,a			;425e
	ld e,a			;425f
	ld (0c30dh),a		;4260   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ret			;4263
vuelve_al_robot:		; Las casillas marcadas y no andadas se pierden
	xor a			;4264
	ld (0c322h),a		;4265   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	ld (0c321h),a		;4268   ; 0xC321 0xFF: hay un aviso y el robot no anda
	ld (0c31bh),a		;426b   ; 0xC31B casillas marcadas por andar
	ld hl,(0c378h)		;426e   ; 0xC378 casilla del robot
	ld (0c376h),hl		;4271   ; la marca, donde el robot
	ld a,(0c37ah)		;4274   ; 0xC37A X del robot en el mapa
	ld (0c37bh),a		;4277   ; 0xC37B X de la marca
	ld a,(0c37ch)		;427a   ; 0xC37C Y del robot en el mapa
	ld (0c37dh),a		;427d   ; 0xC37D Y de la marca
	ld a,(0c307h)		;4280   ; 0xC307 texto o paso en curso
	ld b,a			;4283
	cp 012h		;4284   ; el de los satelites
	jr nz,L_428D		;4286
	ld a,0ffh		;4288   ; aparecen los satelites
	ld (0c2e7h),a		;428a   ; 0xC2E7 0xFF: satelites a la vista
L_428D:
	ld a,b			;428d
	cp 01dh		;428e   ; el del mapa perdido
	jr nz,L_4297		;4290
	ld a,0ffh		;4292   ; el mapa ya no se ve
	ld (0c370h),a		;4294   ; 0xC370 0xFF: el mapa ya no se ve
L_4297:
	ld a,(06a95h)		;4297   ; el 0x1C
	cp b			;429a
	jr nz,L_42A2		;429b
	ld a,0ffh		;429d   ; a ratos
	ld (0c371h),a		;429f   ; el mapa, a ratos
L_42A2:
	jp al_panel		;42a2   ; al_panel: Pinta el panel y deja el robot parado
respuestas:		; Los que esperan una respuesta
	ld a,(0c307h)		;42a5   ; 0xC307 texto o paso en curso
	cp 018h		;42a8
	jr nz,L_42BC		;42aa   ; respuesta mala: vuelve a preguntar
	ld a,(0c2f6h)		;42ac   ; 0xC2F6 texto al que se vuelve
	ld (0c307h),a		;42af   ; 0xC307 texto o paso en curso
	xor a			;42b2
	ld e,a			;42b3
	ld d,a			;42b4
	ld (0c2f5h),a		;42b5   ; 0xC2F5 letras escritas
	ld (0c30dh),a		;42b8   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ret			;42bb
L_42BC:
	ld a,(0c307h)		;42bc   ; 0xC307 texto o paso en curso
	cp 01ah		;42bf   ; tres fallos
	jr nz,L_42C6		;42c1
se_acabo:		; Otra vez a la portada
	jp a_la_portada		;42c3   ; a_la_portada: Fase del terminal y texto 0x22
L_42C6:
	ld a,(0c307h)		;42c6   ; 0xC307 texto o paso en curso
	cp 01bh		;42c9
	jr z,se_acabo		;42cb   ; demasiadas casillas
	cp 01eh		;42cd
	jr z,se_acabo		;42cf   ; un tunel prohibido
	ld a,(0c30dh)		;42d1   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	or a			;42d4
	ret z			;42d5   ; 0: nada que hacer
	cp 00dh		;42d6   ; RETURN o boton
	jp nz,tecla_en_la_respuesta		;42d8   ; letra a letra hasta RETURN
	ld a,(0c307h)		;42db   ; 0xC307 texto o paso en curso
	cp 004h		;42de   ; la entrada
	jp nc,siguiente_texto		;42e0   ; siguiente_texto: Pasa al texto que sigue
	cp 003h		;42e3   ; en la 3 ya no hay ayuda
	jr nc,mira_claves		;42e5   ; mira_claves: Las tres palabras que entiende la entrada
	ld a,(0c349h)		;42e7   ; 0xC349 lo que se escribe
	cp 048h		;42ea   ; empieza por H? Vale cualquier palabra
	jr nz,mira_claves		;42ec   ; mira_claves: Las tres palabras que entiende la entrada
	ld a,002h		;42ee   ; enseña la ayuda
	ld (0c307h),a		;42f0   ; 0xC307 texto o paso en curso
	jp siguiente_texto		;42f3   ; siguiente_texto: Pasa al texto que sigue
mira_claves:		; Las tres palabras que entiende la entrada
	push de			;42f6
	ld b,009h		;42f7   ; nueve letras
	ld de,0434ah		;42f9   ; s_claves: "AUSTRALIA", "TITLE" y "ONNIJ"
	ld hl,0c349h		;42fc   ; AUSTRALIA
L_42FF:
	ld a,(de)			;42ff
	cp (hl)			;4300
	jr nz,L_4315		;4301
	inc de			;4303
	inc hl			;4304
	djnz L_42FF		;4305
	pop de			;4307
	ld a,0ffh		;4308   ; desde ahora los textos salen deprisa
	ld (0c2dfh),a		;430a   ; 0xC2DF 0xFF: textos deprisa; lo ponen AUSTRALIA, TITLE y la prueba del laser
	ld a,00dh		;430d   ; y se salta la clave y el laser
	ld (0c307h),a		;430f   ; 0xC307 texto o paso en curso
	jp al_mapa		;4312   ; al_mapa: El texto 0x0D
L_4315:
	ld b,005h		;4315   ; cinco letras
	ld de,04353h		;4317
	ld hl,0c349h		;431a   ; TITLE
L_431D:
	ld a,(de)			;431d
	cp (hl)			;431e
	jr nz,L_4331		;431f
	inc de			;4321
	inc hl			;4322
	djnz L_431D		;4323
	pop de			;4325
	ld a,0ffh		;4326   ; textos deprisa y otra vez la portada
	ld (0c2dfh),a		;4328   ; 0xC2DF 0xFF: textos deprisa; lo ponen AUSTRALIA, TITLE y la prueba del laser
	call a_la_portada		;432b   ; a_la_portada: Fase del terminal y texto 0x22
	jp al_mapa		;432e   ; al_mapa: El texto 0x0D
L_4331:
	ld b,005h		;4331   ; cinco letras
	ld de,04358h		;4333
	ld hl,0c349h		;4336   ; ONNIJ
L_4339:
	ld a,(de)			;4339
	cp (hl)			;433a
	jr nz,$+34		;433b
	inc de			;433d
	inc hl			;433e
	djnz L_4339		;433f
	pop de			;4341
	ld a,0f0h		;4342   ; directo a la noticia del final
	ld (0c2e0h),a		;4344   ; 0xC2E0 0xFF: noticia del final; 0xF0: la clave ONNIJ
	jp al_mapa		;4347   ; al_mapa: El texto 0x0D

; ----------------------------------------------------------------------
; DATOS s_claves: "AUSTRALIA", "TITLE" y "ONNIJ"
;   0x434a..0x435d  (19 bytes)
DATA_s_claves:
	defb 041h,055h,053h,054h,052h,041h,04ch,049h,041h	; 434a  AUSTRALIA
	defb 054h,049h,054h,04ch,045h	; 4353
	defb 04fh,04eh,04eh,049h,04ah	; 4358

; ======================================================================
; CODIGO 0x435d..0x4507  (426 bytes)
; ======================================================================


clave_mala:		; Ninguna de las tres
	pop de			;435d
	ld hl,0c307h		;435e   ; 0xC307 texto o paso en curso
	ld a,(hl)			;4361   ; 0xC307 texto o paso en curso
	cp 002h		;4362   ; la segunda vez se repite el mismo aviso
	jr nz,L_4367		;4364
	dec (hl)			;4366   ; 0xC307 texto o paso en curso
L_4367:
	jp siguiente_texto		;4367   ; siguiente_texto: Pasa al texto que sigue
tecla_en_la_respuesta:		; Guarda la letra y la pinta
	cp 07fh		;436a   ; borrar
	jr z,L_439A		;436c
	ld a,(0c2f5h)		;436e   ; 0xC2F5 letras escritas
	cp 011h		;4371   ; 17 letras como mucho
	ret nc			;4373
	ld hl,0c349h		;4374   ; 0xC349 lo que se escribe
	add a,l			;4377   ; HL + A
	ld l,a			;4378
	jr nc,L_437C		;4379
	inc h			;437b   ; con su acarreo
L_437C:
	ld a,(0c30dh)		;437c   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld (hl),a			;437f
	ld a,(0c307h)		;4380   ; el nombre va ademas a su sitio
	cp 00dh		;4383   ; es el nombre
	jr nz,L_4396		;4385
	ld a,(0c2f5h)		;4387   ; 0xC2F5 letras escritas
	ld hl,0c331h		;438a   ; 0xC331 nombre del jugador
	add a,l			;438d   ; HL + A
	ld l,a			;438e
	jr nc,L_4392		;438f
	inc h			;4391   ; con su acarreo
L_4392:
	ld a,(0c30dh)		;4392   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld (hl),a			;4395
L_4396:
	ld hl,0c2f5h		;4396   ; 0xC2F5 letras escritas
	inc (hl)			;4399   ; una letra mas
L_439A:
	ld a,(0c30dh)		;439a   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld (0c30fh),a		;439d   ; 0xC30F letra que se pinta
	xor a			;43a0
	ld (0c310h),a		;43a1   ; 0xC310 la siguiente: por si es una marca sonora
	push de			;43a4
	call 0a59bh		;43a5   ; la pinta
	call suena_letra		;43a8   ; y suena
	pop de			;43ab
	xor a			;43ac
	ld (0c30dh),a		;43ad   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ret			;43b0
siguiente_texto:		; Pasa al texto que sigue
	xor a			;43b1
	ld (0c2f5h),a		;43b2   ; 0xC2F5 letras escritas
	ld e,a			;43b5
	ld d,a			;43b6
	ld (0c30dh),a		;43b7   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld hl,0c307h		;43ba   ; 0xC307 texto o paso en curso
	inc (hl)			;43bd   ; 0xC307 texto o paso en curso
	ld a,(0c307h)		;43be   ; 0xC307 texto o paso en curso
	cp 005h		;43c1   ; el modelo del robot
	jr nz,nuevas_noticias		;43c3   ; nuevas_noticias: Detras de la hora se sale al panel, con el primer texto en el mapa
	ld a,003h		;43c5   ; fase 3: el laser
	ld (0c37eh),a		;43c7   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	call 0a942h		;43ca   ; b01 limpia_todo: Pantalla vacia y cursor arriba
	call 0a973h		;43cd   ; b01 limpia_texto: Borra la parte del texto y pone el cursor en su fila
	ld hl,0c314h		;43d0   ; 0xC314 fila del texto
	inc (hl)			;43d3   ; 0xC314 fila del texto
	inc (hl)			;43d4   ; 0xC314 fila del texto
	ld a,0ffh		;43d5   ; falta el panel del laser
	ld (0c375h),a		;43d7   ; 0xC375 0xFF: falta pintar la mira
	ld a,037h		;43da   ; la mira, de salida
	ld (0c2f0h),a		;43dc   ; 0xC2F0 mira del laser, X
	ld a,050h		;43df
	ld (0c2f1h),a		;43e1   ; 0xC2F1 mira del laser, Y
	ret			;43e4
nuevas_noticias:		; Detras de la hora se sale al panel, con el primer texto en el mapa
	cp 010h		;43e5   ; la hora ya esta puesta
	jr nz,al_mapa		;43e7   ; al_mapa: El texto 0x0D
	ld a,011h		;43e9   ; el texto 0x11
	ld (0c307h),a		;43eb   ; 0xC307 texto o paso en curso
	ld a,005h		;43ee   ; orden 5: leer
	ld (0c322h),a		;43f0   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	call 0a942h		;43f3   ; b01 limpia_todo: Pantalla vacia y cursor arriba
	xor a			;43f6
	ld (0c30dh),a		;43f7   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld a,002h		;43fa   ; fase 2: el terminal
	ld (0c37eh),a		;43fc   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	ld de,00000h		;43ff
	ret			;4402
al_panel:		; Pinta el panel y deja el robot parado
	xor a			;4403
	ld (0c2f5h),a		;4404   ; 0xC2F5 letras escritas
	ld e,a			;4407
	ld a,030h		;4408   ; bajo tierra
	ld (0c323h),a		;440a   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	ld a,006h		;440d   ; sitio 6: ninguno
	ld (0c329h),a		;440f   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	ld a,0feh		;4412   ; con la pantalla apagada
	ld (0c37fh),a		;4414   ; 0xC37F protector de la pantalla
	xor a			;4417   ; fase 0
	ld (0c37eh),a		;4418   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	ld a,0ffh		;441b   ; ningun texto
	ld (0c307h),a		;441d   ; 0xC307 texto o paso en curso
	call calla		;4420   ; calla: Todo, menos los pasos si se esta leyendo el accidente
	call 0a942h		;4423   ; b01 limpia_todo: Pantalla vacia y cursor arriba
	ld a,010h		;4426   ; el panel de abajo
	call 08d3ch		;4428   ; b01 saca_dibujo: El dibujo A
	call pinta_mapa		;442b   ; pinta_mapa: Relojes y 9 x 40 casillas, claras u oscuras
	call 0a130h		;442e   ; b01 pinta_panel: El panel entero y las cuatro flechas
	call 0a6f7h		;4431   ; b01 pinta_mandos: Botones, piloto y barra PW
	call 0a58bh		;4434   ; b01 deja_vista: Decorado del sitio y fase del panel
	call 0a1edh		;4437   ; b01 pinta_vista: Lo que se ve por la ventana
	xor a			;443a
	ld (0c37fh),a		;443b   ; 0xC37F protector de la pantalla
	ld (0c2f7h),a		;443e   ; 0xC2F7 espera
	ld d,a			;4441
	ld e,a			;4442
	ld (0c322h),a		;4443   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	ret			;4446
al_mapa:		; El texto 0x0D: el mapa y el nombre
	cp 00dh		;4447   ; RETURN o boton
	jr nz,textos_laser		;4449   ; textos_laser: Del 5 al 7 el texto baja dos filas
	ld a,004h		;444b   ; fase 4: el mapa
	ld (0c37eh),a		;444d   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	ld a,0ffh		;4450   ; con la pantalla apagada
	ld (0c37fh),a		;4452   ; 0xC37F protector de la pantalla
	call 0a942h		;4455   ; b01 limpia_todo: Pantalla vacia y cursor arriba
	ld a,010h		;4458   ; el panel de abajo
	call 08d3ch		;445a   ; b01 saca_dibujo: El dibujo A
	call pinta_mapa		;445d   ; pinta_mapa: Relojes y 9 x 40 casillas, claras u oscuras
	xor a			;4460
	ld (0c2f5h),a		;4461   ; 0xC2F5 letras escritas
	ld e,a			;4464
	ld d,a			;4465
	ld (0c313h),a		;4466   ; 0xC313 columna del texto
	ld (0c314h),a		;4469   ; 0xC314 fila del texto
	ld (0c37fh),a		;446c   ; 0xC37F protector de la pantalla
	ret			;446f
textos_laser:		; Del 5 al 7 el texto baja dos filas
	ld a,(0c307h)		;4470   ; 0xC307 texto o paso en curso
	sub 005h		;4473   ; los textos 5, 6 y 7
	cp 003h		;4475
	jr nc,control_de_seguridad		;4477   ; control_de_seguridad: 0x14 a 0x17
	call 0a973h		;4479   ; b01 limpia_texto: Borra la parte del texto y pone el cursor en su fila
	ld hl,0c314h		;447c   ; 0xC314 fila del texto
	inc (hl)			;447f   ; 0xC314 fila del texto
	inc (hl)			;4480   ; 0xC314 fila del texto
control_de_seguridad:		; 0x14 a 0x17: la respuesta
	ld a,(0c307h)		;4481   ; 0xC307 texto o paso en curso
	sub 014h		;4484   ; cual de los cuatro
	cp 004h		;4486
	jr nc,control_pasado		;4488   ; control_pasado: Los satelites dan una tregua
	push de			;448a
	ld c,a			;448b
	ld hl,04535h		;448c   ; t_letras_respuesta: Sus letras, menos una
	add a,l			;448f   ; HL + A
	ld l,a			;4490
	jr nc,L_4494		;4491
	inc h			;4493   ; con su acarreo
L_4494:
	ld b,(hl)			;4494   ; cuantas letras se miran
	inc b			;4495
	ld a,c			;4496
	add a,a			;4497
	ld hl,04507h		;4498   ; t_respuestas: Donde esta cada respuesta
	add a,l			;449b   ; HL + A
	ld l,a			;449c
	jr nc,L_44A0		;449d
	inc h			;449f   ; con su acarreo
L_44A0:
	ld e,(hl)			;44a0   ; DE = la palabra
	inc hl			;44a1
	ld d,(hl)			;44a2
	ld hl,0c349h		;44a3   ; 0xC349 lo que se escribe
L_44A6:
	ld a,(de)			;44a6
	cp (hl)			;44a7   ; una distinta: mal
	jr nz,respuesta_mala		;44a8   ; respuesta_mala: Uno mas
	inc de			;44aa
	inc hl			;44ab
	djnz L_44A6		;44ac
	xor a			;44ae
	ld (0c30dh),a		;44af   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld (0c320h),a		;44b2   ; 0xC320 fallos en este control
	ld a,017h		;44b5   ; pasado
	ld (0c307h),a		;44b7   ; 0xC307 texto o paso en curso
	pop de			;44ba
	ret			;44bb
respuesta_mala:		; Uno mas
	pop de			;44bc
	ld hl,0c320h		;44bd   ; 0xC320 fallos en este control
	inc (hl)			;44c0   ; 0xC320 fallos en este control
	ld a,(hl)			;44c1   ; 0xC320 fallos en este control
	cp 003h		;44c2   ; a la tercera
	jr c,L_44CD		;44c4
	ld a,01ah		;44c6   ; se acaba
	ld (0c307h),a		;44c8   ; 0xC307 texto o paso en curso
	jr L_44D7		;44cb
L_44CD:
	ld hl,0c307h		;44cd   ; 0xC307 texto o paso en curso
	dec (hl)			;44d0   ; la misma pregunta
	ld a,(hl)			;44d1   ; 0xC307 texto o paso en curso
	ld (0c2f6h),a		;44d2   ; 0xC2F6 texto al que se vuelve
	ld (hl),018h		;44d5   ; "la respuesta no es esa"
L_44D7:
	xor a			;44d7
	ld e,a			;44d8
	ld d,a			;44d9
	ld (0c30dh),a		;44da   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld (0c2f5h),a		;44dd   ; 0xC2F5 letras escritas
	ret			;44e0
control_pasado:		; Los satelites dan una tregua
	ld a,(0c307h)		;44e1   ; 0xC307 texto o paso en curso
	cp 018h		;44e4   ; respuesta buena y leida
	ret nz			;44e6
	ld hl,0c31fh		;44e7   ; 0xC31F controles de seguridad pasados
	inc (hl)			;44ea   ; 0xC31F controles de seguridad pasados
	ld a,0ffh		;44eb   ; 255 golpes de dos cuadros
	ld (0c2e8h),a		;44ed   ; 0xC2E8 tregua de los satelites
	jp avisos		;44f0   ; avisos: Que pasa al leer cada aviso
a_la_portada:		; Fase del terminal y texto 0x22
	ld a,002h		;44f3
	ld (0c37eh),a		;44f5   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	call 0a942h		;44f8   ; b01 limpia_todo: Pantalla vacia y cursor arriba
	ld a,022h		;44fb
	ld (0c307h),a		;44fd   ; 0xC307 texto o paso en curso
	xor a			;4500
	ld e,a			;4501
	ld d,a			;4502
	ld (0c321h),a		;4503   ; 0xC321 0xFF: hay un aviso y el robot no anda
	ret			;4506

; ----------------------------------------------------------------------
; DATOS t_respuestas: Donde esta cada respuesta
;   0x4507..0x450f  (8 bytes)
DATA_t_respuestas:
	defw 0450fh,04518h,04523h,0452ch	; 4507  -> DATA_s_respuestas 0x4518 0x4523 0x452c

; ----------------------------------------------------------------------
; DATOS s_respuestas: "MAGMA,LTD", "AXD-0317479", "HYDRAULIC" y "AUSTRALIA"
;   0x450f..0x4535  (38 bytes)
DATA_s_respuestas:
	defb 04dh,041h,047h,04dh,041h,02ch,04ch,054h,044h	; 450f  MAGMA,LTD
	defb 041h,058h,044h,02dh,030h,033h,031h,037h,034h,037h,039h	; 4518  AXD-0317479
	defb 048h,059h,044h,052h,041h,055h,04ch,049h,043h	; 4523  HYDRAULIC
	defb 041h,055h,053h,054h,052h,041h,04ch,049h,041h	; 452c  AUSTRALIA

; ----------------------------------------------------------------------
; DATOS t_letras_respuesta: Sus letras, menos una
;   0x4535..0x4539  (4 bytes)
DATA_t_letras_respuesta:
	defb 008h,00ah,008h,008h	; 4535

; ----------------------------------------------------------------------
; DATOS t_textos: Los 34 textos del terminal
;   0x4539..0x457d  (68 bytes)
DATA_t_textos:
	defw 0457dh,0458ah	; 4539  -> DATA_textos_terminal 0x458a
	defw 045b3h,045d9h	; 453d
	defw 0460dh,04732h	; 4541
	defw 0479ah,047ffh	; 4545
	defw 0481ah,04835h	; 4549
	defw 0484eh,04867h	; 454d
	defw 04880h,048a7h	; 4551
	defw 048ddh,04936h	; 4555
	defw 04982h,04a0ch	; 4559
	defw 04b04h,04bbah	; 455d
	defw 04bdfh,04c0eh	; 4561
	defw 04c3ah,04c6dh	; 4565
	defw 04c86h,04ca9h	; 4569
	defw 04ca9h,04cf2h	; 456d
	defw 04d7bh,04e06h	; 4571
	defw 04e84h,04f0bh	; 4575
	defw 05048h,05069h	; 4579

; ----------------------------------------------------------------------
; DATOS textos_terminal: Los textos, acabados en 0xFF; 0xF0 a 0xFE son pausas
;   0x457d..0x50aa  (2861 bytes)
DATA_textos_terminal:
	defb 00dh,00dh,00dh,00dh,0cah,0dfh,0bdh,0dch,0b0h,0c4h,0deh,03ah,0ffh,00dh,080h,0c6h,0ddh,0bch,0b7h,020h,0c3h,0deh,0b7h,0cfh,0beh,0ddh,00dh,0d3h,0b3h,0b2h,0c1h,0c4h	; 457d  ...........:....... ............
	defb 0deh,020h,0b5h,0c8h,0b6h,0deh,0b2h,0bch,0cfh,0bdh,00dh,00dh,080h,0cah,0dfh,0bdh,0dch,0b0h,0c4h,0deh,03ah,0ffh,00dh,080h,0c6h,0ddh,0bch,0b7h,020h,0c3h,0deh,0b7h	; 459d  . ..................:....... ...
	defb 0cfh,0beh,0ddh,00dh,028h,048h,020h,0b7h,0b0h,0c3h,0deh,020h,0cdh,0d9h,0cch,0dfh,029h,00dh,00dh,0cah,0dfh,0bdh,0dch,0b0h,0c4h,0deh,03ah,0ffh,00dh,00dh,080h,0cdh	; 45bd  ....(H .... ....).........:.....
	defb 0ddh,0bah,0b3h,0bch,0c0h,020h,0b9h,0deh,0ddh,0bbh,0deh,0b2h,0c9h,020h,0cah,0dfh,0bdh,0dch,0b0h,0c4h,0deh,0cah,00dh,0fch,0bch,0deh,0afh,0b9h,0ddh,0b8h,0b2h,0b7h	; 45dd  ..... ....... ..................
	defb 0c6h,020h,0b1h,0d9h,00dh,00dh,080h,0cah,0dfh,0bdh,0dch,0b0h,0c4h,0deh,03ah,0ffh,00dh,0fch,0bbh,0deh,0ddh,0c8h,0ddh,0c3h,0deh,0bdh,0b6h,0deh,0a4h,020h,0dbh,0b8h	; 45fd  . ............:.............. ..
	defb 0deh,0b5h,0ddh,020h,0c3h,0deh,0b7h,0cfh,0beh,0ddh,00dh,0fch,00dh,00dh,080h,0beh,0c2h,0bfh,0deh,0b8h,0bch,0deh,0b6h,0ddh,020h,03dh,020h,030h,030h,03ah,030h,030h	; 461d  ... .................... = 00:00
	defb 03ah,030h,030h,00dh,043h,050h,055h,020h,020h,020h,020h,020h,03dh,020h,030h,030h,03ah,030h,030h,03ah,030h,038h,00dh,00dh,080h,0bah,0dah,0c3h,0deh,020h,0beh,0c2h	; 463d  :00.CPU     = 00:00:08....... ..
	defb 0bfh,0deh,0b8h,0a6h,020h,0b5h,0dch,0d8h,0cfh,0bdh,00dh,00dh,080h,00dh,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,035h,080h,00dh,020h,020h	; 465d  .... .........             5..
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,034h,080h,00dh,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,033h,080h,00dh,020h,020h	; 467d             4..             3..
	defb 020h,0fch,0fch,0fch,02ah,020h,03bh,04ah,021h,02fh,03fh,080h,07fh,080h,043h,080h,058h,054h,041h,04ch,04bh,02ah,058h,059h,05ah,080h,07fh,080h,07fh,080h,07fh,080h	; 469d   ...* .J!/?...C.XTALK*XYZ.......
	defb 054h,020h,057h,041h,02ah,04dh,049h,080h,040h,03ah,054h,020h,080h,07fh,080h,03ah,04ch,03ah,046h,052h,04fh,02eh,053h,020h,080h,07fh,080h,054h,02ah,03fh,042h,059h	; 46bd  T WA*MI.@:T ...:L:FRO.S ...T*?BY
	defb 025h,054h,045h,039h,080h,020h,020h,0fch,0fch,0fch,00dh,00dh,00dh,00dh,00dh,00dh,0cah,0dfh,0bdh,0dch,0b0h,0c4h,0deh,020h,0b6h,0deh,0b0h,0c4h,0deh,020h,0bch,0bdh	; 46dd  %TE9.  ................ ..... ..
	defb 0c3h,0d1h,020h,0cch,0c1h,0aeh,0b3h,00dh,00dh,00dh,0fch,0beh,0c2h,0bfh,0deh,0b8h,020h,0b6h,0ddh,0d8h,0aeh,0b3h,00dh,00dh,04dh,041h,047h,04dh,041h,02ch,04ch,054h	; 46fd  .. ............. .......MAGMA,LT
	defb 044h,02eh,020h,0c6h,020h,0d6h,0b3h,0bah,0bfh,00dh,00dh,00dh,00dh,00dh,028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,0c1h,0b6h,0c4h,0ddh,0c8h,0d9h,0bch,0bdh,0c3h,0d1h	; 471d  D. . .........(....)............
	defb 00dh,0bbh,0b7h,0deh,0aeh,0b3h,0d6h,0b3h,020h,0d1h,0bch,0deh,0ddh,0dbh,0ceh,0deh,0afh,0c4h,020h,028h,053h,052h,055h,029h,00dh,0d3h,0c3h,0deh,0d9h,020h,0cah,0deh	; 473d  ........ ......... (SRU)..... ..
	defb 0ddh,0bah,0deh,0b3h,020h,041h,058h,044h,02dh,030h,033h,031h,037h,034h,037h,039h,00dh,0b9h,0deh,0ddh,0bbh,0deh,0b2h,020h,0bah,0deh,0b8h,0cbh,020h,0bbh,0b8h,0beh	; 475d  .... AXD-0317479....... .... ...
	defb 0ddh,0c6h,00dh,0bch,0adh,0c2h,0c4h,0deh,0b3h,020h,0bch,0deh,0adh,0ddh,0cbh,0deh,020h,04fh,04bh,021h,00dh,00dh,028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,0bch,0dah	; 477d  ......... ...... OK!..(....)....
	defb 0b2h,03ah,00dh,031h,02eh,0bch,0deh,0aeh,0b2h,0bdh,0c3h,0a8h,0afh,0b8h,0c3h,0deh,020h,0bah,0ddh,0cbh,0dfh,0adh,0b0h,0c0h,0b0h,0b6h,0deh,020h,0d6h,0b3h,0b7h,0adh	; 479d  .:.1............ .......... ....
	defb 0b3h,0bdh,0d9h,00dh,020h,020h,0dah,0b0h,0bbh,0deh,0b0h,0c3h,0bdh,0c4h,0cch,0deh,0cch,0deh,0ddh,0c6h,020h,0cbh,0aeh,0b3h,0bch,0deh,0adh,0ddh,0a6h,020h,0b1h,0dch	; 47bd  ....  .............. ........ ..
	defb 0beh,0c5h,0bbh,0b2h,00dh,032h,02eh,0c4h,0d8h,0b6h,0deh,0ceh,0deh,0c0h,0ddh,0c3h,0deh,020h,0c3h,0bdh,0c4h,020h,0b6h,0b2h,0bch,00dh,00dh,028h,0d8h,0c0h,0b0h,0ddh	; 47dd  .....2........... ... .....(....
	defb 029h,0ffh,00dh,00dh,00dh,00dh,0beh,0b7h,0b6h,0deh,0b2h,0beh,0ddh,0cbh,0deh,0c3h,0deh,0b5h,0b2h,0d2h,0b0h,0bch,0deh,0beh,0ddh,0bbh,0b0h,03ah,0ffh,04fh,04bh,080h	; 47fd  )..........................:.OK.
	defb 00dh,00dh,0d5h,0b3h,0c4h,0deh,0b3h,0c3h,0deh,0b0h,0c0h,0bah,0ddh,0cah,0dfh,0b8h,0c0h,0b0h,03ah,020h,020h,020h,020h,0ffh,04fh,04bh,080h,00dh,00dh,048h,059h,044h	; 481d  ..................:    .OK...HYD
	defb 052h,041h,055h,04ch,049h,043h,020h,0d3h,0c4h,0cdh,0deh,0b0h,0c0h,0b0h,03ah,020h,0ffh,04fh,04bh,080h,00dh,00dh,0cch,0d7h,0d1h,0bdh,0ddh,0b9h,0c2h,0bah,0deh,0b3h	; 483d  RAULIC .......: .OK.............
	defb 0b7h,03ah,020h,020h,020h,020h,020h,020h,020h,0ffh,04fh,04bh,080h,00dh,00dh,0beh,0d9h,0cfh,0ddh,0ceh,0dfh,0b0h,0c4h,03ah,020h,020h,020h,020h,020h,020h,020h,020h	; 485d  .:       .OK...........:
	defb 020h,020h,0ffh,04fh,04bh,080h,00dh,00dh,00dh,0bch,0ddh,0c0h,0deh,0ddh,020h,0c3h,0bdh,0c4h,020h,0bch,0adh,0b3h,0d8h,0aeh,0b3h,00dh,0b2h,0bch,0deh,0aeh,0b3h,0c5h	; 487d    .OK......... ... .............
	defb 0bch,00dh,00dh,028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,00dh,0c3h,0deh,0a8h,0bdh,0cch,0dfh,0dah,0b2h,0cah,020h,0cfh,0b8h,0deh,0cfh,0bch,0ach,0c9h,00dh,0bdh,0cdh	; 489d  ...(....)............ ..........
	defb 0deh,0c3h,0c9h,020h,0bch,0deh,0aeh,0b3h,0ceh,0b3h,020h,0b7h,0aeh,0c3h,0ddh,0a6h,020h,0cbh,0aeh,0b3h,0bch,0deh,00dh,00dh,0fch,0c5h,0cfh,0b4h,0cah,03fh,00dh,0ffh	; 48bd  ... ...... ..... ............?..
	defb 00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,0bch,0dah,0b2h,03ah,00dh,031h,02eh,0bch,0deh,0aeh,0b2h,0bdh,0c3h,0a8h,0afh,0b8h,0a6h,020h,0c2h,0b6h,0afh,0c3h,00dh	; 48dd  ............:.1........... .....
	defb 020h,020h,0bch,0deh,0b6h,0ddh,0c0h,0b2h,0a6h,020h,0c1h,0aeh,0b3h,0beh,0b2h,0beh,0d6h,00dh,032h,02eh,0c1h,0aeh,0b3h,0beh,0b2h,0bch,0adh,0b3h,0d8h,0aeh,0b3h,0bah	; 48fd    ....... ........2.............
	defb 0deh,0a4h,00dh,020h,020h,0c4h,0d8h,0b6h,0deh,0ceh,0deh,0c0h,0ddh,0c3h,0deh,020h,0bah,0c3h,0b2h,0bdh,0d9h,00dh,00dh,00dh,0ffh,00dh,00dh,00dh,00dh,0bch,0deh,0b6h	; 491d  ...  .......... ................
	defb 0ddh,0c0h,0b2h,020h,0beh,0afh,0c3h,0b2h,020h,0b6h,0b8h,0c6h,0ddh,03ah,020h,080h,0fch,0b6h,0ddh,0d8h,0aeh,0b3h,00dh,00dh,080h,0bah,0ddh,0c4h,0dbh,0b0h,0d9h,0c3h	; 493d  ... .... ....: .................
	defb 0deh,0b7h,0d9h,020h,053h,052h,055h,020h,0cah,00dh,0d0h,0c5h,0d0h,0c0h,0b2h,0beh,0b2h,0d6h,0b3h,0c6h,020h,0cah,0b2h,0cbh,0deh,0c1h,0adh,0b3h,00dh,00dh,028h,0d8h	; 495d  ... SRU ............ .........(.
	defb 0c0h,0b0h,0ddh,029h,0ffh,00dh,0cfh,0b8h,0deh,0cfh,0a5h,0cch,0dfh,0dbh,0bch,0deh,0aah,0b8h,0c4h,0c6h,020h,0b6h,0ddh,0bdh,0d9h,020h,0bch,0ddh,0bch,0deh,0aeh,0b3h	; 497d  ...)................ .... ......
	defb 0ceh,0b3h,03ah,00dh,00dh,0bch,0deh,0aeh,0b3h,0ceh,0b3h,0ceh,0ddh,0cch,0deh,0c9h,020h,0c1h,0aeh,0b3h,0bbh,0c6h,0d6h,0d9h,0c4h,00dh,0cfh,0b8h,0deh,0cfh,0a5h,0cch	; 499d  ..:............. ...............
	defb 0dfh,0dbh,0bch,0deh,0aah,0b8h,0c4h,0c6h,020h,0b6h,0ddh,0bdh,0d9h,00dh,0bah,0deh,0b8h,0cbh,020h,0bch,0deh,0aeh,0b3h,0ceh,0b3h,0a6h,020h,0c5h,0c6h,0d3h,0c9h,0b6h	; 49bd  ........ ......... ....... .....
	defb 0c6h,020h,0c7h,0bdh,0cfh,0dah,0c0h,00dh,0fch,00dh,00dh,00dh,0beh,0b6h,0b2h,020h,0b6h,0afh,0bah,0b8h,0c9h,020h,0bdh,0cah,0dfh,0b2h,0c9h,020h,0c3h,0c6h,00dh,0dch	; 49dd  . ............. ..... ..... ....
	defb 0c0h,0afh,0c0h,0d3h,0d6h,0b3h,00dh,00dh,028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,0cfh,0b8h,0deh,0cfh,0a5h,0cch,0dfh,0dbh,0bch,0deh,0aah,0b8h,0c4h,0c6h,020h,0b6h	; 49fd  ........(....)................ .
	defb 0ddh,0bdh,0d9h,020h,0bch,0ddh,0bch,0deh,0aeh,0b3h,0ceh,0b3h,03ah,00dh,00dh,0d3h,0b8h,0cbh,0aeh,0b3h,020h,0b8h,0afh,0bbh,0b8h,020h,0bch,0ddh,0c4h,0deh,020h,0c4h	; 4a1d  ... ........:....... .... .... .
	defb 0b3h,0c0h,0c2h,0c3h,0bdh,0c4h,00dh,0bbh,0b2h,0bch,0adh,0b3h,020h,0c0h,0deh,0ddh,0b6h,0b2h,00dh,080h,00dh,0c1h,0b6h,0b8h,0c9h,020h,0b5h,0ddh,0c4h,0deh,0bbh,0c9h	; 4a3d  ............ ............ ......
	defb 020h,0d8h,0d6h,0b3h,0c6h,020h,0beh,0b2h,0bah,0b3h,0bdh,0dah,0cah,0deh,00dh,0d1h,0b9h,0deh,0ddh,0c9h,020h,0b4h,0c8h,0d9h,0b7h,0deh,0b0h,0a6h,020h,0b4h,0d9h,0bah	; 4a5d   .... .............. ....... ...
	defb 0c4h,0b6h,0deh,0c3h,0deh,0b7h,0a4h,00dh,0beh,0b6h,0b2h,0beh,0b2h,0cah,0d3h,020h,0c9h,0bfh,0deh,0d0h,0b4h,0d9h,020h,0c9h,020h,0c3h,0deh,0bdh,00dh,080h,00dh,0bch	; 4a7d  ............... ...... . .......
	defb 0deh,0bah,020h,0cah,0afh,0beh,0b2h,021h,020h,0c0h,0deh,0b2h,0bch,0deh,0bch,0ddh,020h,0cah,0afh,0beh,0b2h,00dh,0c0h,0b2h,0d8h,0b8h,020h,0cah,0b6h,0b2h,0a6h,020h	; 4a9d  .. ....! ....... ......... ....
	defb 0cbh,0b7h,0b5h,0bah,0bdh,00dh,0c1h,0b6h,0b8h,020h,0c8h,0c2h,0d8h,0adh,0b3h,0bch,0adh,0c2h,0c9h,020h,0b6h,0c9h,0b3h,0beh,0b2h,0b6h,0deh,020h,0c3h,0deh,0c3h,0b7h	; 4abd  ......... ......... ....... ....
	defb 0c0h,00dh,0beh,0deh,0ddh,0d6h,0b3h,0b2h,0ddh,0cah,020h,0bch,0deh,0afh,0b9h,0ddh,0b8h,0b2h,0b7h,0b6h,0d7h,020h,0c0h,0b2h,0cbh,0beh,0d6h,021h,021h,021h,00dh,00dh	; 4add  .......... .......... .....!!!..
	defb 028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,0cfh,0b8h,0deh,0cfh,0a5h,0cch,0dfh,0dbh,0bch,0deh,0aah,0b8h,0c4h,0c6h,020h,0b6h,0ddh,0bdh,0d9h,020h,0bch,0ddh,0bch,0deh	; 4afd  (....)................ .... ....
	defb 0aeh,0b3h,0ceh,0b3h,03ah,00dh,00dh,0cah,0afh,0b6h,0b0h,020h,0bch,0ddh,0c6h,0adh,0b3h,020h,0b9h,0b2h,0ceh,0b3h,021h,00dh,080h,00dh,0ceh,0b1h,0ddh,020h,0cch,0dfh	; 4b1d  ....:...... ..... ....!...... ..
	defb 0dbh,0b8h,0deh,0d7h,0d1h,0cah,00dh,0c1h,0b6h,0c4h,0ddh,0c8h,0d9h,0bch,0bdh,0c3h,0d1h,0cdh,0c9h,020h,0cah,0afh,0b6h,0b0h,0a6h,020h,0cah,0afh,0b9h,0ddh,00dh,00dh	; 4b3d  ................... ..... ......
	defb 0cfh,0b8h,0deh,0cfh,0a5h,0cch,0dfh,0dbh,0bch,0deh,0aah,0b8h,0c4h,0c9h,00dh,0b6h,0ddh,0b9h,0b2h,020h,0bch,0aeh,0d9h,0b2h,020h,0b5h,0d6h,0cbh,0deh,020h,0b7h,0d0h	; 4b5d  ................... .... .... ..
	defb 0c2h,0c9h,020h,0bfh,0ddh,0bbh,0deh,0b2h,0cah,00dh,0dch,0bch,0ddh,0c4h,0ddh,020h,044h,02eh,043h,02eh,020h,0c6h,020h,0c4h,0c4h,0deh,0b2h,0c3h,0cah,0c5h,0d7h,0c5h	; 4b7d  .. ............ D.C. . .........
	defb 0b2h,00dh,080h,00dh,0c3h,0b2h,0bbh,0c2h,0b4h,0b2h,0beh,0b2h,0a6h,020h,0bch,0c4h,0deh,0b3h,0bdh,0d9h,00dh,00dh,028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,0dah,0cdh	; 4b9d  ............. ........(....)....
	defb 0deh,0d9h,031h,0beh,0b7h,0adh,0d8h,0c3h,0a8h,0c1h,0aah,0afh,0b8h,00dh,00dh,080h,0b6h,0b2h,0bch,0ach,0d2h,0b2h,0a6h,020h,0c6h,0adh,0b3h,0d8h,0aeh,0b8h,0beh,0d6h	; 4bbd  ..1.................... ........
	defb 00dh,0ffh,00dh,0dah,0cdh,0deh,0d9h,032h,0beh,0b7h,0adh,0d8h,0c3h,0a8h,0c1h,0aah,0afh,0b8h,00dh,00dh,080h,053h,052h,055h,0c9h,020h,0d3h,0c3h,0deh,0d9h,020h,0cah	; 4bdd  .......2.............SRU. .... .
	defb 0deh,0ddh,0bah,0deh,0b3h,0a6h,020h,0c6h,0adh,0b3h,0d8h,0aeh,0b8h,0beh,0d6h,00dh,0ffh,00dh,0dah,0cdh,0deh,0d9h,033h,0beh,0b7h,0adh,0d8h,0c3h,0a8h,0c1h,0aah,0afh	; 4bfd  ...... ...............3.........
	defb 0b8h,00dh,00dh,080h,0d3h,0c4h,0cdh,0deh,0b0h,0c0h,0b0h,0c9h,020h,0b6h,0c0h,0d2h,0b2h,0a6h,020h,0c6h,0adh,0b3h,0d8h,0aeh,0b8h,0beh,0d6h,00dh,0ffh,00dh,0dah,0cdh	; 4c1d  ............ ..... .............
	defb 0deh,0d9h,034h,028h,0bbh,0b2h,0bch,0adh,0b3h,029h,0beh,0b7h,0adh,0d8h,0c3h,0a8h,0c1h,0aah,0afh,0b8h,00dh,00dh,080h,0bch,0deh,0afh,0b9h,0ddh,020h,0b8h,0b2h,0b7h	; 4c3d  ..4(.....).................. ...
	defb 0c9h,020h,0b2h,0c1h,0a6h,020h,0c6h,0adh,0b3h,0d8h,0aeh,0b8h,0beh,0d6h,00dh,0ffh,00dh,00dh,080h,0beh,0b7h,0adh,0d8h,0c3h,0a8h,0c1h,0aah,0afh,0b8h,020h,04fh,04bh	; 4c5d  . ... ....................... OK
	defb 00dh,00dh,028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,00dh,080h,0bah,0c0h,0b4h,0b6h,0deh,020h,0c1h,0b6h,0deh,0b2h,0cfh,0bdh,00dh,080h,0d3h,0b3h,0b2h,0c1h,0c4h,0deh	; 4c7d  ..(....)......... ..............
	defb 020h,0b5h,0c8h,0b6h,0deh,0b2h,0bch,0cfh,0bdh,00dh,00dh,0ffh,00dh,00dh,0beh,0b7h,0adh,0d8h,0c3h,0a8h,0c1h,0aah,0afh,0b8h,0c6h,020h,0bch,0afh,0cah,0dfh,0b2h,0bch	; 4c9d   ........................ ......
	defb 0cfh,0bch,0c0h,00dh,00dh,0b1h,0c5h,0c0h,0c4h,0c9h,020h,0c3h,0deh,0b0h,0c0h,0d8h,0ddh,0b8h,0a6h,020h,0bah,0dah,0c3h,0deh,020h,0bch,0adh,0b3h,0d8h,0aeh,0b3h,0bch	; 4cbd  .......... ........ .... .......
	defb 0cfh,0bdh,00dh,00dh,080h,047h,04fh,04fh,044h,02dh,042h,059h,045h,0fch,0fch,0fch,0fch,0fch,0fch,0fch,0ffh,00dh,053h,052h,055h,020h,0c9h,020h,0b2h,0c4h,0deh,0b3h	; 4cdd  .....GOOD-BYE.........SRU . ....
	defb 020h,0bdh,0c3h,0afh,0cch,0dfh,020h,0beh,0b2h,0b9h,0deh,0ddh,0a6h,020h,0bah,0b4h,0cfh,0bch,0c0h,00dh,00dh,080h,0cah,0afh,0b6h,0b0h,020h,0bch,0ddh,0c6h,0adh,0b3h	; 4cfd   ..... ...... ............ .....
	defb 020h,0b9h,0b2h,0ceh,0b3h,0c6h,020h,0d3h,0c4h,0c2h,0deh,0b7h,00dh,0b1h,0c5h,0c0h,0a6h,020h,0ceh,0b1h,0ddh,0bch,0deh,0aeh,0b3h,020h,0b7h,0b9h,0ddh,020h,0bch,0deh	; 4d1d   ..... .......... ....... ... ..
	defb 0ddh,0cch,0deh,0c2h,0c4h,020h,0d0h,0c5h,0bch,0cfh,0bdh,00dh,00dh,080h,0b1h,0c5h,0c0h,0c4h,0c9h,020h,0c3h,0deh,0b0h,0c0h,0d8h,0ddh,0b8h,0a6h,020h,0bah,0dah,0c3h	; 4d3d  ..... ............. ........ ...
	defb 0deh,020h,0bch,0adh,0b3h,0d8h,0aeh,0b3h,0bch,0cfh,0bdh,00dh,00dh,080h,047h,04fh,04fh,044h,02dh,042h,059h,045h,0fch,0fch,0fch,0fch,0fch,0fch,0fch,0ffh,00dh,0cfh	; 4d5d  . ............GOOD-BYE..........
	defb 0b8h,0deh,0cfh,0a5h,0cch,0dfh,0dbh,0bch,0deh,0aah,0b8h,0c4h,0c6h,020h,0b6h,0ddh,0bdh,0d9h,020h,0bch,0ddh,0bch,0deh,0aeh,0b3h,0ceh,0b3h,03ah,00dh,00dh,0b9h,0b2h	; 4d7d  ............. .... ........:....
	defb 0ceh,0b3h,02dh,00dh,00dh,080h,053h,052h,055h,020h,0c9h,020h,0cah,0dfh,0dch,0b0h,0cdh,0ddh,0c4h,0deh,0b3h,0c6h,020h,0d6h,0d8h,00dh,0b8h,0deh,0d8h,0afh,0c4h,0deh	; 4d9d  ..-...SRU . .......... .........
	defb 0d8h,0b0h,0b8h,0cah,0deh,0b2h,0b1h,0bdh,0a5h,0c3h,0deh,0a8h,0c3h,0b8h,0c0h,0b0h,0c6h,00dh,0cbh,0b6h,0deh,0b2h,0cah,0afh,0beh,0b2h,00dh,00dh,080h,0c1h,0aeh,0b3h	; 4dbd  ................................
	defb 0b7h,0aeh,0d8h,0bdh,0b7h,0ach,0c5h,0b6h,0deh,00dh,0c0h,0deh,0ddh,0bfh,0deh,0b8h,0c3h,0b7h,0c6h,0bch,0b6h,020h,0c2h,0b6h,0b4h,0c5h,0b8h,0c5h,0d8h,0cfh,0bch,0c0h	; 4ddd  ..................... ..........
	defb 00dh,00dh,028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,0cfh,0b8h,0deh,0cfh,0a5h,0cch,0dfh,0dbh,0bch,0deh,0aah,0b8h,0c4h,0c6h,020h,0b6h,0ddh,0bdh,0d9h,020h,0bch,0ddh	; 4dfd  ..(....)................ .... ..
	defb 0bch,0deh,0aeh,0b3h,0ceh,0b3h,03ah,00dh,00dh,0b9h,0b2h,0ceh,0b3h,02dh,00dh,00dh,080h,0cbh,0b6h,0deh,0b2h,0cah,0afh,0beh,0b2h,020h,02dh,00dh,053h,052h,055h,020h	; 4e1d  ......:......-........... -.SRU
	defb 0c9h,020h,0b4h,0ddh,0b6h,0b8h,020h,0bfh,0b3h,0bbh,020h,0bfh,0b3h,0c1h,0c6h,00dh,0b2h,0bfh,0b3h,0c9h,020h,0bdh,0deh,0dah,0a6h,020h,0cah,0afh,0b9h,0ddh,00dh,00dh	; 4e3d  . .... ... ......... .... ......
	defb 080h,0b2h,0bah,0deh,020h,053h,052h,055h,020h,0c9h,020h,0b2h,0c1h,0c4h,020h,0b2h,0c4h,0deh,0b3h,0b7h,0beh,0b7h,0b6h,0deh,020h,0d0h,0dah,0cfh,0beh,0ddh,00dh,00dh	; 4e5d  .... SRU . ... ......... .......
	defb 028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,0bfh,0bah,0cah,020h,0c0h,0c1h,0b2h,0d8h,020h,0b7h,0ddh,0bch,020h,0c1h,0b8h,0c5h,0b2h,0c3h,0deh,0bdh,00dh,00dh,080h,053h	; 4e7d  (....)..... .... ... ..........S
	defb 052h,055h,020h,0c9h,020h,0b5h,0cdh,0dfh,0dah,0b0h,0c0h,0b0h,0cah,00dh,0bch,0deh,0afh,0b9h,0ddh,0b8h,0b2h,0b7h,0b6h,0d7h,00dh,0c0h,0c1h,0c9h,0b8h,0d6h,0b3h,0c6h	; 4e9d  RU . ...........................
	defb 020h,0d2h,0b2h,0dah,0b2h,0bbh,0dah,0c3h,020h,0b2h,0c0h,0cah,0bdh,0deh,0c3h,0deh,0bdh,00dh,00dh,080h,0bah,0c9h,020h,0d2h,0b2h,0dah,0b2h,0c9h,020h,0b2h,0cah,0ddh	; 4ebd   ....... ............. ..... ...
	defb 0c6h,0d6h,0d8h,00dh,0b1h,0c5h,0c0h,0c4h,0c9h,020h,0c3h,0deh,0b0h,0c0h,0d8h,0ddh,0b8h,0a6h,020h,0bch,0adh,0b3h,0d8h,0aeh,0b3h,0bch,0cfh,0bdh,00dh,00dh,047h,04fh	; 4edd  ......... ........ ...........GO
	defb 04fh,044h,02dh,042h,059h,045h,0fch,0fch,0fch,0fch,0fch,0fch,0fch,0ffh,00dh,00dh,053h,052h,055h,020h,0c9h,020h,0b5h,0cdh,0dfh,0dah,0b0h,0c0h,0c6h,020h,0bch,0dah	; 4efd  OD-BYE..........SRU . ....... ..
	defb 0b2h,00dh,080h,053h,052h,055h,020h,0a6h,020h,0c2h,0b6h,0afh,0c3h,020h,0bdh,0cah,0dfh,0b2h,0c4h,020h,0bah,0b3h,0bch,0aeh,0b3h,0bch,0a4h,00dh,0bah,0c9h,020h,0bch	; 4f1d  ...SRU . .... ..... .......... .
	defb 0aeh,0d9h,0b2h,0b6h,0deh,020h,0b6h,0deh,0afh,0bch,0adh,0b3h,0bah,0b8h,0c9h,00dh,0b4h,0b0h,0bch,0deh,0aah,0ddh,0c4h,0c9h,020h,0c3h,0c6h,020h,0dch,0c0h,0afh,0c3h	; 4f3d  ..... .................. .. ....
	defb 0bch,0cfh,0dch,0c5h,0b2h,0b3h,0c1h,0c6h,00dh,0b6h,0b2h,0bch,0adh,0b3h,0beh,0d6h,00dh,053h,052h,055h,020h,0c6h,0cah,020h,0dah,0b2h,0c9h,020h,0bch,0aeh,0d9h,0b2h	; 4f5d  .................SRU .. ... ....
	defb 0c4h,0c9h,020h,0c4h,0d8h,0cbh,0b7h,0d6h,0b3h,0c9h,00dh,0cch,0deh,0c2h,0a6h,020h,0b6h,0b3h,0c0h,0d2h,0c9h,020h,0b9h,0deh,0ddh,0b7h,0ddh,0b6h,0deh,020h,0c2h,0ddh	; 4f7d  .. ............ ..... ....... ..
	defb 0c3h,0deh,0b1h,0d9h,00dh,0fch,00dh,0ceh,0ddh,0cch,0deh,0c9h,020h,0bah,0dah,0cfh,0c3h,0deh,0c9h,020h,0c1h,0aeh,0b3h,0bbh,0c3h,0deh,00dh,0cch,0c0h,0c2h,0c9h,0bah	; 4f9d  ............ ...... ............
	defb 0c4h,0b6h,0deh,020h,0cah,0ddh,0d2h,0b2h,0bch,0c3h,0b2h,0d9h,00dh,080h,0cbh,0c4h,0c2h,0cah,020h,0b6h,0afh,0bah,0b8h,0c9h,020h,0bdh,0cah,0dfh,0b2h,0c4h,020h,0bah	; 4fbd  ... .............. ..... ..... .
	defb 0b3h,0b6h,0ddh,0c3h,0deh,0b7h,0d9h,00dh,0cch,0deh,0c2h,0cah,020h,0b6h,0c5h,0d7h,0bdh,0deh,0bch,0d3h,020h,0cbh,0c4h,0c2h,0c4h,0cah,020h,0b6h,0b7h,0deh,0afh,0c3h	; 4fdd  ............ ....... ..... .....
	defb 0c5h,0b2h,0bah,0c4h,00dh,0d3h,0b3h,0cbh,0c4h,0c2h,0cah,020h,0b1h,0d9h,0bdh,0cah,0dfh,0b2h,0cah,00dh,0b5h,0c5h,0bch,0deh,020h,0cch,0deh,0c2h,0c3h,0deh,0c9h,020h	; 4ffd  ........... ............ ......
	defb 0c4h,0d8h,0cbh,0b7h,0a6h,020h,0d6h,0b3h,0b7h,0adh,0b3h,0bch,0c3h,0b8h,0d9h,00dh,0c4h,0d8h,0cbh,0b7h,0cah,020h,0bch,0ddh,0c1h,0aeh,0b3h,0c6h,020h,0b5h,0bah,0c5h	; 501d  ..... ............... ...... ...
	defb 0b4h,021h,00dh,00dh,028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,00dh,0dah,0b0h,0bbh,0deh,0b0h,020h,0cbh,0aeh,0b3h,0bch,0deh,0adh,0ddh,020h,0d0h,0bdh,00dh,0bbh,0b2h	; 503d  .!..(....)........ ....... .....
	defb 0c4h,0deh,020h,0bch,0deh,0afh,0bah,0b3h,020h,0beh,0d6h,0ffh,00dh,00dh,0c3h,0bdh,0c4h,020h,0b6h,0ddh,0d8h,0aeh,0b3h,00dh,0dah,0b0h,0bbh,0deh,0b0h,020h,0cbh,0aeh	; 505d  .. ..... ........ ........... ..
	defb 0b3h,0bch,0deh,0adh,0ddh,020h,0d0h,0bdh,0c6h,0d6h,0d8h,020h,0bfh,0b3h,0c1h,0b6h,0deh,020h,0bah,0bch,0aeh,0b3h,00dh,00dh,0bbh,0b2h,0c3h,0bdh,0c4h,0c9h,020h,0bch	; 507d  ..... ..... ..... ............ .
	defb 0deh,0adh,0ddh,0cbh,0deh,0a6h,020h,0beh,0d6h,080h,0fch,0fch,0ffh	; 509d  ...... ......

; ======================================================================
; CODIGO 0x50aa..0x5285  (475 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- El panel del robot: las cinco ordenes ---
; ----------------------------------------------------------------------
panel:		; Una vuelta del panel
	ld a,(0c37eh)		;50aa   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 006h		;50ad   ; con el documento, los mandos no se tocan
	call nz,0a6f7h		;50af   ; b01 pinta_mandos: Botones, piloto y barra PW
	ld a,(0c315h)		;50b2   ; 0xC315 0x80: el robot se mueve
	or a			;50b5
	jp p,panel_quieto		;50b6   ; en marcha solo se conduce
	ld hl,dia_o_noche		;50b9
	push hl			;50bc
	jp conduce		;50bd   ; conduce: Una vuelta de la conduccion
panel_quieto:		; Sonar, satelites y teclas de funcion
	ld a,(0c321h)		;50c0   ; 0xC321 0xFF: hay un aviso y el robot no anda
	or a			;50c3
	jp m,ordenes		;50c4   ; hay un aviso
	ld a,(0c323h)		;50c7   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	sub 030h		;50ca   ; solo abajo y en el panel
	ld hl,0c37eh		;50cc   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	or (hl)			;50cf   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	jp nz,ordenes		;50d0   ; ordenes: Que orden pide la tecla
	ld a,(0c2eah)		;50d3   ; 0xC2EA reloj: sube cada 4 cuadros
	and 03fh		;50d6   ; cada 64 cuadros
	ld hl,0c2ebh		;50d8   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	or (hl)			;50db   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	jr nz,L_50E8		;50dc
	ld a,(0c315h)		;50de   ; 0xC315 0x80: el robot se mueve
	ld hl,0c37fh		;50e1   ; 0xC37F protector de la pantalla
	or (hl)			;50e4   ; 0xC37F protector de la pantalla
	call p,suena_sonar		;50e5   ; el sonar
L_50E8:
	call satelites		;50e8   ; han visto los satelites al robot?
ordenes:		; Que orden pide la tecla
	ld a,(0c30dh)		;50eb   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	or a			;50ee
	jr z,L_510B		;50ef
	cp 001h		;50f1   ; F1 en la charla es otro objeto
	jr nz,L_5100		;50f3
	ld a,(0c37eh)		;50f5   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 001h		;50f8   ; en la charla no
	jp z,despacha_orden		;50fa   ; despacha_orden: A la rutina de la orden, con vuelta a 0x5256
	ld a,(0c30dh)		;50fd   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
L_5100:
	ld b,006h		;5100
	ld hl,05296h		;5102   ; seis teclas
L_5105:
	cp (hl)			;5105
	jr z,L_510E		;5106
	dec hl			;5108
	djnz L_5105		;5109
L_510B:
	jp despacha_orden		;510b   ; despacha_orden: A la rutina de la orden, con vuelta a 0x5256
L_510E:
	dec b			;510e   ; 0 a 5
	ld a,(0c322h)		;510f   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	cp b			;5112
	jp z,L_510B		;5113   ; ya esta en esa
	push bc			;5116
	call 0a6f7h		;5117   ; enciende su boton
	pop bc			;511a
	ld a,b			;511b
	cp 001h		;511c   ; F1: subir
	jr nz,orden_bajar		;511e   ; orden_bajar: F2
	ld a,(0c321h)		;5120   ; 0xC321 0xFF: hay un aviso y el robot no anda
	or a			;5123
	jp m,L_514B		;5124
	ld a,(0c323h)		;5127   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	sub 030h		;512a
	ld hl,0c324h		;512c   ; abajo, quieto y sin casillas marcadas
	or (hl)			;512f   ; 0xC324 columnas de la ventana que tapa el borde
	ld hl,0c31bh		;5130   ; 0xC31B casillas marcadas por andar
	or (hl)			;5133   ; 0xC31B casillas marcadas por andar
	ld hl,0c315h		;5134   ; 0xC315 0x80: el robot se mueve
	or (hl)			;5137   ; 0xC315 0x80: el robot se mueve
	jr nz,L_514B		;5138
	call que_hay_encima		;513a   ; que_hay_encima: A = el sitio que queda encima del robot, o 0xFF
	cp 0ffh		;513d   ; no hay sitio encima
	jr z,L_514B		;513f
	ld a,001h		;5141   ; subir
	ld (0c322h),a		;5143   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	ld a,0ffh		;5146   ; ningun texto
	ld (0c307h),a		;5148   ; 0xC307 texto o paso en curso
L_514B:
	jp L_5236		;514b
orden_bajar:		; F2
	cp 002h		;514e   ; F2
	jr nz,orden_leer		;5150   ; orden_leer: F5
	ld a,(0c323h)		;5152   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	ld hl,0c324h		;5155   ; 0xC324 columnas de la ventana que tapa el borde
	or (hl)			;5158   ; 0xC324 columnas de la ventana que tapa el borde
	ld hl,0c2f9h		;5159   ; 0xC2F9 paso de la entrega
	or (hl)			;515c   ; 0xC2F9 paso de la entrega
	ld hl,0c302h		;515d   ; 0xC302 0xFF: trato hecho; 1: compra hecha
	or (hl)			;5160   ; 0xC302 0xFF: trato hecho; 1: compra hecha
	jr nz,L_514B		;5161   ; ni subiendo ni con el espia delante
baja:		; Empieza a bajar
	ld a,b			;5163
	ld (0c322h),a		;5164   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	call calla		;5167   ; calla: Todo, menos los pasos si se esta leyendo el accidente
	xor a			;516a
	ld (0c2deh),a		;516b   ; 0xC2DE 0x80: mirando la calle, sin llamar al espia
	ld (0c37eh),a		;516e   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	ld (0c2fah),a		;5171   ; 0xC2FA X del espia en la calle
	ld (0c30dh),a		;5174   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	call pinta_mapa		;5177   ; el mapa, si hace falta
	ld hl,dia_o_noche		;517a
	push hl			;517d
	jp repinta_calle		;517e   ; repinta_calle: La vista y el espia
orden_leer:		; F5: el aviso
	cp 005h		;5181   ; F5
	jp nz,orden_conducir		;5183   ; orden_conducir: RETURN
	ld a,(0c37eh)		;5186   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	or a			;5189
	jp nz,L_5236		;518a
	ld a,(0c315h)		;518d   ; 0xC315 0x80: el robot se mueve
	or a			;5190
	jp m,L_5236		;5191
	ld a,(0c321h)		;5194   ; 0xC321 0xFF: hay un aviso y el robot no anda
	or a			;5197
	jp p,L_514B		;5198   ; no hay aviso
	ld a,(0c323h)		;519b   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	cp 030h		;519e   ; solo bajo tierra
	jp nz,despacha_orden		;51a0   ; despacha_orden: A la rutina de la orden, con vuelta a 0x5256
	ld a,(0c37eh)		;51a3   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	ld hl,0c324h		;51a6   ; 0xC324 columnas de la ventana que tapa el borde
	or (hl)			;51a9   ; 0xC324 columnas de la ventana que tapa el borde
	jp nz,despacha_orden		;51aa   ; despacha_orden: A la rutina de la orden, con vuelta a 0x5256
	ld a,b			;51ad
	ld (0c322h),a		;51ae   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	ld a,002h		;51b1   ; fase 2: el terminal
	ld (0c37eh),a		;51b3   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	call calla		;51b6   ; calla: Todo, menos los pasos si se esta leyendo el accidente
	call 0a942h		;51b9   ; b01 limpia_todo: Pantalla vacia y cursor arriba
	xor a			;51bc
	ld (0c30dh),a		;51bd   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld a,(0c308h)		;51c0   ; el aviso pendiente
	ld (0c307h),a		;51c3   ; 0xC307 texto o paso en curso
	jp L_5236		;51c6
orden_conducir:		; RETURN: vuelve a conducir
	ld a,(0c37eh)		;51c9   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	or a			;51cc
	jr nz,orden_llamar		;51cd   ; orden_llamar: F4
	ld a,b			;51cf
	or a			;51d0
	jr nz,orden_llamar		;51d1   ; orden_llamar: F4
	ld a,(0c323h)		;51d3   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	cp 030h		;51d6   ; abajo del todo
	jr nz,L_5236		;51d8
	ld a,b			;51da
	ld (0c322h),a		;51db   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	call pinta_mapa		;51de   ; pinta_mapa: Relojes y 9 x 40 casillas, claras u oscuras
	xor a			;51e1
	ld (0c37eh),a		;51e2   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	jr L_5236		;51e5
orden_llamar:		; F4: que venga el espia
	ld a,(0c37eh)		;51e7   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	or a			;51ea
	jp nz,orden_camara		;51eb   ; orden_camara: F3
	ld a,b			;51ee
	cp 004h		;51ef   ; F4
	jr nz,orden_camara		;51f1   ; orden_camara: F3
	ld a,(0c2f3h)		;51f3   ; 0xC2F3 0x80: es de noche en el sitio
	ld hl,0c2f4h		;51f6   ; 0xC2F4 0x80: camara infrarroja puesta
	xor (hl)			;51f9   ; de dia sin camara, o de noche con ella
	jp m,orden_camara		;51fa   ; orden_camara: F3
	ld a,(0c323h)		;51fd   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	ld hl,0c324h		;5200   ; 0xC324 columnas de la ventana que tapa el borde
	or (hl)			;5203   ; 0xC324 columnas de la ventana que tapa el borde
	ld hl,0c37eh		;5204   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	or (hl)			;5207   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	jr nz,orden_camara		;5208   ; arriba y en el panel
	ld (0c2deh),a		;520a   ; ya no es solo mirar
	ld a,b			;520d
	ld (0c322h),a		;520e   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
orden_camara:		; F3: la camara infrarroja
	ld a,b			;5211
	cp 003h		;5212   ; F3
	jr nz,despacha_orden		;5214   ; despacha_orden: A la rutina de la orden, con vuelta a 0x5256
	ld a,(0c37eh)		;5216   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	ld hl,0c324h		;5219   ; 0xC324 columnas de la ventana que tapa el borde
	or (hl)			;521c   ; 0xC324 columnas de la ventana que tapa el borde
	ld hl,0c323h		;521d   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	or (hl)			;5220   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	jr nz,despacha_orden		;5221   ; despacha_orden: A la rutina de la orden, con vuelta a 0x5256
	ld a,(0c2f3h)		;5223   ; 0xC2F3 0x80: es de noche en el sitio
	or a			;5226   ; de dia no hace falta
	jp p,L_5236		;5227
	ld a,b			;522a
	ld (0c322h),a		;522b   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	ld a,0ffh		;522e   ; puesta
	ld (0c2f4h),a		;5230   ; 0xC2F4 0x80: camara infrarroja puesta
	call 0a1edh		;5233   ; repinta la vista
L_5236:
	xor a			;5236
	ld (0c30dh),a		;5237   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
despacha_orden:		; A la rutina de la orden, con vuelta a 0x5256
	ld hl,dia_o_noche		;523a
	push hl			;523d
	ld a,(0c2deh)		;523e   ; 0xC2DE 0x80: mirando la calle, sin llamar al espia
	or a			;5241
	jp m,calle		;5242   ; mirando la calle
	ld a,(0c322h)		;5245   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	add a,a			;5248
	ld hl,05285h		;5249   ; t_ordenes: Conducir, subir, bajar, camara, llamar y leer
	add a,l			;524c   ; HL + A
	ld l,a			;524d
	jr nc,L_5251		;524e
	inc h			;5250   ; con su acarreo
L_5251:
	ld a,(hl)			;5251   ; la direccion
	inc hl			;5252
	ld h,(hl)			;5253   ; de la tabla
	ld l,a			;5254
	jp (hl)			;5255   ; a b00:5285
dia_o_noche:		; La hora que es en el sitio
	ld b,000h		;5256
	ld a,(0c329h)		;5258   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	cp 006h		;525b
	jr z,L_5279		;525d   ; bajo tierra no cuenta
	ld a,(0c37ah)		;525f   ; 0xC37A X del robot en el mapa
	rrca			;5262   ; la columna del robot
	rrca			;5263
	and 03fh		;5264
	ld c,a			;5266
	ld a,(0c2f2h)		;5267   ; 0xC2F2 hora (0 a 47, de media en media)
	add a,c			;526a
	cp 030h		;526b   ; 48 medias horas
	jr c,L_5271		;526d
	sub 030h		;526f   ; vuelve a empezar
L_5271:
	sub 00fh		;5271   ; de la 15 a la 39 hay luz
	cp 019h		;5273   ; a la sombra?
	jr c,L_5279		;5275
	ld b,080h		;5277   ; noche
L_5279:
	ld a,b			;5279
	ld (0c2f3h),a		;527a   ; 0xC2F3 0x80: es de noche en el sitio
	or a			;527d
	jp m,L_5284		;527e
	ld (0c2f4h),a		;5281   ; de dia se quita la camara
L_5284:
	ret			;5284

; ----------------------------------------------------------------------
; DATOS t_ordenes: Conducir, subir, bajar, camara, llamar y leer
;   0x5285..0x5291  (12 bytes)
DATA_t_ordenes:
	defw 05769h,056b2h,056b2h,05297h,0557ah,05298h	; 5285

; ----------------------------------------------------------------------
; DATOS t_teclas_orden: La tecla de cada orden: 6 (ninguna), F1 a F5
;   0x5291..0x5297  (6 bytes)
DATA_t_teclas_orden:
	defb 006h,001h,002h,003h,004h,005h	; 5291

; ======================================================================
; CODIGO 0x5297..0x5489  (498 bytes)
; ======================================================================


orden_nada:		; La camara: no hay nada mas que hacer
	ret			;5297

; ----------------------------------------------------------------------
; --- La charla con los espias ---
; ----------------------------------------------------------------------
charla:		; Escribe una letra de lo que dice y mira las teclas
	ld a,(0c30dh)		;5298   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	or a			;529b   ; con una tecla no se espera
	jr nz,L_52A8		;529c
	ld a,(0c2eah)		;529e   ; 0xC2EA reloj: sube cada 4 cuadros
	and 001h		;52a1   ; una letra cada 2 cuadros
	ld hl,0c2ebh		;52a3   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	or (hl)			;52a6   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	ret nz			;52a7
L_52A8:
	ld a,(0c32bh)		;52a8   ; 0xC32B espera entre letras
	or a			;52ab
	jr z,L_52B4		;52ac
	sub 004h		;52ae   ; pausa
	ld (0c32bh),a		;52b0   ; 0xC32B espera entre letras
	ret			;52b3
L_52B4:
	ld a,(0c307h)		;52b4   ; 0xC307 texto o paso en curso
	add a,a			;52b7   ; la frase en curso
	ld hl,05bd7h		;52b8   ; t_frases: Las 77 frases de la charla
	add a,l			;52bb   ; HL + A
	ld l,a			;52bc
	jr nc,L_52C0		;52bd
	inc h			;52bf   ; con su acarreo
L_52C0:
	ld e,(hl)			;52c0   ; DE = la palabra
	inc hl			;52c1
	ld d,(hl)			;52c2
	ld hl,(0c309h)		;52c3   ; 0xC309 por donde va el texto
	add hl,de			;52c6
	ld a,(hl)			;52c7
	cp 0ffh		;52c8   ; acabada
	jr z,frase_acabada		;52ca   ; frase_acabada: Que toca detras
	cp 0f0h		;52cc   ; pausa
	jr c,L_52D5		;52ce
	ld (0c32bh),a		;52d0   ; 0xC32B espera entre letras
	jr L_52E7		;52d3
L_52D5:
	ld (0c30fh),a		;52d5   ; 0xC30F letra que se pinta
	inc hl			;52d8
	ld a,(hl)			;52d9
	ld (0c310h),a		;52da   ; 0xC310 la siguiente: por si es una marca sonora
	xor a			;52dd
	ld (0c30dh),a		;52de   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	call 0a59bh		;52e1   ; la letra
	call suena_letra		;52e4   ; y su golpe
L_52E7:
	ld hl,(0c309h)		;52e7   ; 0xC309 por donde va el texto
	inc hl			;52ea
	ld (0c309h),hl		;52eb   ; 0xC309 por donde va el texto
	xor a			;52ee
	ld (0c305h),a		;52ef   ; 0xC305 0x80: hay un objeto escrito
	ret			;52f2
frase_acabada:		; Que toca detras
	ld hl,0c307h		;52f3   ; 0xC307 texto o paso en curso
	ld a,(0c302h)		;52f6   ; 0xC302 0xFF: trato hecho; 1: compra hecha
	or a			;52f9   ; en plena entrega
	jr z,y_ahora		;52fa   ; se estan dando las cosas
	call entrega		;52fc   ; entrega: El espia y el robot se dan las cosas
	jp repinta_calle		;52ff   ; repinta_calle: La vista y el espia
y_ahora:		; Segun la frase
	ld a,(hl)			;5302
	sub 02ch		;5303   ; "quieres comprar..."
	cp 00ch		;5305   ; las doce frases de "quieres comprar"
	jr nc,tras_el_objeto		;5307   ; tras_el_objeto: Espera si o no
	ld a,(0c306h)		;5309   ; 0xC306 objeto que vende el espia
	call busca_objeto		;530c   ; busca_objeto: El siguiente objeto que tenga el espia de este sitio
	cp 016h		;530f
	jp nc,se_va		;5311   ; no le queda nada
	ld (0c306h),a		;5314   ; 0xC306 objeto que vende el espia
	cp 016h		;5317   ; 22 objetos
	jr c,L_531D		;5319
	sub 016h		;531b   ; los textos dan una vuelta de 22
L_531D:
	ld (0c303h),a		;531d   ; 0xC303 objeto que se ofrece
	add a,038h		;5320   ; el objeto
	ld (hl),a			;5322
	jp otra_frase		;5323   ; otra_frase: La frase de 0xC307, desde el principio
tras_el_objeto:		; Espera si o no
	ld a,(hl)			;5326
	sub 037h		;5327
	cp 016h		;5329   ; las frases de los objetos
	jp c,compra_o_no		;532b   ; compra_o_no: F4 si, F5 no
	ld a,(hl)			;532e
	cp 028h		;532f   ; "eso no llega"
	jp z,siguiente_objeto		;5331   ; siguiente_objeto: El que venda detras de este
	cp 009h		;5334   ; el agente del FBI
	jr nz,fbi_contento		;5336   ; fbi_contento: RETURN pasa a la pregunta de la impresora
	ld b,00ch		;5338   ; los doce trozos
	ld de,0c361h		;533a   ; 0xC361 trozo entregado en cada sitio (12)
L_533D:
	ld a,(de)			;533d
	or a			;533e
	ld a,029h		;533f   ; "faltan documentos"
	jr z,L_5348		;5341   ; falta alguno
	inc de			;5343
	djnz L_533D		;5344
	ld a,02ah		;5346   ; estan todos
L_5348:
	ld (hl),a			;5348
	jp otra_frase		;5349   ; otra_frase: La frase de 0xC307, desde el principio
fbi_contento:		; RETURN pasa a la pregunta de la impresora
	ld a,(hl)			;534c
	cp 02ah		;534d   ; la del final
	jr nz,impresora		;534f   ; impresora: Y o N
	ld a,(0c30dh)		;5351   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	cp 00dh		;5354   ; RETURN o boton
	jr nz,ofrece		;5356   ; ofrece: F1 cambia de objeto y RETURN lo da
	ld (hl),02bh		;5358   ; "tiene impresora?"
	xor a			;535a
	ld (0c30dh),a		;535b   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	jp otra_frase		;535e   ; otra_frase: La frase de 0xC307, desde el principio
impresora:		; Y o N
	ld a,(hl)			;5361
	cp 02bh		;5362   ; la de la impresora
	jr nz,ofrece		;5364   ; ofrece: F1 cambia de objeto y RETURN lo da
	ld a,(0c2e0h)		;5366   ; 0xC2E0 0xFF: noticia del final; 0xF0: la clave ONNIJ
	or a			;5369
	ret m			;536a   ; bit 7: nada que hacer
	ld a,(0c30dh)		;536b   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	cp 059h		;536e   ; 'Y'
	jr z,L_5375		;5370
	cp 04eh		;5372   ; 'N'
	ret nz			;5374
L_5375:
	call nombre_en_minusculas		;5375   ; nombre_en_minusculas: Deja en mayuscula solo la primera de cada palabra
	ld a,0ffh		;5378   ; a la noticia
	ld (0c2e0h),a		;537a   ; 0xC2E0 0xFF: noticia del final; 0xF0: la clave ONNIJ
	ret			;537d
otra_frase:		; La frase de 0xC307, desde el principio
	xor a			;537e
	ld (0c309h),a		;537f   ; 0xC309 por donde va el texto
	ld (0c30ah),a		;5382   ; 0xC30A por donde va el texto (alta)
	ld (0c30dh),a		;5385   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ret			;5388
ofrece:		; F1 cambia de objeto y RETURN lo da
	call cambia_objeto		;5389   ; cambia_objeto: F1
	ld a,(0c30dh)		;538c   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	cp 00dh		;538f   ; RETURN
	ret nz			;5391
	ld a,(0c307h)		;5392   ; 0xC307 texto o paso en curso
	cp 018h		;5395   ; las respuestas no esperan tecla
	ret nc			;5397   ; ya se ha cerrado el trato
	ld a,(0c305h)		;5398   ; 0xC305 0x80: hay un objeto escrito
	or a			;539b
	jp p,otra_frase		;539c   ; no hay ninguno elegido
	ld a,(0c303h)		;539f   ; 0xC303 objeto que se ofrece
	cp 015h		;53a2   ; "eso es todo"
	ret z			;53a4
	ld hl,054d0h		;53a5   ; la tabla de lo que quiere cada uno: siempre la misma
	ld a,(0c329h)		;53a8   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	add a,(hl)			;53ab
	inc hl			;53ac
	ld h,(hl)			;53ad
	jr nc,L_53B1		;53ae
	inc h			;53b0
L_53B1:
	ld l,a			;53b1
	ld a,(0c303h)		;53b2   ; 0xC303 objeto que se ofrece
	cp (hl)			;53b5   ; es lo primero que quiere?
	jr z,trato		;53b6   ; trato: Acepta el objeto
	ld a,00ch		;53b8   ; o lo segundo, 12 mas alla
	add a,l			;53ba   ; HL + A
	ld l,a			;53bb
	jr nc,L_53BF		;53bc
	inc h			;53be   ; con su acarreo
L_53BF:
	ld a,(0c303h)		;53bf   ; 0xC303 objeto que se ofrece
	cp (hl)			;53c2
	jr nz,no_lo_quiere		;53c3   ; ninguna de las dos
trato:		; Acepta el objeto
	or a			;53c5   ; el dinero no se gasta entero
	jr z,paga		;53c6   ; paga: 50 cientos
	ld hl,0c382h		;53c8   ; 0xC382 lo que se lleva: [0] cientos de dolares, 0xFF en el robot, 0xFE dado
	add a,l			;53cb   ; HL + A
	ld l,a			;53cc
	jr nc,L_53D0		;53cd
	inc h			;53cf   ; con su acarreo
L_53D0:
	ld (hl),0feh		;53d0   ; dado
	jr da_su_trozo		;53d2   ; da_su_trozo: Y el trozo es nuestro
paga:		; 50 cientos: 5.000 dolares, sin mirar si los hay
	ld a,(0c382h)		;53d4   ; 0xC382 lo que se lleva: [0] cientos de dolares, 0xFF en el robot, 0xFE dado
	sub 032h		;53d7   ; 50 cientos
	ld (0c382h),a		;53d9   ; 0xC382 lo que se lleva: [0] cientos de dolares, 0xFF en el robot, 0xFE dado
da_su_trozo:		; Y el trozo es nuestro
	ld hl,0c361h		;53dc   ; 0xC361 trozo entregado en cada sitio (12)
	ld a,(0c329h)		;53df   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	add a,l			;53e2   ; HL + A
	ld l,a			;53e3
	jr nc,L_53E7		;53e4
	inc h			;53e6   ; con su acarreo
L_53E7:
	ld (hl),001h		;53e7   ; el de este sitio
	ld a,0ffh		;53e9   ; empieza la entrega
	ld (0c302h),a		;53eb   ; 0xC302 0xFF: trato hecho; 1: compra hecha
	ld a,(0c329h)		;53ee   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	add a,018h		;53f1   ; "trato hecho"
	ld (0c307h),a		;53f3   ; 0xC307 texto o paso en curso
	jp otra_frase		;53f6   ; otra_frase: La frase de 0xC307, desde el principio
no_lo_quiere:		; "Eso no"
	ld a,(0c329h)		;53f9   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	add a,00ch		;53fc   ; la negativa de este sitio
	ld (0c307h),a		;53fe   ; 0xC307 texto o paso en curso
	jp otra_frase		;5401   ; otra_frase: La frase de 0xC307, desde el principio
se_va:		; No tiene nada que vender: sigue su camino
	ld hl,0c2fah		;5404   ; 0xC2FA X del espia en la calle
	dec (hl)			;5407   ; un paso
	ld a,004h		;5408   ; orden 4: llamar
	ld (0c322h),a		;540a   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	xor a			;540d
	ld (0c36fh),a		;540e   ; 0xC36F 0xFF: ya se ha hablado con este espia
	jp otra_frase		;5411   ; otra_frase: La frase de 0xC307, desde el principio
compra_o_no:		; F4 si, F5 no
	ld a,(0c30dh)		;5414   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	cp 005h		;5417   ; F5
	jr nz,compra		;5419   ; compra: F4
	xor a			;541b
	ld (0c30dh),a		;541c   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld hl,05bc7h		;541f   ; "no"
	ld b,008h		;5422   ; ocho letras
L_5424:
	push bc			;5424
	ld a,(hl)			;5425
	inc hl			;5426
	ld (0c30fh),a		;5427   ; 0xC30F letra que se pinta
	ld (0c310h),a		;542a   ; 0xC310 la siguiente: por si es una marca sonora
	push hl			;542d
	call 0a59bh		;542e   ; b01 escribe_letra: La letra de 0xC30F en el cursor
	call suena_letra		;5431   ; suena_letra: El golpe de cada letra
	pop hl			;5434
	pop bc			;5435
	djnz L_5424		;5436
siguiente_objeto:		; El que venda detras de este
	ld a,(0c306h)		;5438   ; 0xC306 objeto que vende el espia
	call busca_objeto		;543b   ; busca_objeto: El siguiente objeto que tenga el espia de este sitio
	cp 016h		;543e
	jr z,se_va		;5440   ; se_va: No tiene nada que vender
	ld a,(0c329h)		;5442   ; la frase de este sitio
	add a,02ch		;5445   ; "quieres comprar" de este sitio
	ld (0c307h),a		;5447   ; 0xC307 texto o paso en curso
	jp otra_frase		;544a   ; otra_frase: La frase de 0xC307, desde el principio
compra:		; F4
	ld a,(0c30dh)		;544d   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	cp 004h		;5450
	ret nz			;5452
	xor a			;5453
	ld (0c30dh),a		;5454   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld b,008h		;5457   ; ocho letras
	ld hl,05bcfh		;5459   ; "si"
L_545C:
	push bc			;545c
	ld a,(hl)			;545d
	inc hl			;545e
	ld (0c30fh),a		;545f   ; 0xC30F letra que se pinta
	ld (0c310h),a		;5462   ; 0xC310 la siguiente: por si es una marca sonora
	push hl			;5465
	call 0a59bh		;5466   ; b01 escribe_letra: La letra de 0xC30F en el cursor
	call suena_letra		;5469   ; suena_letra: El golpe de cada letra
	pop hl			;546c
	pop bc			;546d
	djnz L_545C		;546e
	ld a,(0c303h)		;5470   ; 0xC303 objeto que se ofrece
	ld hl,05489h		;5473   ; el precio
	add a,l			;5476   ; HL + A
	ld l,a			;5477
	jr nc,L_547B		;5478
	inc h			;547a   ; con su acarreo
L_547B:
	ld a,(0c382h)		;547b   ; 0xC382 lo que se lleva: [0] cientos de dolares, 0xFF en el robot, 0xFE dado
	cp (hl)			;547e   ; llega el dinero?
	jr nc,$+31		;547f
	ld a,028h		;5481   ; "eso no llega"
	ld (0c307h),a		;5483   ; 0xC307 texto o paso en curso
	jp otra_frase		;5486   ; otra_frase: La frase de 0xC307, desde el principio

; ----------------------------------------------------------------------
; DATOS t_precios: Lo que vale cada objeto, en cientos de dolares; el 0 es el
;   pago en metalico
;   0x5489..0x549e  (21 bytes)
DATA_t_precios:
	defb 032h,003h,003h,014h,014h,009h,05fh,00fh,002h,014h,014h,05fh,002h,00ah,00ah,00fh,00ah,032h,00ah,005h,007h	; 5489  2....._...._.....2...

; ======================================================================
; CODIGO 0x549e..0x54c2  (36 bytes)
; ======================================================================


pagado:		; Se resta y el objeto cambia de manos
	ld a,(0c382h)		;549e   ; 0xC382 lo que se lleva: [0] cientos de dolares, 0xFF en el robot, 0xFE dado
	sub (hl)			;54a1   ; se paga
	ld (0c382h),a		;54a2   ; 0xC382 lo que se lleva: [0] cientos de dolares, 0xFF en el robot, 0xFE dado
	ld a,(0c303h)		;54a5   ; 0xC303 objeto que se ofrece
	cp 016h		;54a8
	jr c,L_54AE		;54aa
	sub 016h		;54ac
L_54AE:
	ld hl,0c382h		;54ae   ; 0xC382 lo que se lleva: [0] cientos de dolares, 0xFF en el robot, 0xFE dado
	add a,l			;54b1   ; HL + A
	ld l,a			;54b2
	jr nc,L_54B6		;54b3
	inc h			;54b5   ; con su acarreo
L_54B6:
	ld a,0ffh		;54b6   ; lo lleva el robot
	ld (hl),a			;54b8   ; del robot
	ld (0c36fh),a		;54b9   ; 0xC36F 0xFF: ya se ha hablado con este espia
	ld a,001h		;54bc   ; empieza la entrega
	ld (0c302h),a		;54be   ; 0xC302 0xFF: trato hecho; 1: compra hecha
	ret			;54c1

; ----------------------------------------------------------------------
; DATOS t_repartos: Ocho punteros a siete repartos; el juego solo usa el
;   ultimo, que es el primero
;   0x54c2..0x54d2  (16 bytes)
DATA_t_repartos:
	defw 054d2h,054eah,05502h,0551ah,05532h,0554ah,05562h,054d2h	; 54c2

; ----------------------------------------------------------------------
; DATOS t_quiere: Siete repartos de 24 bytes: lo primero y lo segundo que
;   acepta cada sitio (0xFF: nadie)
;   0x54d2..0x557a  (168 bytes)
DATA_t_quiere:
	defb 00ah,005h,00bh,00ch,002h,001h,0ffh,00fh,004h,0ffh,010h,000h	; 54d2  ............
	defb 00ah,002h,00bh,00bh,00ch,00ah,0ffh,00ch,00bh,0ffh,00fh,000h	; 54de  ............
	defb 00ah,005h,00bh,00ch,004h,001h,0ffh,00fh,002h,0ffh,010h,000h	; 54ea  ............
	defb 00ah,002h,00bh,00bh,00ch,00ah,0ffh,00ch,00bh,0ffh,00fh,000h	; 54f6  ............
	defb 009h,005h,00bh,00ch,004h,001h,0ffh,00fh,002h,0ffh,010h,000h	; 5502  ............
	defb 009h,002h,00bh,00bh,00ch,00ah,0ffh,00ch,00bh,0ffh,00fh,000h	; 550e  ............
	defb 00ah,005h,00bh,00ch,002h,001h,0ffh,010h,004h,0ffh,00fh,000h	; 551a  ............
	defb 00ah,002h,00bh,00bh,00ch,00ah,0ffh,00ch,00bh,0ffh,010h,000h	; 5526  ............
	defb 009h,005h,00bh,00ch,002h,001h,0ffh,010h,004h,0ffh,00fh,000h	; 5532  ............
	defb 009h,002h,00bh,00bh,00ch,00ah,0ffh,00ch,00bh,0ffh,010h,000h	; 553e  ............
	defb 00ah,005h,00bh,00ch,004h,001h,0ffh,010h,002h,0ffh,00fh,000h	; 554a  ............
	defb 00ah,002h,00bh,00bh,00ch,00ah,0ffh,00ch,00bh,0ffh,010h,000h	; 5556  ............
	defb 009h,005h,00bh,00ch,004h,001h,0ffh,010h,002h,0ffh,00fh,000h	; 5562  ............
	defb 009h,002h,00bh,00bh,00ch,00ah,0ffh,00ch,00bh,0ffh,010h,000h	; 556e  ............

; ======================================================================
; CODIGO 0x557a..0x59a2  (1064 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- Arriba: la calle ---
; ----------------------------------------------------------------------
calle:		; La camara, el espia que llega y el encuentro
	ld a,(0c37eh)		;557a   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 001h		;557d   ; en la charla
	jr nz,calle_sin_charla		;557f   ; calle_sin_charla: Hay luz o camara?
	call cambia_objeto		;5581   ; cambia_objeto: F1
	ld a,(0c30dh)		;5584   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	cp 003h		;5587   ; F3: mirar el documento
	jr nz,calle_sin_charla		;5589   ; calle_sin_charla: Hay luz o camara?
	xor a			;558b
	ld (0c30dh),a		;558c   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld a,006h		;558f   ; fase 6
	ld (0c37eh),a		;5591   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	call 0a942h		;5594   ; b01 limpia_todo: Pantalla vacia y cursor arriba
	ld hl,00000h		;5597
	ld (0c2dch),hl		;559a   ; que se pinte
	ret			;559d
calle_sin_charla:		; Hay luz o camara?
	ld a,(0c329h)		;559e   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	cp 006h		;55a1   ; bajo tierra no
	jr z,L_55B3		;55a3
	ld a,(0c2f3h)		;55a5   ; 0xC2F3 0x80: es de noche en el sitio
	or a			;55a8   ; de dia
	jp p,anda_espia		;55a9   ; anda_espia: Un paso cada 4 cuadros
	ld a,(0c2f4h)		;55ac   ; 0xC2F4 0x80: camara infrarroja puesta
	or a			;55af
	jp m,anda_espia		;55b0   ; de noche, con camara
L_55B3:
	jp encuentro		;55b3   ; encuentro: Se ha cruzado con el centro de la ventana?
anda_espia:		; Un paso cada 4 cuadros
	ld a,(0c2eah)		;55b6   ; 0xC2EA reloj: sube cada 4 cuadros
	and 003h		;55b9   ; cada 4 cuadros
	ld hl,0c2ebh		;55bb   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	or (hl)			;55be   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	jr nz,L_55B3		;55bf
	ld a,(0c2deh)		;55c1   ; 0xC2DE 0x80: mirando la calle, sin llamar al espia
	or a			;55c4
	jp m,mueve_camara		;55c5   ; no se le ha llamado: solo se mueve la camara
	ld hl,0c2e1h		;55c8   ; 0xC2E1 paso del andar del espia
	ld a,(hl)			;55cb   ; 0xC2E1 paso del andar del espia
	dec a			;55cc
	jp p,L_55D2		;55cd   ; sigue la cuenta
	ld a,030h		;55d0   ; otra vez desde 48
L_55D2:
	ld (hl),a			;55d2
	cp 020h		;55d3   ; de 32 a 48 esta parado
	jr nc,espia_parado		;55d5   ; espia_parado: Se mueve en el sitio
	ld a,(0c2fah)		;55d7   ; 0xC2FA X del espia en la calle
	dec a			;55da   ; 4 puntos menos por paso de camara: va a la izquierda
	cp 02ah		;55db   ; el borde de la izquierda
	jr nc,L_55E5		;55dd   ; se ha salido de la calle
	pop hl			;55df
	ld b,001h		;55e0   ; como si se pidiera bajar... y vuelve a subir
	jp baja		;55e2   ; baja: Empieza a bajar
L_55E5:
	ld (0c2fah),a		;55e5   ; 0xC2FA X del espia en la calle
	ld b,05dh		;55e8   ; cada cuatro, el pie
	ld a,(hl)			;55ea
	and 003h		;55eb
	jr nz,L_55F4		;55ed
	call suena_paso		;55ef   ; un paso
	ld b,05fh		;55f2   ; 0x5F: el pie en alto
L_55F4:
	ld a,b			;55f4
	ld (0c2fbh),a		;55f5   ; 0xC2FB Y del espia
	xor a			;55f8
	ld (0c2f8h),a		;55f9   ; 0xC2F8 postura del espia
	jr mueve_camara		;55fc   ; mueve_camara: Izquierda y derecha
espia_parado:		; Se mueve en el sitio
	call 082eeh		;55fe   ; b01 azar: Un numero al azar en L
	rrca			;5601
	ld a,000h		;5602   ; una de cada dos veces
	jr c,L_5608		;5604
	ld a,00ah		;5606   ; mira a otro lado
L_5608:
	ld (0c2f8h),a		;5608   ; 0xC2F8 postura del espia
	ld a,05fh		;560b
	ld (0c2fbh),a		;560d   ; 0xC2FB Y del espia
mueve_camara:		; Izquierda y derecha
	ld hl,0c32ah		;5610   ; 0xC32A a donde mira la camara (0 a 22)
	ld a,(0c373h)		;5613   ; 0xC373 mando: un 0 en cada direccion o boton
	and 008h		;5616   ; derecha
	jr nz,L_5623		;5618
	ld a,(hl)			;561a   ; 0xC32A a donde mira la camara (0 a 22)
	cp 016h		;561b   ; 22 pasos
	jr z,repinta_calle		;561d   ; repinta_calle: La vista y el espia
	inc (hl)			;561f   ; 0xC32A a donde mira la camara (0 a 22)
	jp repinta_calle		;5620   ; repinta_calle: La vista y el espia
L_5623:
	ld a,(0c373h)		;5623   ; 0xC373 mando: un 0 en cada direccion o boton
	and 004h		;5626   ; izquierda
	jr nz,repinta_calle		;5628   ; repinta_calle: La vista y el espia
	ld a,(hl)			;562a
	or a			;562b
	jr z,repinta_calle		;562c   ; repinta_calle: La vista y el espia
	dec (hl)			;562e
repinta_calle:		; La vista y el espia
	call 0a8eah		;562f   ; b01 pinta_calle: La vista y, si se ha llamado, el espia
encuentro:		; Se ha cruzado con el centro de la ventana?
	ld a,(0c2f9h)		;5632   ; 0xC2F9 paso de la entrega
	or a			;5635
	ret nz			;5636
	ld a,(0c37eh)		;5637   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	cp 006h		;563a
	ret z			;563c
cara_a_cara:		; Mide la distancia
	ld a,(0c302h)		;563d   ; 0xC302 0xFF: trato hecho; 1: compra hecha
	or a			;5640
	ret nz			;5641
	ld a,(0c32ah)		;5642   ; 0xC32A a donde mira la camara (0 a 22)
	add a,a			;5645
	add a,a			;5646
	ld b,a			;5647
	ld a,(0c2fah)		;5648   ; 0xC2FA X del espia en la calle
	sub b			;564b
	cp 042h		;564c   ; justo delante
	ret nz			;564e
	xor a			;564f
	ld (0c309h),a		;5650   ; 0xC309 por donde va el texto
	ld (0c30ah),a		;5653   ; 0xC30A por donde va el texto (alta)
	ld a,(0c329h)		;5656   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	cp 009h		;5659   ; Washington
	jr z,pide_algo		;565b   ; pide_algo: Ofrece el trozo a cambio de algo
	ld hl,0c361h		;565d   ; 0xC361 trozo entregado en cada sitio (12)
	add a,l			;5660   ; HL + A
	ld l,a			;5661
	jr nc,L_5665		;5662
	inc h			;5664   ; con su acarreo
L_5665:
	ld a,(hl)			;5665
	or a			;5666
	jr z,pide_algo		;5667   ; su trozo aun lo tiene el: hay que darle algo
	ld a,(0c36fh)		;5669   ; 0xC36F 0xFF: ya se ha hablado con este espia
	cp 0ffh		;566c   ; ya vendia
	jr z,L_5686		;566e
	ld a,0ffh		;5670   ; ya se ha hablado con el
	ld (0c36fh),a		;5672   ; desde ahora vende
	xor a			;5675
	ld (0c306h),a		;5676   ; 0xC306 objeto que vende el espia
	ld a,001h		;5679   ; la charla
	ld (0c37eh),a		;567b   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	call 0a973h		;567e   ; b01 limpia_texto: Borra la parte del texto y pone el cursor en su fila
	ld a,005h		;5681   ; orden 5: leer lo que dice
	ld (0c322h),a		;5683   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
L_5686:
	ld a,(0c306h)		;5686   ; 0xC306 objeto que vende el espia
	call busca_objeto		;5689   ; busca_objeto: El siguiente objeto que tenga el espia de este sitio
	cp 016h		;568c   ; no le queda nada
	jp z,se_va		;568e   ; se_va: No tiene nada que vender
	ld a,(0c329h)		;5691   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	add a,02ch		;5694   ; "quieres comprar..."
	ld (0c307h),a		;5696   ; 0xC307 texto o paso en curso
	pop af			;5699   ; tira dos vueltas de la pila
	pop af			;569a
	jp 08033h		;569b   ; b01 bucle: El bucle principal
pide_algo:		; Ofrece el trozo a cambio de algo
	ld a,(0c329h)		;569e   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	ld (0c307h),a		;56a1   ; 0xC307 texto o paso en curso
	ld a,001h		;56a4
	ld (0c37eh),a		;56a6   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	call 0a973h		;56a9   ; b01 limpia_texto: Borra la parte del texto y pone el cursor en su fila
	ld a,005h		;56ac   ; orden 5: leer
	ld (0c322h),a		;56ae   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	ret			;56b1

; ----------------------------------------------------------------------
; --- El ascensor ---
; ----------------------------------------------------------------------
sube_o_baja:		; Un paso de los 48
	ld a,(0c321h)		;56b2   ; 0xC321 0xFF: hay un aviso y el robot no anda
	or a			;56b5   ; hay un aviso: no se mueve
	ret m			;56b6   ; bit 7: nada que hacer
	ld a,(0c2eah)		;56b7   ; 0xC2EA reloj: sube cada 4 cuadros
	and 003h		;56ba   ; uno cada 4 cuadros
	ld hl,0c2ebh		;56bc   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	or (hl)			;56bf   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	ret nz			;56c0
	call que_hay_encima		;56c1   ; que_hay_encima: A = el sitio que queda encima del robot, o 0xFF
	cp 0ffh		;56c4   ; no hay sitio
	ret z			;56c6
	ld (0c002h),a		;56c7   ; 0xC002 sitio que hay encima del robot
	ld hl,0c323h		;56ca   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	ld a,(0c322h)		;56cd   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	cp 001h		;56d0   ; 1: subir
	jr z,sube		;56d2   ; sube: Hacia arriba
	cp 002h		;56d4   ; 2: bajar
	ret nz			;56d6
	xor a			;56d7
	ld (0c2deh),a		;56d8   ; 0xC2DE 0x80: mirando la calle, sin llamar al espia
	ld a,(0c795h)		;56db   ; los botones estan cambiando
	or a			;56de
	ret nz			;56df
	ld a,(hl)			;56e0   ; 0xC323 altura del robot: 0x30 abajo, 0 arriba
	cp 030h		;56e1   ; ha llegado abajo
	jr nz,L_56ED		;56e3
	xor a			;56e5
	ld (0c322h),a		;56e6   ; 0xC322 orden en curso: 0 conducir, 1 subir, 2 bajar, 3 camara, 4 llamar, 5 leer
	ld (0c30dh),a		;56e9   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ret			;56ec
L_56ED:
	inc (hl)			;56ed
	cp 00ah		;56ee   ; los diez primeros tapan la ventana
	jr nc,L_56FB		;56f0
	push hl			;56f2
	ld hl,0c324h		;56f3   ; 0xC324 columnas de la ventana que tapa el borde
	inc (hl)			;56f6   ; 0xC324 columnas de la ventana que tapa el borde
	call suena_tapa		;56f7   ; suena_tapa: Al empezar a taparse
	pop hl			;56fa
L_56FB:
	ld a,(hl)			;56fb
	cp 020h		;56fc   ; a los 32 cambia lo que se ve
	jr nz,L_5718		;56fe
	ld a,006h		;5700   ; bajo tierra
	ld (0c329h),a		;5702   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	ld a,0e0h		;5705   ; el espia, fuera
	ld (0c2fah),a		;5707   ; 0xC2FA X del espia en la calle
	xor a			;570a
	ld (0c32ah),a		;570b   ; 0xC32A a donde mira la camara (0 a 22)
	ld (0c2f9h),a		;570e   ; 0xC2F9 paso de la entrega
	dec a			;5711
	ld (0c303h),a		;5712   ; 0xC303 objeto que se ofrece
	jp 0a58bh		;5715   ; b01 deja_vista: Decorado del sitio y fase del panel
L_5718:
	cp 027h		;5718   ; los ultimos nueve
	jr c,L_5723		;571a   ; los ultimos la destapan
	ld hl,0c324h		;571c   ; 0xC324 columnas de la ventana que tapa el borde
	dec (hl)			;571f   ; 0xC324 columnas de la ventana que tapa el borde
	call suena_destapa		;5720   ; suena_destapa: Al empezar a destaparse la ventana del ascensor
L_5723:
	jp 0a1edh		;5723   ; b01 pinta_vista: Lo que se ve por la ventana
sube:		; Hacia arriba
	ld a,(hl)			;5726
	or a			;5727
	jr nz,L_573A		;5728   ; ha llegado
	ld a,080h		;572a   ; a mirar la calle
	ld (0c2deh),a		;572c   ; 0xC2DE 0x80: mirando la calle, sin llamar al espia
	ld a,0e0h		;572f   ; el espia, fuera de la vista
	ld (0c2fah),a		;5731   ; 0xC2FA X del espia en la calle
	ld a,020h		;5734   ; parado al principio
	ld (0c2e1h),a		;5736   ; 0xC2E1 paso del andar del espia
	ret			;5739
L_573A:
	dec (hl)			;573a
	cp 027h		;573b   ; al salir se tapa
	jr c,L_5748		;573d
	push hl			;573f
	ld hl,0c324h		;5740   ; 0xC324 columnas de la ventana que tapa el borde
	inc (hl)			;5743   ; 0xC324 columnas de la ventana que tapa el borde
	call suena_tapa		;5744   ; suena_tapa: Al empezar a taparse
	pop hl			;5747
L_5748:
	ld a,(hl)			;5748
	cp 020h		;5749   ; a los 32
	jr nz,L_575B		;574b
	ld a,(0c002h)		;574d   ; el sitio que hay encima
	ld (0c329h),a		;5750   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	call 0a58bh		;5753   ; su decorado
	xor a			;5756
	ld (0c36fh),a		;5757   ; 0xC36F 0xFF: ya se ha hablado con este espia
	ret			;575a
L_575B:
	cp 00ah		;575b   ; y se destapa
	jr nc,L_5766		;575d
	ld hl,0c324h		;575f   ; 0xC324 columnas de la ventana que tapa el borde
	dec (hl)			;5762   ; 0xC324 columnas de la ventana que tapa el borde
	call suena_destapa		;5763   ; suena_destapa: Al empezar a destaparse la ventana del ascensor
L_5766:
	jp 0a1edh		;5766   ; b01 pinta_vista: Lo que se ve por la ventana

; ----------------------------------------------------------------------
; --- Bajo tierra: marcar casillas y andar ---
; ----------------------------------------------------------------------
conduce:		; Una vuelta de la conduccion
	ld a,(0c2ebh)		;5769   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	or a			;576c
	ret nz			;576d
	ld a,(0c315h)		;576e   ; 0xC315 0x80: el robot se mueve
	or a			;5771
	jp m,un_paso		;5772   ; ya anda
	ld a,(0c321h)		;5775   ; 0xC321 0xFF: hay un aviso y el robot no anda
	or a			;5778
	ret m			;5779   ; bit 7: nada que hacer
	ld a,(0c2edh)		;577a   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	ld hl,0c31ah		;577d   ; 0xC31A rumbo al que mira el robot
	cp (hl)			;5780   ; mira a donde se le ha pedido?
	jp nz,gira		;5781   ; gira: La vista da vueltas hasta el rumbo pedido
	ld a,(0c32fh)		;5784   ; 0xC32F lo recien pulsado
	ld b,00fh		;5787
	and b			;5789   ; solo las direcciones recien pulsadas
	cp b			;578a
	jr z,boton_andar		;578b   ; boton_andar: Con el boton echa a andar
	xor b			;578d
	srl a		;578e   ; 1, 2, 4, 8 a 0, 1, 2, 4
	ld c,a			;5790
	ld hl,05bbdh		;5791   ; t_rumbo: De tecla a rumbo
	add a,l			;5794   ; HL + A
	ld l,a			;5795
	jr nc,L_5799		;5796
	inc h			;5798   ; con su acarreo
L_5799:
	ld a,(0c2edh)		;5799   ; el rumbo que pide
	cp (hl)			;579c
	jr z,marca		;579d   ; marca: Una casilla mas, si hay tunel
	ld a,(0c31bh)		;579f   ; con casillas marcadas no se gira
	or a			;57a2
	jr nz,deshace		;57a3   ; deshace: La contraria quita la ultima casilla
	ld a,(hl)			;57a5
	ld (0c2edh),a		;57a6   ; a girar
	ret			;57a9
deshace:		; La contraria quita la ultima casilla
	ld a,c			;57aa
	ex de,hl			;57ab
	ld hl,05bc2h		;57ac   ; t_contrario: De tecla a rumbo contrario
	add a,l			;57af   ; HL + A
	ld l,a			;57b0
	jr nc,L_57B4		;57b1
	inc h			;57b3   ; con su acarreo
L_57B4:
	ld a,(0c2edh)		;57b4   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	cp (hl)			;57b7
	jr nz,boton_andar		;57b8   ; boton_andar: Con el boton echa a andar
	ld a,(de)			;57ba
	ld (0c2eeh),a		;57bb   ; 0xC2EE sentido del paso que se deshace
	call quita_casilla		;57be   ; quita_casilla: Una casilla marcada menos
	xor a			;57c1
	ld (0c2ech),a		;57c2   ; sonido del panel
	call suena_panel		;57c5   ; suena_panel: Segun 0xC2EC
	ret			;57c8
marca:		; Una casilla mas, si hay tunel
	call 09e58h		;57c9   ; b01 casilla_marcada: HL = la casilla marcada, en el mapa de los tuneles
	ld b,(hl)			;57cc
	ld a,(0c2edh)		;57cd   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	ld hl,05bb5h		;57d0   ; t_bit_rumbo: Bit de cada rumbo en el mapa de los tuneles
	add a,l			;57d3   ; HL + A
	ld l,a			;57d4
	jr nc,L_57D8		;57d5
	inc h			;57d7   ; con su acarreo
L_57D8:
	ld a,(hl)			;57d8
	and b			;57d9   ; sale tunel por ahi?
	jp nz,pon_casilla		;57da   ; pon_casilla: Una casilla mas
	ret			;57dd
boton_andar:		; Con el boton echa a andar
	ld a,(0c315h)		;57de   ; 0xC315 0x80: el robot se mueve
	or a			;57e1
	jp m,anda		;57e2   ; anda: Si esta en marcha
	ld a,(0c32fh)		;57e5   ; 0xC32F lo recien pulsado
	and 010h		;57e8
	jr nz,anda		;57ea   ; anda: Si esta en marcha
	ld a,01fh		;57ec   ; lo pulsado se olvida
	ld (0c373h),a		;57ee   ; 0xC373 mando: un 0 en cada direccion o boton
	xor a			;57f1
	ld (0c30dh),a		;57f2   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld a,(0c31bh)		;57f5   ; si hay casillas marcadas
	or a			;57f8
	jr z,anda		;57f9   ; anda: Si esta en marcha
	ld a,080h		;57fb   ; en marcha
	ld (0c315h),a		;57fd   ; 0xC315 0x80: el robot se mueve
	call suena_motor		;5800   ; el motor
	call 08f86h		;5803   ; el sonido, a mano
anda:		; Si esta en marcha
	ld a,(0c315h)		;5806   ; 0xC315 0x80: el robot se mueve
	or a			;5809
	ret p			;580a
un_paso:		; Motor, satelites, velocidad y dibujo
	call satelites		;580b   ; satelites: Mira si alguno tiene debajo al robot
	xor a			;580e
	ld (0c30dh),a		;580f   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld a,(0c31bh)		;5812   ; 0xC31B casillas marcadas por andar
	cp 002h		;5815   ; las dos ultimas casillas: frena
	jr nc,L_5833		;5817
	ld hl,0c3e4h		;5819   ; 0xC3E4 cuanto cambia el tono del motor
	dec (hl)			;581c   ; 0xC3E4 cuanto cambia el tono del motor
	ld a,(hl)			;581d   ; 0xC3E4 cuanto cambia el tono del motor
	cp 030h		;581e
	jr nc,L_5824		;5820   ; con un tope
	ld (hl),030h		;5822   ; no baja de 48
L_5824:
	ld c,(hl)			;5824
	ld b,000h		;5825
	ld hl,(0c3e2h)		;5827   ; 0xC3E2 tono del motor
	or a			;582a   ; sin acarreo
	sbc hl,bc		;582b
	ld (0c3e2h),hl		;582d   ; 0xC3E2 tono del motor
	ex de,hl			;5830
	jr L_5850		;5831
L_5833:
	ld de,(0c3e2h)		;5833   ; si no, acelera
	ld hl,01428h		;5837   ; hasta aqui
	or a			;583a   ; sin acarreo
	sbc hl,de		;583b
	jr z,L_5850		;583d
	jr c,L_5850		;583f
	ld hl,0c3e4h		;5841   ; 0xC3E4 cuanto cambia el tono del motor
	inc (hl)			;5844   ; mas deprisa
	ld a,(hl)			;5845   ; 0xC3E4 cuanto cambia el tono del motor
	ex de,hl			;5846
	add a,l			;5847   ; HL + A
	ld l,a			;5848
	jr nc,L_584C		;5849
	inc h			;584b   ; con su acarreo
L_584C:
	ld (0c3e2h),hl		;584c   ; 0xC3E2 tono del motor
	ex de,hl			;584f   ; DE = el tono
L_5850:
	ld a,d			;5850   ; no puede pasar por 0x6F3 a 0x6FF
	cp 006h		;5851   ; el hueco que se salta
	jr nz,L_585F		;5853
	ld a,e			;5855
	cp 0f3h		;5856
	jr nc,L_585F		;5858
	ld a,0d3h		;585a   ; justo antes
	ld (0c3e2h),a		;585c   ; 0xC3E2 tono del motor
L_585F:
	call tono_motor		;585f   ; tono_motor: Lo pasa a los registros 4 y 5
	ld a,(0c31bh)		;5862   ; 0xC31B casillas marcadas por andar
	or a			;5865
	jp nz,en_marcha		;5866   ; en_marcha: La velocidad y lo que avanza
	ld a,(0c325h)		;5869   ; 0xC325 fotograma del tunel
	and 003h		;586c   ; los cuatro fotogramas
	ld (0c325h),a		;586e   ; 0xC325 fotograma del tunel
	jr nz,acaba_el_fotograma		;5871   ; le falta para el cuarto fotograma
	ld a,(0c327h)		;5873   ; 0xC327 0x80: acaba en una pared
	or a			;5876   ; acaba en pared?
	jp p,se_para		;5877   ; se_para: Ya ha llegado
	call 09e58h		;587a   ; b01 casilla_marcada: HL = la casilla marcada, en el mapa de los tuneles
	ld b,(hl)			;587d
	ld a,(0c2edh)		;587e   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	ld hl,05bb5h		;5881   ; t_bit_rumbo: Bit de cada rumbo en el mapa de los tuneles
	add a,l			;5884   ; HL + A
	ld l,a			;5885
	jr nc,L_5889		;5886
	inc h			;5888   ; con su acarreo
L_5889:
	ld a,(hl)			;5889
	and b			;588a
	jr nz,se_para		;588b   ; hay tunel delante
	ld a,004h		;588d   ; despacio
	ld (0c317h),a		;588f   ; 0xC317 velocidad
	call suma_velocidad		;5892   ; y pinta como llega a la pared
	ld a,(0c318h)		;5895   ; 0xC318 fotogramas que avanza
	ld hl,0c326h		;5898   ; 0xC326 fotograma del choque con la pared
	add a,(hl)			;589b   ; 0xC326 fotograma del choque con la pared
	ld (hl),a			;589c   ; un fotograma mas
	call 0a17eh		;589d   ; b01 pinta_choque: Los fotogramas de llegar a una pared
	ld a,(0c326h)		;58a0   ; 0xC326 fotograma del choque con la pared
	cp 004h		;58a3   ; los cuatro
	ret nz			;58a5
se_para:		; Ya ha llegado
	xor a			;58a6
	ld (0c315h),a		;58a7   ; 0xC315 0x80: el robot se mueve
	ld (0c31ch),a		;58aa   ; 0xC31C casillas deshechas (no se usa)
	ld (0c327h),a		;58ad   ; 0xC327 0x80: acaba en una pared
	ld (0c317h),a		;58b0   ; 0xC317 velocidad
	ld (0c326h),a		;58b3   ; 0xC326 fotograma del choque con la pared
	call calla		;58b6   ; calla el motor
	ld hl,(0c378h)		;58b9   ; la marca, donde el robot
	ld (0c376h),hl		;58bc   ; 0xC376 casilla marcada en el mapa
	ld a,(0c37bh)		;58bf   ; 0xC37B X de la marca
	ld (0c37ah),a		;58c2   ; 0xC37A X del robot en el mapa
	ld a,(0c37dh)		;58c5   ; 0xC37D Y de la marca
	ld (0c37ch),a		;58c8   ; 0xC37C Y del robot en el mapa
	ret			;58cb
acaba_el_fotograma:		; Hasta que quede quieto en la casilla
	ld a,004h		;58cc
	ld (0c317h),a		;58ce   ; 0xC317 velocidad
	call suma_velocidad		;58d1   ; suma_velocidad: Parte entera y parte fina
	ld a,(0c318h)		;58d4   ; 0xC318 fotogramas que avanza
	ld hl,0c325h		;58d7   ; 0xC325 fotograma del tunel
	add a,(hl)			;58da   ; 0xC325 fotograma del tunel
	ld (hl),a			;58db   ; 0xC325 fotograma del tunel
	jp 0a189h		;58dc   ; b01 pinta_tunel: El fotograma del tunel
gira:		; La vista da vueltas hasta el rumbo pedido
	ld a,(0c2edh)		;58df   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	ld hl,05bb9h		;58e2   ; el angulo de cada rumbo
	add a,l			;58e5   ; HL + A
	ld l,a			;58e6
	jr nc,L_58EA		;58e7
	inc h			;58e9   ; con su acarreo
L_58EA:
	ld (0c003h),hl		;58ea   ; 0xC003 angulo al que tiene que llegar el giro
	ld de,0c32ch		;58ed   ; 0xC32C angulo de la vista en el cruce
	ex de,hl			;58f0
	ld a,(0c2edh)		;58f1   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	or a			;58f4
	jr nz,L_58FC		;58f5
	ld a,(hl)			;58f7
	cp 078h		;58f8   ; mas alla de tres cuartos: por el otro lado
	jr nc,L_590A		;58fa   ; el norte es 0 y tambien 160
L_58FC:
	ex de,hl			;58fc
	ld a,(de)			;58fd
	sub (hl)			;58fe
	ex de,hl			;58ff
	cp 088h		;5900   ; por el lado mas corto
	jr c,L_5906		;5902   ; la diferencia, en la vuelta de 160
	sub 038h		;5904
L_5906:
	cp 051h		;5906   ; menos de media vuelta
	jr c,L_5913		;5908
L_590A:
	inc (hl)			;590a
	ld a,(hl)			;590b
	cp 0a0h		;590c   ; 160 columnas
	jr c,L_591B		;590e
	xor a			;5910   ; da la vuelta
	jr L_591B		;5911
L_5913:
	dec (hl)			;5913
	ld a,(hl)			;5914
	cp 0f0h		;5915
	jr c,L_591B		;5917
	ld a,09fh		;5919   ; por el otro lado
L_591B:
	ld (hl),a			;591b
	call 0a1edh		;591c   ; b01 pinta_vista: Lo que se ve por la ventana
	ld hl,(0c003h)		;591f   ; 0xC003 angulo al que tiene que llegar el giro
	ld a,(0c32ch)		;5922   ; 0xC32C angulo de la vista en el cruce
	cp (hl)			;5925
	ret nz			;5926   ; todavia no
	ld a,(0c2edh)		;5927   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	ld (0c31ah),a		;592a   ; 0xC31A rumbo al que mira el robot
	xor a			;592d
	ld (0c315h),a		;592e   ; 0xC315 0x80: el robot se mueve
	ret			;5931
en_marcha:		; La velocidad y lo que avanza
	ld a,(0c2eah)		;5932   ; 0xC2EA reloj: sube cada 4 cuadros
	and 007h		;5935   ; cambia cada 8 cuadros
	ld hl,0c2ebh		;5937   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	or (hl)			;593a   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	jr nz,avanza		;593b   ; avanza: Fotogramas de este cuadro
	ld a,(0c31bh)		;593d   ; 0xC31B casillas marcadas por andar
	cp 004h		;5940   ; segun las casillas que faltan
	jr c,L_5946		;5942
	ld a,004h		;5944   ; cuatro o mas: a tope
L_5946:
	ld hl,059a2h		;5946   ; la velocidad que toca
	add a,l			;5949   ; HL + A
	ld l,a			;594a
	jr nc,L_594E		;594b
	inc h			;594d   ; con su acarreo
L_594E:
	ld de,0c317h		;594e   ; 0xC317 velocidad
	ld a,(de)			;5951
	cp (hl)			;5952
	ex de,hl			;5953
	jr z,avanza		;5954   ; avanza: Fotogramas de este cuadro
	jr nc,L_595B		;5956
	inc (hl)			;5958
	jr avanza		;5959   ; avanza: Fotogramas de este cuadro
L_595B:
	dec (hl)			;595b
avanza:		; Fotogramas de este cuadro
	call suma_velocidad		;595c   ; suma_velocidad: Parte entera y parte fina
	ld a,(0c318h)		;595f   ; 0xC318 fotogramas que avanza
	or a			;5962
	ret z			;5963   ; 0: nada que hacer
	ld hl,0c325h		;5964   ; 0xC325 fotograma del tunel
	add a,(hl)			;5967   ; 0xC325 fotograma del tunel
	and 01fh		;5968   ; 32 por casilla
	ld (hl),a			;596a   ; 0xC325 fotograma del tunel
	ld a,(0c31bh)		;596b   ; 0xC31B casillas marcadas por andar
	or a			;596e
	jr z,repinta_tunel		;596f   ; repinta_tunel: El fotograma que toca
	ld a,(hl)			;5971   ; 0xC325 fotograma del tunel
	and 007h		;5972   ; cada 8, un cuarto de casilla en el mapa
	jr nz,repinta_tunel		;5974   ; repinta_tunel: El fotograma que toca
	ld a,(0c31ah)		;5976   ; x 2
	add a,a			;5979
	ld hl,059a7h		;597a   ; t_cuarto: X e Y de un cuarto de casilla en cada rumbo
	add a,l			;597d   ; HL + A
	ld l,a			;597e
	jr nc,L_5982		;597f
	inc h			;5981   ; con su acarreo
L_5982:
	ld a,(0c37ah)		;5982   ; 0xC37A X del robot en el mapa
	add a,(hl)			;5985
	ld (0c37ah),a		;5986   ; 0xC37A X del robot en el mapa
	inc hl			;5989
	ld a,(0c37ch)		;598a   ; 0xC37C Y del robot en el mapa
	add a,(hl)			;598d
	ld (0c37ch),a		;598e   ; 0xC37C Y del robot en el mapa
	ld a,(0c325h)		;5991   ; 0xC325 fotograma del tunel
	and 01fh		;5994   ; casilla entera
	jr nz,repinta_tunel		;5996   ; repinta_tunel: El fotograma que toca
	ld hl,0c31bh		;5998   ; 0xC31B casillas marcadas por andar
	dec (hl)			;599b   ; una menos
	call cuenta_casilla		;599c   ; cuenta la casilla
repinta_tunel:		; El fotograma que toca
	jp 0a189h		;599f   ; b01 pinta_tunel: El fotograma del tunel

; ----------------------------------------------------------------------
; DATOS t_velocidad: Velocidad con 0 a 4 casillas por delante, en
;   dieciseisavos
;   0x59a2..0x59a7  (5 bytes)
DATA_t_velocidad:
	defb 004h,008h,00ch,010h,010h	; 59a2

; ----------------------------------------------------------------------
; DATOS t_cuarto: X e Y de un cuarto de casilla en cada rumbo
;   0x59a7..0x59af  (8 bytes)
DATA_t_cuarto:
	defb 000h,0feh	; 59a7
	defb 000h,002h	; 59a9
	defb 001h,000h	; 59ab
	defb 0ffh,000h	; 59ad

; ======================================================================
; CODIGO 0x59af..0x5ade  (303 bytes)
; ======================================================================


suma_velocidad:		; Parte entera y parte fina
	ld de,0c318h		;59af   ; 0xC318 fotogramas que avanza
	ld hl,0c316h		;59b2   ; 0xC316 parte fina del avance
	ld a,(0c317h)		;59b5   ; 0xC317 velocidad
	push af			;59b8
	rrca			;59b9   ; la entera
	rrca			;59ba
	rrca			;59bb
	rrca			;59bc
	and 00fh		;59bd
	ld (de),a			;59bf
	pop af			;59c0
	and 00fh		;59c1   ; la fina
	add a,(hl)			;59c3   ; 0xC316 parte fina del avance
	cp 010h		;59c4   ; se lleva una?
	jr c,L_59CB		;59c6
	ex de,hl			;59c8
	inc (hl)			;59c9   ; se lleva una
	ex de,hl			;59ca
L_59CB:
	and 00fh		;59cb
	ld (hl),a			;59cd
	ret			;59ce
busca_objeto:		; El siguiente objeto que tenga el espia de este sitio
	inc a			;59cf
	cp 016h		;59d0   ; 22 objetos
	ret nc			;59d2
	ld (0c005h),a		;59d3   ; 0xC005 objeto que se mira
	push hl			;59d6
	ld hl,0c382h		;59d7   ; 0xC382 lo que se lleva: [0] cientos de dolares, 0xFF en el robot, 0xFE dado
	add a,l			;59da   ; HL + A
	ld l,a			;59db
	jr nc,L_59DF		;59dc
	inc h			;59de   ; con su acarreo
L_59DF:
	ld a,(0c329h)		;59df   ; 0xC329 sitio (0 a 0x0B; 6: bajo tierra)
	cp (hl)			;59e2
	pop hl			;59e3
	ld a,(0c005h)		;59e4   ; 0xC005 objeto que se mira
	jr nz,busca_objeto		;59e7   ; busca_objeto: El siguiente objeto que tenga el espia de este sitio
	ret			;59e9
nombre_en_minusculas:		; Deja en mayuscula solo la primera de cada palabra
	ld hl,0c348h		;59ea   ; 0xC348 final del nombre y de la respuesta
	ld b,018h		;59ed   ; el nombre y la respuesta, desde el final
L_59EF:
	ld a,(hl)			;59ef
	ld c,a			;59f0
	cp 020h		;59f1   ; el espacio
	jr z,L_5A0C		;59f3
	sub 041h		;59f5   ; de la A a la Z
	cp 01ah		;59f7   ; no es una letra
	jr nc,L_5A0C		;59f9
	ld a,b			;59fb
	dec a			;59fc
	jr z,L_5A0C		;59fd
	dec hl			;59ff
	ld a,(hl)			;5a00
	sub 041h		;5a01
	cp 01ah		;5a03   ; la de antes tampoco: es la primera
	jr nc,L_5A0C		;5a05
	ld a,c			;5a07
	add a,020h		;5a08   ; a minuscula
	inc hl			;5a0a
	ld (hl),a			;5a0b
L_5A0C:
	dec hl			;5a0c
	djnz L_59EF		;5a0d
	ret			;5a0f
satelites:		; Mira si alguno tiene debajo al robot
	ld a,(0c321h)		;5a10   ; 0xC321 0xFF: hay un aviso y el robot no anda
	or a			;5a13   ; hay un aviso
	ret m			;5a14   ; bit 7: nada que hacer
	ld a,(0c31fh)		;5a15   ; 0xC31F controles de seguridad pasados
	cp 004h		;5a18   ; pasados los cuatro controles, ya no ven
	ret nc			;5a1a
	ld a,(0c2e8h)		;5a1b   ; 0xC2E8 tregua de los satelites
	or a			;5a1e
	jr z,L_5A30		;5a1f   ; la tregua
	ld a,(0c2eah)		;5a21   ; 0xC2EA reloj: sube cada 4 cuadros
	and 001h		;5a24   ; baja cada 2 cuadros
	ld hl,0c2ebh		;5a26   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	or (hl)			;5a29   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	ret nz			;5a2a
	ld hl,0c2e8h		;5a2b   ; 0xC2E8 tregua de los satelites
	dec (hl)			;5a2e   ; 0xC2E8 tregua de los satelites
	ret			;5a2f
L_5A30:
	ld a,(0c37ch)		;5a30   ; 0xC37C Y del robot en el mapa
	ld b,a			;5a33
	ld a,(0c37ah)		;5a34   ; 0xC37A X del robot en el mapa
	ld c,a			;5a37
	ld hl,0c2e2h		;5a38   ; 0xC2E2 satelite 1, Y
	ld de,0c2e4h		;5a3b   ; 0xC2E4 satelite 1, X
	call lo_ve		;5a3e   ; el primero
	jr c,visto		;5a41   ; visto: Salta el control
	inc hl			;5a43
	inc de			;5a44
	call lo_ve		;5a45   ; el segundo
	ret nc			;5a48
visto:		; Salta el control
	ld a,0ffh		;5a49   ; el robot se queda parado
	ld (0c321h),a		;5a4b   ; 0xC321 0xFF: hay un aviso y el robot no anda
	ld a,(0c31fh)		;5a4e   ; 0xC31F controles de seguridad pasados
	add a,013h		;5a51   ; el que toca: 0x13 a 0x16
	ld (0c308h),a		;5a53   ; 0xC308 aviso pendiente de leer (F5)
	xor a			;5a56
	ld (0c30dh),a		;5a57   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ret			;5a5a
lo_ve:		; Acarreo si el satelite cubre al robot
	ld a,(hl)			;5a5b
	and 07fh		;5a5c
	cp 040h		;5a5e   ; sube y baja
	jr c,L_5A64		;5a60
	xor 07fh		;5a62   ; de vuelta
L_5A64:
	add a,0a2h		;5a64   ; 24 puntos de alto
	sub b			;5a66   ; lo que le falta en Y
	cp 018h		;5a67
	ret nc			;5a69
	ld a,(de)			;5a6a
	add a,006h		;5a6b   ; y 15 de ancho
	sub c			;5a6d   ; y en X
	cp 00fh		;5a6e
	ret			;5a70
entrega:		; El espia y el robot se dan las cosas
	ld a,(0c2eah)		;5a71   ; 0xC2EA reloj: sube cada 4 cuadros
	and 007h		;5a74   ; un paso cada 8 cuadros
	ld hl,0c2ebh		;5a76   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	or (hl)			;5a79   ; 0xC2EB vueltas del bucle desde el ultimo golpe del reloj
	ret nz			;5a7a
	ld hl,0c2f9h		;5a7b   ; 0xC2F9 paso de la entrega
	inc (hl)			;5a7e   ; 0xC2F9 paso de la entrega
	call suena_entrega		;5a7f   ; los dos ruidos
	ld a,(hl)			;5a82
	cp 01bh		;5a83   ; 28 pasos
	jr nc,fin_de_la_entrega		;5a85   ; fin_de_la_entrega: Tras un trato se ensena el documento
	ld (0c2f8h),a		;5a87   ; 0xC2F8 postura del espia
	ret			;5a8a
fin_de_la_entrega:		; Tras un trato se ensena el documento
	ld a,(0c302h)		;5a8b   ; 0xC302 0xFF: trato hecho; 1: compra hecha
	or a			;5a8e
	jp p,L_5A9A		;5a8f
	ld a,006h		;5a92   ; fase 6
	ld (0c37eh),a		;5a94   ; 0xC37E fase: 0 panel, 1 charla, 2 terminal, 3 laser, 4 hora, 6 documento
	call 0a942h		;5a97   ; b01 limpia_todo: Pantalla vacia y cursor arriba
L_5A9A:
	xor a			;5a9a
	ld (0c2f9h),a		;5a9b   ; 0xC2F9 paso de la entrega
	ld (0c30dh),a		;5a9e   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld (0c2f8h),a		;5aa1   ; 0xC2F8 postura del espia
	ld (0c302h),a		;5aa4   ; 0xC302 0xFF: trato hecho; 1: compra hecha
	ret			;5aa7
que_hay_encima:		; A = el sitio que queda encima del robot, o 0xFF
	ld a,(0c37ah)		;5aa8   ; 0xC37A X del robot en el mapa
	ld b,009h		;5aab   ; nueve columnas
	ld hl,05ae6h		;5aad
	call busca_atras		;5ab0   ; busca_atras: B = el lugar de A en la tabla, hacia atras
	ld a,b			;5ab3
	ret nz			;5ab4
	dec a			;5ab5
	ld e,a			;5ab6
	ld d,000h		;5ab7
	ld a,(0c37ch)		;5ab9   ; 0xC37C Y del robot en el mapa
	ld b,004h		;5abc   ; cuatro filas
	ld hl,05aeah		;5abe
	call busca_atras		;5ac1   ; busca_atras: B = el lugar de A en la tabla, hacia atras
	ld a,b			;5ac4
	ret nz			;5ac5
	dec a			;5ac6
	add a,a			;5ac7
	ld hl,05aebh		;5ac8   ; la tabla de la fila
	add a,l			;5acb   ; HL + A
	ld l,a			;5acc
	jr nc,L_5AD0		;5acd
	inc h			;5acf   ; con su acarreo
L_5AD0:
	ld a,(hl)			;5ad0   ; la direccion
	inc hl			;5ad1
	ld h,(hl)			;5ad2   ; de la tabla
	ld l,a			;5ad3
	add hl,de			;5ad4
	ld a,(hl)			;5ad5
	ret			;5ad6
busca_atras:		; B = el lugar de A en la tabla, hacia atras
	cp (hl)			;5ad7
	ret z			;5ad8
	dec hl			;5ad9
	djnz busca_atras		;5ada   ; busca_atras: B = el lugar de A en la tabla, hacia atras
	dec b			;5adc
	ret			;5add

; ----------------------------------------------------------------------
; DATOS t_sitios_x: X de los sitios
;   0x5ade..0x5ae7  (9 bytes)
DATA_t_sitios_x:
	defb 014h,024h,04ch,05ch,060h,084h,088h,094h,0a4h	; 5ade  .$L\`....

; ----------------------------------------------------------------------
; DATOS t_sitios_y: Y de los sitios
;   0x5ae7..0x5aeb  (4 bytes)
DATA_t_sitios_y:
	defb 0beh,0b6h,0aeh,0a6h	; 5ae7

; ----------------------------------------------------------------------
; DATOS t_sitios_fila: Las cuatro filas
;   0x5aeb..0x5af3  (8 bytes)
DATA_t_sitios_fila:
	defw 05af3h,05afch,05b05h,05b0eh	; 5aeb  -> DATA_t_sitios 0x5afc 0x5b05 0x5b0e

; ----------------------------------------------------------------------
; DATOS t_sitios: Que sitio hay en cada cruce
;   0x5af3..0x5b17  (36 bytes)
DATA_t_sitios:
	defb 0ffh,0ffh,0ffh,0ffh,008h,0ffh,0ffh,0ffh,0ffh	; 5af3  .........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,003h,007h	; 5afc  .........
	defb 005h,000h,001h,009h,0ffh,0ffh,00bh,00ah,0ffh	; 5b05  .........
	defb 0ffh,0ffh,0ffh,0ffh,002h,004h,0ffh,0ffh,0ffh	; 5b0e  .........

; ======================================================================
; CODIGO 0x5b17..0x5ba3  (140 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- Lo que se lleva encima ---
; ----------------------------------------------------------------------
cambia_objeto:		; F1: el siguiente
	ld a,(0c30dh)		;5b17   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	cp 001h		;5b1a
	ret nz			;5b1c
	xor a			;5b1d
	ld (0c30dh),a		;5b1e   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
otro_objeto:		; Da la vuelta a los 22
	ld a,(0c303h)		;5b21   ; 0xC303 objeto que se ofrece
	inc a			;5b24
	cp 016h		;5b25   ; 22: el ultimo es "eso es todo"
	jr c,L_5B2A		;5b27
	xor a			;5b29
L_5B2A:
	ld (0c303h),a		;5b2a   ; 0xC303 objeto que se ofrece
	or a			;5b2d   ; el 0 es el dinero
	jr nz,L_5B38		;5b2e
	ld a,(0c382h)		;5b30   ; el dinero, si queda
	or a			;5b33
	jr z,otro_objeto		;5b34   ; otro_objeto: Da la vuelta a los 22
	jr escribe_objeto		;5b36   ; escribe_objeto: Su nombre, en la misma linea
L_5B38:
	ld hl,0c382h		;5b38   ; 0xC382 lo que se lleva: [0] cientos de dolares, 0xFF en el robot, 0xFE dado
	add a,l			;5b3b   ; HL + A
	ld l,a			;5b3c
	jr nc,L_5B40		;5b3d
	inc h			;5b3f   ; con su acarreo
L_5B40:
	ld a,(hl)			;5b40
	inc a			;5b41   ; 0xFF: lo lleva
	jr nz,otro_objeto		;5b42   ; otro_objeto: Da la vuelta a los 22
escribe_objeto:		; Su nombre, en la misma linea
	ld a,002h		;5b44
	ld (0c313h),a		;5b46   ; 0xC313 columna del texto
	xor a			;5b49
	ld (0c305h),a		;5b4a   ; 0xC305 0x80: hay un objeto escrito
	ld a,(0c303h)		;5b4d   ; 0xC303 objeto que se ofrece
	add a,a			;5b50   ; x 2
	ld hl,05c71h		;5b51   ; t_objetos: Los nombres de los 22 objetos
	add a,l			;5b54   ; HL + A
	ld l,a			;5b55
	jr nc,L_5B59		;5b56
	inc h			;5b58   ; con su acarreo
L_5B59:
	ld e,(hl)			;5b59   ; DE = la palabra
	inc hl			;5b5a
	ld d,(hl)			;5b5b
	ld a,(0c303h)		;5b5c   ; 0xC303 objeto que se ofrece
	or a			;5b5f
	jr nz,L_5B73		;5b60
	ld a,(0c307h)		;5b62   ; 0xC307 texto o paso en curso
	cp 00ch		;5b65   ; solo en el terminal y la charla
	jr nc,L_5B73		;5b67
	ld a,(0c382h)		;5b69   ; 0xC382 lo que se lleva: [0] cientos de dolares, 0xFF en el robot, 0xFE dado
	cp 032h		;5b6c   ; con 5.000 o mas
	jr c,L_5B73		;5b6e
	ld de,05ba3h		;5b70   ; "hasta 5000 dolares, los pone"
L_5B73:
	xor a			;5b73
	ld c,a			;5b74
letra_objeto:		; 20 letras, con espacios detras
	ld (0c304h),a		;5b75   ; 0xC304 letra de la linea
	ld a,c			;5b78
	or a			;5b79
	jp m,L_5B83		;5b7a
	ld a,(de)			;5b7d
	inc de			;5b7e
	cp 029h		;5b7f   ; ')': fin
	jr nz,L_5B87		;5b81
L_5B83:
	ld c,080h		;5b83   ; se acabo el nombre
	ld a,020h		;5b85
L_5B87:
	ld (0c30fh),a		;5b87   ; 0xC30F letra que se pinta
	ld a,(de)			;5b8a
	ld (0c310h),a		;5b8b   ; 0xC310 la siguiente: por si es una marca sonora
	push bc			;5b8e
	push de			;5b8f
	call 0a59bh		;5b90   ; b01 escribe_letra: La letra de 0xC30F en el cursor
	pop de			;5b93
	pop bc			;5b94
	ld a,(0c304h)		;5b95   ; 0xC304 letra de la linea
	inc a			;5b98
	cp 014h		;5b99   ; veinte letras
	jr c,letra_objeto		;5b9b   ; letra_objeto: 20 letras, con espacios detras
	ld a,080h		;5b9d   ; ya hay un objeto escrito
	ld (0c305h),a		;5b9f   ; 0xC305 0x80: hay un objeto escrito
	ret			;5ba2

; ----------------------------------------------------------------------
; DATOS s_5000: El dinero, cuando hay 5.000 o mas: "hasta 5000 dolares, los
;   pone"
;   0x5ba3..0x5bb5  (18 bytes)
DATA_s_5000:
	defb 035h,030h,030h,030h,0c4h,0deh,0d9h,0cfh,0c3h,0deh,0c5h,0d7h,020h,0c0h,0deh,0bfh	; 5ba3  5000........ ...
	defb 0b3h,029h	; 5bb3

; ----------------------------------------------------------------------
; DATOS t_bit_rumbo: Bit de cada rumbo en el mapa de los tuneles
;   0x5bb5..0x5bb9  (4 bytes)
DATA_t_bit_rumbo:
	defb 001h,002h,004h,008h	; 5bb5

; ----------------------------------------------------------------------
; DATOS t_angulo: Angulo de cada rumbo
;   0x5bb9..0x5bbd  (4 bytes)
DATA_t_angulo:
	defb 000h,050h,028h,078h	; 5bb9

; ----------------------------------------------------------------------
; DATOS t_rumbo: De tecla a rumbo
;   0x5bbd..0x5bc2  (5 bytes)
DATA_t_rumbo:
	defb 000h,001h,003h,002h,002h	; 5bbd

; ----------------------------------------------------------------------
; DATOS t_contrario: De tecla a rumbo contrario
;   0x5bc2..0x5bc7  (5 bytes)
DATA_t_contrario:
	defb 001h,000h,002h,000h,003h	; 5bc2

; ----------------------------------------------------------------------
; DATOS s_no: "Iie", no
;   0x5bc7..0x5bcf  (8 bytes)
DATA_s_no:
	defb 00dh,00dh,020h,0b2h,0b2h,0b4h,020h,00dh	; 5bc7  .. ... .

; ----------------------------------------------------------------------
; DATOS s_si: "Hai", si
;   0x5bcf..0x5bd7  (8 bytes)
DATA_s_si:
	defb 00dh,00dh,020h,0cah,0b2h,020h,020h,00dh	; 5bcf  .. ..  .

; ----------------------------------------------------------------------
; DATOS t_frases: Las 77 frases de la charla
;   0x5bd7..0x5c71  (154 bytes)
DATA_t_frases:
	defw 05c9dh,05cc5h,05cech,05d37h	; 5bd7  -> DATA_frases 0x5cc5 0x5cec 0x5d37
	defw 05d81h,05db2h,05de7h,05de7h	; 5bdf
	defw 05e3fh,05e7ch,05ebdh,05eebh	; 5be7
	defw 05f2ch,05f3ch,05f4ah,05f6bh	; 5bef
	defw 05f89h,05fa8h,05fd1h,05fd1h	; 5bf7
	defw 05ff2h,06006h,06006h,0601fh	; 5bff
	defw 0603eh,06053h,0606bh,0608dh	; 5c07
	defw 060ach,060c2h,060e8h,060e8h	; 5c0f
	defw 06109h,0611dh,0611dh,06133h	; 5c17
	defw 0615bh,0615bh,0615bh,0615bh	; 5c1f
	defw 0615bh,0616bh,061bdh,06207h	; 5c27
	defw 06272h,06282h,06296h,062abh	; 5c2f
	defw 062cbh,062e7h,062e7h,062fch	; 5c37
	defw 06325h,06325h,0633eh,06357h	; 5c3f
	defw 06371h,06378h,06397h,063c0h	; 5c47
	defw 063efh,06419h,0645ah,06483h	; 5c4f
	defw 064a6h,064dah,0650eh,0653bh	; 5c57
	defw 06579h,065a1h,065d1h,065fbh	; 5c5f
	defw 0662ch,06660h,06697h,066c9h	; 5c67
	defw 066fch	; 5c6f

; ----------------------------------------------------------------------
; DATOS t_objetos: Los nombres de los 22 objetos
;   0x5c71..0x5c9d  (44 bytes)
DATA_t_objetos:
	defw 06371h,06390h,063b4h,063dch	; 5c71
	defw 0640eh,06447h,06477h,064a0h	; 5c79
	defw 064c7h,064fah,0652dh,06566h	; 5c81
	defw 06596h,065c2h,065efh,0661dh	; 5c89
	defw 0664ch,06682h,066b6h,066eah	; 5c91
	defw 0671ah,06726h	; 5c99

; ----------------------------------------------------------------------
; DATOS frases: Las frases, acabadas en 0xFF; los nombres, en ')'
;   0x5c9d..0x672f  (2706 bytes)
DATA_frases:
	defb 00dh,0a2h,0dch,0c0h,0bch,0c9h,020h,0d3h,0afh,0c3h,0b2h,0d9h,020h,0bch,0aeh,0d9h,0b2h,0c9h,00dh,020h,0b6h,0dch,0d8h,0c6h,020h,0c5h,0c6h,0a6h,020h,0b8h,0dah,0d9h	; 5c9d  ...... ..... ...... .... ... ...
	defb 0c9h,0b6h,020h,03fh,0a3h,00dh,00dh,0ffh,00dh,022h,057h,068h,061h,074h,027h,073h,020h,048h,061h,070h,070h,065h,06eh,069h,06eh,021h,00dh,020h,057h,068h,061h,074h	; 5cbd  .. ?....."What's Happenin!. What
	defb 020h,064h,06fh,020h,079h,061h,020h,067h,06fh,074h,03fh,022h,00dh,00dh,0ffh,00dh,022h,048h,065h,079h,020h,04dh,061h,063h,02eh,073h,06fh,020h,079h,061h,020h,077h	; 5cdd   do ya got?"...."Hey Mac.so ya w
	defb 061h,06eh,074h,00dh,020h,06dh,079h,020h,070h,069h,065h,063h,065h,020h,06fh,066h,020h,074h,068h,065h,00dh,020h,064h,06fh,063h,075h,06dh,065h,06eh,074h,02eh,020h	; 5cfd  ant. my piece of the. document.
	defb 057h,068h,061h,064h,064h,061h,079h,061h,00dh,020h,067h,06fh,06eh,06eh,061h,020h,067h,069h,06dh,06dh,065h,03fh,022h,00dh,00dh,0ffh,00dh,022h,04dh,061h,020h,068h	; 5d1d  Whaddaya. gonna gimme?"...."Ma h
	defb 06fh,06dh,061h,020h,061h,06ch,020h,061h,061h,072h,064h,00dh,020h,061h,06ch,061h,07ah,079h,020h,074h,06fh,072h,065h,065h,064h,020h,061h,06eh,00dh,020h,074h,06fh	; 5d3d  oma al aard. alazy toreed an. to
	defb 06bh,061h,064h,065h,06dh,075h,068h,075h,020h,061h,06ch,061h,00dh,020h,068h,061h,07ah,069h,068h,069h,020h,061h,06ch,020h,077h,061h,073h,073h,069h,06bh,061h,03fh	; 5d5d  kademuhu ala. hazihi al wassika?
	defb 022h,00dh,00dh,0ffh,00dh,022h,049h,020h,073h,061h,079h,020h,06fh,06ch,064h,020h,062h,06fh,079h,02ch,00dh,020h,077h,068h,061h,074h,020h,068h,061h,076h,065h,020h	; 5d7d  "...."I say old boy,. what have
	defb 079h,06fh,075h,020h,067h,06fh,074h,00dh,020h,074h,06fh,020h,073h,077h,061h,070h,03fh,022h,00dh,00dh,0ffh,00dh,022h,04eh,069h,020h,079h,06fh,020h,073h,068h,075h	; 5d9d  you got. to swap?"...."Ni yo shu
	defb 06eh,020h,06dh,075h,068h,020h,06bh,075h,068h,00dh,020h,079h,065h,065h,020h,06dh,061h,069h,020h,077h,075h,068h,020h,064h,075h,068h,00dh,020h,064h,06fh,06eh,067h	; 5dbd  n muh kuh. yee mai wuh duh. dong
	defb 020h,073h,068h,069h,068h,03fh,022h,00dh,00dh,0ffh,00dh,022h,04eh,061h,06dh,061h,073h,074h,065h,02eh,020h,04dh,065h,072h,061h,020h,068h,061h,074h,00dh,020h,06dh	; 5ddd   shih?"...."Namaste. Mera hat. m
	defb 065h,06eh,020h,062h,065h,072h,069h,020h,06bh,068h,061h,073h,00dh,020h,06bh,068h,061h,067h,068h,061h,07ah,020h,068h,061h,069h,02eh,00dh,020h,049h,073h,020h,06bh	; 5dfd  en beri khas. khaghaz hai.. Is k
	defb 061h,079h,06ch,069h,065h,020h,061h,070h,06bh,06fh,00dh,020h,06dh,075h,06ah,068h,065h,020h,06bh,079h,061h,020h,064h,065h,064h,075h,06eh,067h,065h,03fh,022h,00dh	; 5e1d  aylie apko. mujhe kya dedunge?".
	defb 00dh,0ffh,00dh,022h,051h,075h,065h,020h,06dh,065h,020h,070h,075h,064h,065h,020h,06fh,066h,072h,065h,063h,065h,072h,00dh,020h,075h,073h,074h,065h,064h,020h,070h	; 5e3d  ..."Que me pude ofrecer. usted p
	defb 06fh,072h,020h,06dh,069h,020h,070h,061h,072h,074h,065h,00dh,020h,064h,065h,06ch,020h,064h,06fh,063h,075h,06dh,065h,06eh,074h,06fh,03fh,022h,00dh,00dh,0ffh,00dh	; 5e5d  or mi parte. del documento?"....
	defb 022h,057h,065h,06ch,063h,06fh,06dh,065h,020h,074h,06fh,00dh,020h,057h,061h,073h,068h,069h,06eh,067h,074h,06fh,06eh,02eh,020h,049h,020h,061h,06dh,00dh,020h,073h	; 5e7d  "Welcome to. Washington. I am. s
	defb 070h,065h,063h,069h,061h,06ch,020h,061h,067h,065h,06eh,074h,020h,06ch,065h,076h,079h,00dh,020h,06fh,066h,020h,074h,068h,065h,020h,046h,042h,049h,02eh,022h,0ffh	; 5e9d  pecial agent levy. of the FBI.".
	defb 00dh,022h,054h,065h,020h,065h,068h,065h,073h,020h,06eh,061h,020h,06dh,06fh,075h,00dh,020h,070h,072h,06fh,073h,066h,065h,072h,065h,073h,020h,079h,061h,020h,074h	; 5ebd  ."Te ehes na mou. prosferes ya t
	defb 06fh,00dh,020h,06bh,06fh,06dh,061h,074h,065h,03fh,022h,00dh,00dh,0ffh,00dh,022h,051h,075h,065h,020h,070h,06fh,075h,076h,065h,07ah,02dh,076h,06fh,075h,073h,020h	; 5edd  o. komate?"...."Que pouvez-vous
	defb 06dh,027h,00dh,020h,06fh,066h,066h,072h,069h,072h,020h,070h,06fh,075h,072h,020h,06dh,06fh,06eh,020h,06dh,06fh,02dh,00dh,020h,072h,063h,065h,061h,075h,020h,064h	; 5efd  m'. offrir pour mon mo-. rceau d
	defb 075h,020h,064h,06fh,063h,075h,06dh,065h,06eh,074h,03fh,022h,00dh,00dh,0ffh,00dh,00dh,0a2h,0bfh,0dah,0cah,020h,0b2h,0d7h,0c5h,0b2h,0a1h,0a3h,00dh,00dh,0ffh,00dh	; 5f1d  u document?"......... ..........
	defb 00dh,022h,04eh,06fh,020h,077h,061h,079h,02eh,022h,00dh,00dh,0ffh,00dh,00dh,022h,043h,06dh,06fh,06eh,02eh,02eh,00dh,020h,059h,06fh,075h,020h,063h,061h,06eh,020h	; 5f3d  ."No way."....."Cmon... You can
	defb 064h,06fh,020h,062h,065h,074h,074h,065h,072h,02eh,022h,00dh,00dh,0ffh,00dh,00dh,022h,04ch,061h,02ch,00dh,061h,06eh,061h,020h,06ch,061h,020h,06fh,072h,066h,065h	; 5f5d  do better."....."La,.ana la orfe
	defb 064h,020h,07ah,061h,06ch,065h,06bh,02eh,022h,00dh,00dh,0ffh,00dh,00dh,022h,054h,068h,061h,074h,027h,073h,00dh,020h,06eh,06fh,020h,062h,06ch,069h,06eh,06bh,069h	; 5f7d  d zalek."....."That's. no blinki
	defb 06eh,020h,067h,06fh,06fh,064h,02eh,022h,00dh,00dh,0ffh,00dh,00dh,022h,042h,075h,020h,079h,061h,06fh,021h,020h,04eh,061h,020h,067h,069h,065h,06eh,00dh,020h,064h	; 5f9d  n good."....."Bu yao! Na gien. d
	defb 06fh,06eh,067h,020h,073h,068h,069h,068h,020h,062h,075h,020h,068h,061h,06fh,02eh,022h,00dh,00dh,0ffh,00dh,00dh,022h,04eh,061h,068h,069h,06eh,020h,079h,065h,020h	; 5fbd  ong shih bu hao."....."Nahin ye
	defb 063h,061h,066h,066h,065h,065h,00dh,020h,06eh,061h,068h,069h,06eh,020h,068h,061h,069h,022h,00dh,00dh,0ffh,00dh,00dh,022h,04eh,06fh,020h,071h,075h,069h,072h,065h	; 5fdd  caffee. nahin hai"....."No quire
	defb 020h,065h,073h,06fh,02eh,022h,00dh,00dh,0ffh,00dh,00dh,022h,04fh,068h,065h,02ch,074h,068h,065h,06eh,020h,074h,06fh,020h,074h,068h,065h,06ch,06fh,02eh,022h,00dh	; 5ffd   eso."....."Ohe,then to thelo.".
	defb 00dh,0ffh,00dh,00dh,022h,04eh,06fh,06eh,02ch,00dh,020h,06ah,065h,020h,06eh,065h,020h,06ch,065h,020h,076h,065h,06ch,078h,020h,070h,061h,073h,02eh,022h,00dh,00dh	; 601d  ...."Non,. je ne le velx pas."..
	defb 0ffh,00dh,00dh,0a2h,0c4h,0d8h,0cbh,0b7h,0beh,0b2h,0d8h,0c2h,0a1h,0bfh,0dah,0a6h,0b8h,0dah,0a1h,0a3h,00dh,0ffh,00dh,00dh,022h,053h,075h,072h,065h,02eh,02eh,054h	; 603d  ........................"Sure..T
	defb 068h,061h,074h,027h,073h,020h,063h,06fh,06fh,06ch,02eh,022h,00dh,0ffh,00dh,00dh,022h,059h,061h,02ch,020h,057h,068h,079h,020h,06eh,06fh,074h,02eh,02eh,02eh,00dh	; 605d  hat's cool."...."Ya, Why not....
	defb 020h,069h,06ch,06ch,020h,074h,061h,06bh,065h,020h,069h,074h,02eh,022h,00dh,0ffh,00dh,00dh,022h,04eh,061h,061h,06dh,02ch,00dh,061h,06eh,061h,020h,073h,061h,077h	; 607d   ill take it."...."Naam,.ana saw
	defb 066h,061h,020h,06fh,062h,061h,064h,065h,06ch,061h,06bh,02eh,022h,00dh,0ffh,00dh,00dh,022h,04ah,06fh,06ch,06ch,079h,020h,067h,06fh,06fh,064h,020h,073h,068h,06fh	; 609d  fa obadelak."...."Jolly good sho
	defb 077h,021h,022h,00dh,0ffh,00dh,00dh,022h,048h,061h,06fh,02ch,020h,077h,075h,068h,020h,079h,061h,06fh,020h,06eh,061h,00dh,020h,067h,069h,065h,06eh,020h,064h,06fh	; 60bd  w!"...."Hao, wuh yao na. gien do
	defb 06eh,067h,020h,073h,068h,069h,068h,02eh,022h,00dh,0ffh,00dh,00dh,022h,041h,063h,068h,063h,068h,061h,020h,079h,065h,020h,062h,069h,06ch,062h,075h,06ch,00dh,020h	; 60dd  ng shih."...."Achcha ye bilbul.
	defb 074h,065h,065h,06bh,020h,068h,061h,069h,021h,022h,00dh,0ffh,00dh,00dh,022h,053h,069h,02ch,020h,06dh,065h,020h,064h,061h,020h,065h,073h,06fh,02eh,022h,00dh,0ffh	; 60fd  teek hai!"...."Si, me da eso."..
	defb 00dh,00dh,022h,04eh,065h,02ch,020h,074h,068h,061h,020h,074h,06fh,020h,070h,061h,072h,06fh,02eh,022h,00dh,0ffh,00dh,00dh,022h,04fh,075h,069h,02ch,00dh,020h,06ah	; 611d  .."Ne, tha to paro."...."Oui,. j
	defb 065h,020h,06ch,027h,020h,065h,063h,068h,061h,06eh,067h,065h,072h,061h,069h,00dh,020h,061h,076h,065h,063h,020h,076h,06fh,075h,073h,02eh,022h,00dh,0ffh,00dh,0a2h	; 613d  e l' echangerai. avec vous."....
	defb 0bfh,0dah,0bch,0deh,0ach,020h,0c0h,0d8h,0c5h,0b2h,0c8h,0a3h,00dh,0ffh,00dh,00dh,080h,0a2h,0b7h,0d0h,0c9h,020h,0c4h,0deh,0d8h,0aeh,0b8h,0c6h,020h,0b6h,0ddh,0bch	; 615d  ..... ............... ...... ...
	defb 0ach,0bdh,0d9h,00dh,020h,0bch,0b6h,0bch,0c5h,0b6h,0deh,0d7h,020h,0dah,0b2h,0c9h,020h,0bch,0aeh,0d9h,0b2h,0cah,00dh,020h,0bah,0dah,0c3h,0deh,020h,0bfh,0dbh,0afh	; 617d  .... ....... ... ...... .... ...
	defb 0c0h,0dch,0b9h,0c3h,0deh,0cah,0c5h,0b2h,0a3h,00dh,00dh,0a2h,0b6h,0b2h,0bch,0adh,0b3h,0bbh,0b8h,0beh,0ddh,0a6h,020h,0bfh,0deh,0afh,0bah,0b3h,0beh,0d6h,0a3h,0ffh	; 619d  ...................... .........
	defb 00dh,00dh,0a2h,0beh,0b6h,0b2h,0bch,0deh,0adh,0b3h,0b6h,0deh,020h,0b1h,0c5h,0c0h,0c9h,020h,0b6h,0c2h,0d4h,0b8h,0c6h,00dh,020h,0b6h,0ddh,0bch,0ach,0bch,0c3h,0b2h	; 61bd  ............ .... ...... .......
	defb 0d9h,0a1h,020h,0b6h,0deh,0afh,0bch,0adh,0b3h,0bah,0b8h,0a6h,00dh,020h,0c0h,0deh,0b2h,0cbh,0aeh,0b3h,0bch,0c3h,020h,0b5h,0dah,0b2h,0a6h,020h,0b2h,0b3h,0a3h,00dh	; 61dd  .. .......... ........ .... ....
	defb 00dh,00dh,020h,028h,0d8h,0c0h,0b0h,0ddh,029h,0ffh,00dh,00dh,00dh,00dh,0b1h,0c5h,0c0h,0c9h,020h,0c0h,0ddh,0cfh,0c2h,0c3h,0deh,020h,0b1h,0bdh,0c9h,020h,0bch,0ddh	; 61fd  .. (....)......... ...... ... ..
	defb 0cch,0deh,0ddh,0c9h,00dh,0cfh,0b4h,0bdh,0deh,0d8h,0a6h,020h,0d0h,0d9h,0bah,0c4h,0b6h,0deh,020h,0c3h,0deh,0b7h,0cfh,0bdh,00dh,00dh,0bbh,0d7h,0c6h,020h,0bfh,0c9h	; 621d  ........... ...... .......... ..
	defb 020h,0cah,0b0h,0c4h,0deh,0bah,0cbh,0dfh,0b0h,0a6h,00dh,0c4h,0d9h,0bah,0c4h,0b6h,0deh,020h,0c3h,0deh,0b7h,0cfh,0bdh,00dh,00dh,0cch,0dfh,0d8h,0ddh,0c0h,0b0h,0b6h	; 623d   ................ ..............
	defb 0deh,020h,0c2h,0c5h,0b6h,0deh,0afh,0c3h,0b2h,0cfh,0bdh,0b6h,020h,03fh,00dh,028h,059h,02fh,04eh,029h,0ffh,00dh,0a2h,0b1h,0c5h,0c0h,0b6h,0deh,020h,0b6h,0b2h,0c0h	; 625d  . .......... ?.(Y/N)........ ...
	defb 0b2h,0c9h,0cah,00dh,0ffh,00dh,022h,053h,061h,079h,02ch,020h,063h,061h,072h,065h,020h,074h,06fh,020h,062h,075h,079h,00dh,0ffh,00dh,022h,059h,06fh,02ch,020h,06dh	; 627d  ......"Say, care to buy..."Yo, m
	defb 061h,06eh,02eh,02eh,02eh,079h,061h,020h,077h,061h,06eh,074h,00dh,0ffh,00dh,022h,048h,061h,06ch,020h,061h,06eh,074h,061h,020h,074h,06fh,072h,065h,065h,064h,020h	; 629d  an...ya want..."Hal anta toreed
	defb 061h,06eh,00dh,020h,074h,061h,073h,068h,074h,065h,072h,079h,00dh,0ffh,00dh,022h,044h,06fh,020h,079h,06fh,075h,020h,077h,069h,073h,068h,020h,074h,06fh,00dh,020h	; 62bd  an. tashtery..."Do you wish to.
	defb 070h,075h,072h,063h,068h,061h,073h,065h,00dh,0ffh,00dh,022h,04eh,069h,020h,079h,061h,06fh,020h,062h,075h,020h,079h,061h,06fh,020h,06dh,061h,069h,00dh,0ffh,00dh	; 62dd  purchase..."Ni yao bu yao mai...
	defb 022h,053h,068h,061h,020h,069h,064h,020h,061h,070h,06bh,06fh,020h,06bh,061h,072h,069h,064h,06eh,061h,00dh,020h,063h,068h,061h,069h,079h,065h,020h,06bh,068h,075h	; 62fd  "Sha id apko karidna. chaiye khu
	defb 062h,073h,075h,072h,061h,074h,00dh,0ffh,00dh,022h,055h,073h,074h,065h,064h,020h,071h,075h,069h,065h,072h,065h,00dh,020h,063h,06fh,06dh,070h,072h,061h,072h,00dh	; 631d  bsurat..."Usted quiere. comprar.
	defb 0ffh,00dh,022h,054h,068h,065h,06ch,065h,074h,065h,020h,06eh,061h,00dh,020h,061h,067h,06fh,072h,061h,07ah,065h,074h,065h,00dh,0ffh,00dh,022h,056h,06fh,075h,064h	; 633d  .."Thelete na. agorazete..."Voud
	defb 072h,069h,065h,07ah,02dh,076h,06fh,075h,073h,00dh,020h,061h,063h,068h,065h,074h,065h,072h,00dh,0ffh,0c4h,0deh,0d9h,0bch,0cdh,0b2h,029h,020h,0bch,0ddh,0bch,0deh	; 635d  riez-vous. acheter........) ....
	defb 0adh,020h,0c3h,0deh,0bdh,0b6h,020h,03fh,0a3h,00dh,020h,020h,028h,024h,033h,030h,030h,029h,0ffh,0bch,0ddh,0bch,0deh,0adh,029h,0ffh,020h,0b2h,0c1h,0b6h,0deh,0ddh	; 637d  . .... ?..  ($300)......). .....
	defb 0dah,0cch,0b6h,0d2h,0d7h,020h,0c3h,0deh,0bdh,0b6h,020h,03fh,0a3h,00dh,020h,020h,028h,024h,033h,030h,030h,029h,0ffh,0b2h,0c1h,0b6h,0deh,0ddh,0dah,0cch,0b6h,0d2h	; 639d  ..... .... ?..  ($300)..........
	defb 0d7h,029h,0ffh,020h,061h,020h,04dh,069h,06eh,067h,020h,076h,061h,073h,065h,03fh,022h,00dh,020h,020h,028h,024h,032h,030h,030h,030h,029h,00dh,00dh,020h,028h,0c1h	; 63bd  .). a Ming vase?".  ($2000).. (.
	defb 0adh,0b3h,0bah,0deh,0b8h,0d0h,0ddh,0c0h,0deh,0b2h,0c9h,020h,0b6h,0cbh,0deh,0ddh,029h,0ffh,020h,061h,020h,06ah,061h,064h,065h,020h,063h,061h,072h,076h,069h,06eh	; 63dd  ........... ....). a jade carvin
	defb 067h,03fh,022h,00dh,020h,020h,028h,024h,032h,030h,030h,030h,029h,00dh,00dh,020h,028h,0cbh,0bdh,0b2h,0c9h,020h,0ceh,0d8h,0d3h,0c9h,029h,0ffh,020h,061h,06eh,020h	; 63fd  g?".  ($2000).. (.... ....). an
	defb 061h,075h,074h,06fh,067h,072h,061h,070h,068h,065h,064h,00dh,020h,020h,062h,065h,061h,074h,06ch,065h,073h,020h,061h,06ch,062h,075h,06dh,03fh,022h,00dh,020h,020h	; 641d  autographed.  beatles album?".
	defb 028h,024h,039h,030h,030h,029h,00dh,00dh,020h,028h,0cbh,0deh,0b0h,0c4h,0d9h,0bdh,0deh,0c9h,020h,0bbh,0b2h,0ddh,0b2h,0d8h,020h,04ch,050h,029h,0ffh,020h,063h,072h	; 643d  ($900).. (........ ..... LP). cr
	defb 06fh,077h,06eh,020h,06ah,065h,077h,06ch,065h,073h,03fh,022h,00dh,020h,020h,028h,024h,039h,035h,030h,030h,029h,00dh,00dh,020h,028h,0b5h,0b3h,0b6h,0ddh,0c9h,020h	; 645d  own jewles?".  ($9500).. (.....
	defb 0ceh,0b3h,0beh,0b7h,029h,0ffh,020h,067h,06fh,06ch,064h,020h,06eh,075h,067h,067h,065h,074h,073h,03fh,022h,00dh,020h,020h,028h,024h,031h,035h,030h,030h,029h,00dh	; 647d  ....). gold nuggets?".  ($1500).
	defb 00dh,020h,028h,0b7h,0ddh,0b6h,0b2h,029h,0ffh,034h,039h,065h,072h,020h,073h,065h,061h,073h,06fh,06eh,020h,074h,069h,063h,06bh,065h,074h,03fh,022h,00dh,020h,020h	; 649d  . (....).49er season ticket?".
	defb 028h,024h,032h,030h,030h,029h,00dh,00dh,020h,028h,0cch,0afh,0c4h,0ceh,0deh,0b0h,0d9h,0c9h,020h,0c8h,0ddh,0b6h,0ddh,0c1h,0b9h,0afh,0c4h,029h,0ffh,020h,061h,020h	; 64bd  ($200).. (........ ........). a
	defb 033h,020h,04bh,054h,02eh,020h,064h,069h,061h,06dh,06fh,06eh,064h,03fh,022h,00dh,020h,020h,028h,024h,032h,030h,030h,030h,029h,00dh,00dh,020h,028h,033h,0b6h,0d7h	; 64dd  3 KT. diamond?".  ($2000).. (3..
	defb 0afh,0c4h,0c9h,020h,0c0h,0deh,0b2h,0d4h,0c9h,020h,0b9h,0deh,0ddh,0beh,0b7h,029h,0ffh,020h,073h,074h,06fh,063h,06bh,073h,020h,026h,020h,062h,06fh,06eh,064h,073h	; 64fd  ... ..... .....). stocks & bonds
	defb 03fh,022h,00dh,020h,020h,028h,024h,032h,030h,030h,030h,029h,00dh,00dh,020h,028h,0b6h,0cch,0deh,0b9h,0ddh,020h,0c4h,020h,0bah,0b3h,0bbh,0b2h,029h,0ffh,020h,074h	; 651d  ?".  ($2000).. (..... . ....). t
	defb 068h,065h,020h,064h,065h,065h,064h,020h,074h,06fh,020h,061h,020h,073h,077h,069h,073h,073h,00dh,020h,063h,068h,061h,06ch,065h,074h,03fh,022h,020h,020h,028h,024h	; 653d  he deed to a swiss. chalet?"  ($
	defb 039h,035h,030h,030h,029h,00dh,00dh,020h,028h,0bdh,0b2h,0bdh,0c9h,020h,0d4h,0cfh,0bah,0deh,0d4h,0c9h,020h,0b9h,0ddh,0d8h,0bch,0aeh,029h,0ffh,020h,061h,020h,063h	; 655d  9500).. (.... ...... .....). a c
	defb 068h,072h,06fh,06eh,06fh,067h,072h,061h,070h,068h,03fh,022h,00dh,020h,020h,028h,024h,032h,030h,030h,029h,00dh,00dh,020h,028h,0beh,0b2h,0d0h,0c2h,0c5h,020h,0c4h	; 657d  hronograph?".  ($200).. (..... .
	defb 0b9h,0b2h,029h,0ffh,020h,061h,06eh,063h,069h,065h,06eh,074h,020h,061h,072h,074h,069h,066h,061h,063h,074h,03fh,022h,00dh,020h,020h,028h,024h,031h,030h,030h,030h	; 659d  ..). ancient artifact?".  ($1000
	defb 029h,00dh,00dh,020h,028h,0bah,0c0h,0deh,0b2h,0c9h,020h,0bah,0b3h,0b9h,0deh,0b2h,0cbh,0ddh,029h,0ffh,020h,061h,020h,067h,072h,065h,063h,069h,061h,06eh,020h,075h	; 65bd  ).. (..... .......). a grecian u
	defb 072h,06eh,03fh,022h,00dh,020h,020h,028h,024h,031h,030h,030h,030h,029h,00dh,00dh,020h,028h,0b7h,0deh,0d8h,0bch,0b1h,0c9h,020h,0c2h,0ceh,0deh,029h,0ffh,020h,061h	; 65dd  rn?".  ($1000).. (...... ...). a
	defb 06eh,020h,065h,06dh,065h,072h,061h,06ch,064h,020h,073h,063h,061h,072h,061h,062h,03fh,022h,00dh,020h,020h,028h,024h,031h,035h,030h,030h,029h,00dh,00dh,020h,028h	; 65fd  n emerald scarab?".  ($1500).. (
	defb 0b4h,0d2h,0d7h,0d9h,0c4h,0deh,0c9h,020h,0bdh,0b6h,0d7h,0cdh,0deh,029h,0ffh,020h,053h,074h,061h,074h,075h,065h,074h,074h,065h,020h,06fh,066h,020h,074h,075h,074h	; 661d  ....... .....). Statuette of tut
	defb 03fh,022h,00dh,020h,028h,024h,031h,030h,030h,030h,029h,00dh,00dh,020h,028h,0c2h,0c0h,0ddh,0b6h,0b0h,0d2h,0ddh,0c9h,020h,0b7h,0ddh,0c9h,0bch,0aeh,0b3h,0bfh,0deh	; 663d  ?". ($1000).. (........ ........
	defb 0b3h,029h,0ffh,020h,074h,068h,065h,020h,073h,074h,061h,072h,020h,06fh,066h,020h,069h,06eh,064h,069h,061h,03fh,022h,00dh,020h,020h,028h,024h,035h,030h,030h,030h	; 665d  .). the star of india?".  ($5000
	defb 029h,00dh,00dh,020h,028h,0b2h,0ddh,0c4h,0deh,0c9h,0ceh,0bch,0c4h,020h,0d6h,0cah,0deh,0dah,0d9h,020h,0ceh,0b3h,0beh,0b7h,029h,0ffh,020h,061h,020h,06ah,065h,077h	; 667d  ).. (........ ..... ....). a jew
	defb 065h,06ch,065h,064h,020h,06ch,061h,06dh,070h,03fh,022h,00dh,020h,020h,028h,024h,031h,030h,030h,030h,029h,00dh,00dh,020h,028h,0ceh,0b3h,0beh,0b7h,0a6h,020h,0c1h	; 669d  eled lamp?".  ($1000).. (..... .
	defb 0d8h,0cah,0deh,0d2h,0c0h,020h,0d7h,0ddh,0cch,0dfh,029h,0ffh,020h,073h,070h,061h,06eh,069h,073h,068h,020h,064h,06fh,075h,062h,06ch,06fh,06fh,06eh,073h,03fh,022h	; 66bd  ..... ....). spanish doubloons?"
	defb 00dh,020h,020h,028h,024h,035h,030h,030h,029h,00dh,00dh,020h,028h,0c1h,0adh,0b3h,0beh,0b2h,0c9h,020h,0bdh,0cdh,0dfh,0b2h,0ddh,020h,0b7h,0ddh,0b6h,029h,0ffh,020h	; 66dd  .  ($500).. (...... ..... ...).
	defb 061h,020h,074h,072h,065h,061h,073h,075h,072h,065h,020h,06dh,061h,070h,03fh,022h,00dh,020h,020h,028h,024h,037h,030h,030h,029h,00dh,00dh,020h,028h,0bbh,0deh,0b2h	; 66fd  a treasure map?".  ($700).. (...
	defb 0ceh,0b3h,0c9h,020h,0c1h,0bdh,0deh,029h,0ffh,0b2h,0bch,0deh,0aeh,0b3h,0c3h,0deh,0bdh,029h	; 671d  ... ...).........)

; ======================================================================
; CODIGO 0x672f..0x67e7  (184 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- El mapa del mundo ---
; ----------------------------------------------------------------------
pinta_mapa:		; Relojes y 9 x 40 casillas, claras u oscuras
	ld a,(0c2dbh)		;672f   ; 0xC2DB hay que rehacer el mapa
	or a			;6732
	ret z			;6733   ; no hace falta
	call 082d1h		;6734   ; b01 espera_cuadro: Espera a que suba el reloj
	xor a			;6737
	ld (0c319h),a		;6738   ; 0xC319 se borra y no se lee
	ld (0c31ch),a		;673b   ; 0xC31C casillas deshechas (no se usa)
	ld hl,(0c378h)		;673e   ; 0xC378 casilla del robot
	ld (0c376h),hl		;6741   ; 0xC376 casilla marcada en el mapa
	ld (0c2dch),hl		;6744   ; 0xC2DC lo ultimo que se pinto: si es el documento, no se repite
	ld a,(0c2f2h)		;6747   ; la hora
	ld (0c006h),a		;674a   ; 0xC006 hora con la que esta pintado el mapa
	ld de,0c00bh		;674d   ; 0xC00B mapa de dia y noche, 9 x 40
	ld b,009h		;6750   ; 9 filas
L_6752:
	ld c,000h		;6752   ; la columna
L_6754:
	ld a,(0c2f2h)		;6754   ; 0xC2F2 hora (0 a 47, de media en media)
	add a,c			;6757
	cp 030h		;6758   ; 48 medias horas
	jr c,L_675E		;675a
	sub 030h		;675c   ; vuelve a empezar
L_675E:
	sub 00dh		;675e   ; a partir de la 13
	cp 019h		;6760   ; 25 de luz
	ld a,009h		;6762   ; 9: claro
	jr c,L_6768		;6764
	ld a,001h		;6766   ; 1: oscuro
L_6768:
	ld (de),a			;6768
	inc de			;6769
	inc c			;676a
	ld a,c			;676b
	cp 028h		;676c   ; 40 columnas
	jr nz,L_6754		;676e
	djnz L_6752		;6770
	ld hl,04019h		;6772   ; donde empieza
	ld (0c008h),hl		;6775   ; 0xC008 donde pintar la casilla (VRAM)
	call 099abh		;6778   ; b01 pinta_satelites: Los dos satelites, dos sprites cada uno
	call 0a973h		;677b   ; b01 limpia_texto: Borra la parte del texto y pone el cursor en su fila
	ld a,(0c370h)		;677e   ; 0xC370 0xFF: el mapa ya no se ve
	or a			;6781
	ret m			;6782   ; el mapa ya no se ve
	call pinta_relojes		;6783   ; pinta_relojes: La hora de cada columna y sus rayas
	xor a			;6786
	ld (0c2dbh),a		;6787   ; 0xC2DB hay que rehacer el mapa
	ld hl,0c00bh		;678a   ; 0xC00B mapa de dia y noche, 9 x 40
	ld de,00000h		;678d
	ld a,009h		;6790   ; 9 filas
L_6792:
	ld (0c00ah),a		;6792   ; 0xC00A filas que faltan
	ld b,028h		;6795   ; 40 casillas
L_6797:
	push bc			;6797
	push de			;6798
	push hl			;6799
	ex de,hl			;679a
	call 0bfa9h		;679b   ; la saca del banco 6
	pop hl			;679e
	push hl			;679f
	ld c,(hl)			;67a0
	ld hl,(0c008h)		;67a1   ; 0xC008 donde pintar la casilla (VRAM)
	call pinta_casilla		;67a4   ; y la pinta
	ld (0c008h),hl		;67a7   ; 0xC008 donde pintar la casilla (VRAM)
	pop hl			;67aa
	pop de			;67ab
	pop bc			;67ac
	inc hl			;67ad
	inc de			;67ae
	djnz L_6797		;67af
	push hl			;67b1
	ld hl,(0c008h)		;67b2   ; 0xC008 donde pintar la casilla (VRAM)
	ld bc,003b0h		;67b5   ; a la fila siguiente
	add hl,bc			;67b8
	ld (0c008h),hl		;67b9   ; 0xC008 donde pintar la casilla (VRAM)
	pop hl			;67bc
	ld a,(0c00ah)		;67bd   ; 0xC00A filas que faltan
	dec a			;67c0
	jr nz,L_6792		;67c1
	ret			;67c3
pinta_relojes:		; La hora de cada columna y sus rayas
	ld hl,03819h		;67c4
	ld de,067e7h		;67c7   ; s_horas: Las horas, dos vueltas
	call fila_relojes		;67ca   ; fila_relojes: 40 letras de 4 x 8 desde la hora
	ld hl,03c19h		;67cd
	ld de,06847h		;67d0   ; s_rayas: Las rayas
fila_relojes:		; 40 letras de 4 x 8 desde la hora
	ld a,(0c2f2h)		;67d3   ; 0xC2F2 hora (0 a 47, de media en media)
	add a,e			;67d6   ; DE + A
	ld e,a			;67d7
	jr nc,L_67DB		;67d8
	inc d			;67da   ; con su acarreo
L_67DB:
	ld b,028h		;67db
L_67DD:
	push bc			;67dd
	ld a,(de)			;67de
	inc de			;67df
	call letra_chica		;67e0   ; letra_chica: Una cifra de 4 x 8
	pop bc			;67e3
	djnz L_67DD		;67e4
	ret			;67e6

; ----------------------------------------------------------------------
; DATOS s_horas: Las horas, dos vueltas
;   0x67e7..0x6847  (96 bytes)
DATA_s_horas:
	defb 030h,030h,030h,030h,020h,020h,030h,033h,030h,030h,020h,020h,030h,036h,030h,030h	; 67e7  0000  0300  0600
	defb 020h,020h,030h,039h,030h,030h,020h,020h,031h,032h,030h,030h,020h,020h,031h,035h	; 67f7    0900  1200  15
	defb 030h,030h,020h,020h,031h,038h,030h,030h,020h,020h,032h,031h,030h,030h,020h,020h	; 6807  00  1800  2100
	defb 030h,030h,030h,030h,020h,020h,030h,033h,030h,030h,020h,020h,030h,036h,030h,030h	; 6817  0000  0300  0600
	defb 020h,020h,030h,039h,030h,030h,020h,020h,031h,032h,030h,030h,020h,020h,031h,035h	; 6827    0900  1200  15
	defb 030h,030h,020h,020h,031h,038h,030h,030h,020h,020h,032h,031h,030h,030h,020h,020h	; 6837  00  1800  2100

; ----------------------------------------------------------------------
; DATOS s_rayas: Las rayas
;   0x6847..0x68ab  (100 bytes)
DATA_s_rayas:
	defb 020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh	; 6847   . . . . . . . .
	defb 020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh	; 6857   . . . . . . . .
	defb 020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh	; 6867   . . . . . . . .
	defb 020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh	; 6877   . . . . . . . .
	defb 020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh	; 6887   . . . . . . . .
	defb 020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh,020h,02eh	; 6897   . . . . . . . .
	defb 020h,02eh,020h,02eh	; 68a7

; ======================================================================
; CODIGO 0x68ab..0x6909  (94 bytes)
; ======================================================================


letra_chica:		; Una cifra de 4 x 8
	push de			;68ab
	ld de,06909h		;68ac   ; t_cifras_chicas: Espacio, raya y 0 a 9
	cp 020h		;68af   ; el espacio
	jr z,L_68C6		;68b1
	ld de,0690dh		;68b3
	cp 02eh		;68b6   ; la raya
	jr z,L_68C6		;68b8
	sub 030h		;68ba
	add a,a			;68bc   ; x 4
	add a,a			;68bd
	ld de,06911h		;68be
	add a,e			;68c1   ; DE + A
	ld e,a			;68c2
	jr nc,L_68C6		;68c3
	inc d			;68c5   ; con su acarreo
L_68C6:
	ld b,004h		;68c6   ; cuatro bytes, dos lineas cada uno
L_68C8:
	ld a,(de)			;68c8
	inc de			;68c9
	ld c,a			;68ca
	call linea_chica		;68cb   ; linea_chica: Cuatro puntos
	call linea_chica		;68ce   ; linea_chica: Cuatro puntos
	djnz L_68C8		;68d1
	ld bc,0fc02h		;68d3   ; 0x400 lineas atras y 2 bytes a la derecha: la letra siguiente
	add hl,bc			;68d6
	pop de			;68d7
	ret			;68d8
linea_chica:		; Cuatro puntos
	di			;68d9
	call 083ddh		;68da   ; b01 vram_escribe: Prepara la VRAM para escribir en HL
	call dos_puntos_chicos		;68dd   ; dos_puntos_chicos: Dos bits a dos puntos de color 1
	call 0f300h		;68e0   ; OUT (datos del VDP), A
	call dos_puntos_chicos		;68e3   ; dos_puntos_chicos: Dos bits a dos puntos de color 1
	call 0f300h		;68e6   ; OUT (datos del VDP), A
	ei			;68e9
	ld a,080h		;68ea   ; 128 bytes: la linea de abajo
	add a,l			;68ec
	ld l,a			;68ed
	jr nc,L_68F1		;68ee
	inc h			;68f0   ; con su acarreo
L_68F1:
	ret			;68f1
dos_puntos_chicos:		; Dos bits a dos puntos de color 1
	rlc c		;68f2
	rlc c		;68f4
	ld a,c			;68f6
	and 003h		;68f7
	ret z			;68f9
	dec a			;68fa
	jr z,L_6906		;68fb
	dec a			;68fd
	jr z,L_6903		;68fe
	ld a,011h		;6900   ; los dos puntos encendidos
	ret			;6902
L_6903:
	ld a,010h		;6903   ; solo el de la izquierda
	ret			;6905
L_6906:
	ld a,001h		;6906   ; solo el de la derecha
	ret			;6908

; ----------------------------------------------------------------------
; DATOS t_cifras_chicas: Espacio, raya y 0 a 9
;   0x6909..0x6939  (48 bytes)
DATA_t_cifras_chicas:
	defb 000h,000h,000h,000h	; 6909
	defb 000h,004h,000h,000h	; 690d
	defb 035h,055h,055h,060h	; 6911
	defb 026h,022h,022h,070h	; 6915
	defb 061h,012h,044h,070h	; 6919
	defb 061h,016h,011h,060h	; 691d
	defb 055h,055h,071h,010h	; 6921
	defb 074h,046h,011h,060h	; 6925
	defb 034h,046h,055h,060h	; 6929
	defb 071h,012h,022h,020h	; 692d
	defb 035h,052h,055h,060h	; 6931
	defb 035h,053h,012h,040h	; 6935

; ======================================================================
; CODIGO 0x6939..0x6a89  (336 bytes)
; ======================================================================


cambia_hora:		; Solo las columnas que pasan de luz a sombra
	ld a,(0c2f2h)		;6939   ; 0xC2F2 hora (0 a 47, de media en media)
	ld hl,0c006h		;693c   ; 0xC006 hora con la que esta pintado el mapa
	cp (hl)			;693f   ; 0xC006 hora con la que esta pintado el mapa
	ret z			;6940   ; es la misma
	ld (hl),a			;6941   ; 0xC006 hora con la que esta pintado el mapa
	push af			;6942
	call pinta_relojes		;6943   ; pinta_relojes: La hora de cada columna y sus rayas
	pop af			;6946
	ld hl,0c00bh		;6947   ; 0xC00B mapa de dia y noche, 9 x 40
	ld c,000h		;694a
L_694C:
	ld a,(0c2f2h)		;694c   ; 0xC2F2 hora (0 a 47, de media en media)
	add a,c			;694f
	cp 030h		;6950   ; 48 medias horas
	jr c,L_6956		;6952
	sub 030h		;6954   ; vuelve a empezar
L_6956:
	sub 00dh		;6956   ; a partir de la 13
	cp 019h		;6958   ; 25 de luz
	ld a,009h		;695a   ; claro
	jr c,L_6960		;695c
	ld a,001h		;695e   ; oscuro
L_6960:
	cp (hl)			;6960
	call nz,repinta_columna		;6961   ; ha cambiado
	inc hl			;6964
	inc c			;6965
	ld a,c			;6966
	cp 028h		;6967   ; 40 columnas
	jr nz,L_694C		;6969
	ld a,(0c2f2h)		;696b   ; 0xC2F2 hora (0 a 47, de media en media)
	ld (0c006h),a		;696e   ; 0xC006 hora con la que esta pintado el mapa
	ret			;6971
repinta_columna:		; Las nueve casillas de una columna
	push bc			;6972
	push hl			;6973
	ld (0c007h),a		;6974   ; 0xC007 claro u oscuro de la columna
	ld de,00028h		;6977   ; una fila mas abajo
	ld b,009h		;697a   ; nueve filas
L_697C:
	ld (hl),a			;697c
	add hl,de			;697d
	djnz L_697C		;697e
	ld e,c			;6980
	ld d,000h		;6981
	ld a,c			;6983
	ld hl,04019h		;6984
	add a,a			;6987   ; 2 bytes por casilla
	add a,l			;6988   ; HL + A
	ld l,a			;6989
	jr nc,L_698D		;698a
	inc h			;698c   ; con su acarreo
L_698D:
	ld (0c008h),hl		;698d   ; 0xC008 donde pintar la casilla (VRAM)
	ld a,009h		;6990
L_6992:
	push af			;6992
	push de			;6993
	ex de,hl			;6994
	call 0bfa9h		;6995   ; b01 lee_casilla: Copia a 0xC7D1 la casilla HL del mapa del mundo
	ld a,(0c007h)		;6998   ; 0xC007 claro u oscuro de la columna
	ld c,a			;699b
	ld hl,(0c008h)		;699c   ; 0xC008 donde pintar la casilla (VRAM)
	call pinta_casilla		;699f   ; pinta_casilla: La de 0xC7D1, clara u oscura
	ld bc,003feh		;69a2   ; ocho lineas mas abajo
	add hl,bc			;69a5
	ld (0c008h),hl		;69a6   ; 0xC008 donde pintar la casilla (VRAM)
	pop de			;69a9
	ld a,028h		;69aa
	add a,e			;69ac   ; DE + A
	ld e,a			;69ad
	jr nc,L_69B1		;69ae
	inc d			;69b0   ; con su acarreo
L_69B1:
	pop af			;69b1
	dec a			;69b2
	jr nz,L_6992		;69b3
	pop hl			;69b5
	pop bc			;69b6
	ret			;69b7
cuenta_casilla:		; Una casilla andada: el rastro y los avisos que tocan
	ld hl,06b7bh		;69b8   ; t_salto_casilla: Lo que se mueve en la tabla
	ld a,(0c31ah)		;69bb   ; 0xC31A rumbo al que mira el robot
	add a,l			;69be   ; cuanto se mueve en la tabla
	ld l,a			;69bf
	jr nc,L_69C3		;69c0
	inc h			;69c2   ; con su acarreo
L_69C3:
	ld b,(hl)			;69c3
	ld hl,(0c378h)		;69c4   ; 0xC378 casilla del robot
	ld a,(0c31ah)		;69c7   ; 0xC31A rumbo al que mira el robot
	or a			;69ca
	jr z,L_69D9		;69cb   ; el norte resta
	cp 003h		;69cd   ; el oeste
	jr z,L_69D9		;69cf   ; y el oeste
	ld a,b			;69d1
	add a,l			;69d2   ; HL + A
	ld l,a			;69d3
	jr nc,L_69D7		;69d4
	inc h			;69d6   ; con su acarreo
L_69D7:
	jr L_69E1		;69d7
L_69D9:
	ld a,b			;69d9   ; resta
	neg		;69da
	add a,l			;69dc
	ld l,a			;69dd
	jr c,L_69E1		;69de
	dec h			;69e0
L_69E1:
	ld (0c378h),hl		;69e1   ; 0xC378 casilla del robot
	ld de,0c173h		;69e4   ; su sitio en el mapa
	or a			;69e7   ; sin acarreo
	sbc hl,de		;69e8
	push hl			;69ea
	ld de,00258h		;69eb   ; el mapa empieza 15 filas mas abajo
	add hl,de			;69ee
	call sitio_casilla		;69ef   ; sitio_casilla: De fila y columna a la VRAM
	ld (0c008h),hl		;69f2   ; 0xC008 donde pintar la casilla (VRAM)
	pop de			;69f5
	ld a,(0c370h)		;69f6   ; 0xC370 0xFF: el mapa ya no se ve
	or a			;69f9   ; ya no se ve
	jp m,avisos_por_casillas		;69fa   ; avisos_por_casillas: A las 10, a las 28 y a las 55
	ld hl,0c00bh		;69fd   ; 0xC00B mapa de dia y noche, 9 x 40
	add hl,de			;6a00
	ld c,(hl)			;6a01
	push bc			;6a02
	ex de,hl			;6a03
	call 0bfa9h		;6a04   ; b01 lee_casilla: Copia a 0xC7D1 la casilla HL del mapa del mundo
	pop bc			;6a07
	ld hl,(0c008h)		;6a08   ; borra la raya de la casilla
	call pinta_casilla		;6a0b   ; pinta_casilla: La de 0xC7D1, clara u oscura
avisos_por_casillas:		; A las 10, a las 28 y a las 55
	ld hl,0c31eh		;6a0e   ; 0xC31E casillas andadas: a las 174 se acaba
	inc (hl)			;6a11   ; 0xC31E casillas andadas: a las 174 se acaba
	ld a,(hl)			;6a12   ; 0xC31E casillas andadas: a las 174 se acaba
	ld b,003h		;6a13   ; tres avisos
	ld hl,06a93h		;6a15
L_6A18:
	cp (hl)			;6a18
	jr z,aviso_n		;6a19   ; aviso_n: El aviso de ese paso
	dec hl			;6a1b
	djnz L_6A18		;6a1c
	ld a,(0c321h)		;6a1e   ; 0xC321 0xFF: hay un aviso y el robot no anda
	or a			;6a21   ; ya hay un aviso
	jp m,L_6A48		;6a22
	ld de,(0c378h)		;6a25   ; 0xC378 casilla del robot
	ld hl,06a89h		;6a29   ; t_prohibidas: Las cuatro casillas prohibidas
	ld a,004h		;6a2c   ; cuatro casillas prohibidas
L_6A2E:
	ex af,af'			;6a2e
	ld c,(hl)			;6a2f
	inc hl			;6a30
	ld b,(hl)			;6a31
	inc hl			;6a32
	ld a,c			;6a33
	sub e			;6a34   ; el robot esta en ella?
	jr nz,L_6A3B		;6a35
	ld a,b			;6a37
	sbc a,d			;6a38
	jr z,L_6A41		;6a39
L_6A3B:
	ex af,af'			;6a3b   ; la cuenta de lineas
	dec a			;6a3c
	jr nz,L_6A2E		;6a3d   ; otra
	jr L_6A48		;6a3f
L_6A41:
	ld a,01eh		;6a41   ; "ahi no se puede entrar"
	ld (0c307h),a		;6a43   ; 0xC307 texto o paso en curso
	jr pon_aviso		;6a46   ; pon_aviso: Queda pendiente y el robot no anda
L_6A48:
	ld a,(0c31eh)		;6a48   ; 0xC31E casillas andadas: a las 174 se acaba
	cp 0aeh		;6a4b   ; 174 casillas
	jr c,L_6A66		;6a4d
	ld a,01bh		;6a4f   ; "ha pasado del limite"
	jr pon_aviso		;6a51   ; pon_aviso: Queda pendiente y el robot no anda
aviso_n:		; El aviso de ese paso
	ld a,b			;6a53
	dec a			;6a54
	ld hl,06a94h		;6a55   ; t_avisos: Sus tres avisos
	add a,l			;6a58   ; HL + A
	ld l,a			;6a59
	jr nc,L_6A5D		;6a5a
	inc h			;6a5c   ; con su acarreo
L_6A5D:
	ld a,(hl)			;6a5d
pon_aviso:		; Queda pendiente y el robot no anda
	ld (0c308h),a		;6a5e   ; 0xC308 aviso pendiente de leer (F5)
	ld a,0ffh		;6a61   ; pendiente
	ld (0c321h),a		;6a63   ; 0xC321 0xFF: hay un aviso y el robot no anda
L_6A66:
	ld a,(0c370h)		;6a66   ; 0xC370 0xFF: el mapa ya no se ve
	or a			;6a69
	ret m			;6a6a   ; ya se dio
	ld hl,0c361h		;6a6b   ; 0xC361 trozo entregado en cada sitio (12)
	ld c,000h		;6a6e   ; cuantos trozos hay
	ld b,00ch		;6a70   ; doce sitios
L_6A72:
	ld a,(hl)			;6a72
	inc hl			;6a73
	or a			;6a74
	jr z,L_6A78		;6a75
	inc c			;6a77
L_6A78:
	djnz L_6A72		;6a78
	ld a,c			;6a7a
	cp 009h		;6a7b   ; con siete de verdad (y los dos de relleno)
	ret c			;6a7d
	ld a,0ffh		;6a7e   ; pendiente
	ld (0c321h),a		;6a80   ; 0xC321 0xFF: hay un aviso y el robot no anda
	ld a,01dh		;6a83   ; el mapa deja de verse
	ld (0c308h),a		;6a85   ; 0xC308 aviso pendiente de leer (F5)
	ret			;6a88

; ----------------------------------------------------------------------
; DATOS t_prohibidas: Las cuatro casillas prohibidas (0xC173 + fila x 40 +
;   columna)
;   0x6a89..0x6a91  (8 bytes)
DATA_t_prohibidas:
	defw 0c291h,0c26bh,0c26ch,0c2bbh	; 6a89

; ----------------------------------------------------------------------
; DATOS t_casillas_aviso: 10, 28 y 55
;   0x6a91..0x6a94  (3 bytes)
DATA_t_casillas_aviso:
	defb 00ah,01ch,037h	; 6a91

; ----------------------------------------------------------------------
; DATOS t_avisos: Sus tres avisos (0x10, 0x1C, 0x12) y los otros tres que
;   acaban con RETURN (0x1D, 0x11, 0x1F)
;   0x6a94..0x6a9a  (6 bytes)
DATA_t_avisos:
	defb 010h,01ch,012h,01dh,011h,01fh	; 6a94

; ======================================================================
; CODIGO 0x6a9a..0x6b7b  (225 bytes)
; ======================================================================


raya_casilla:		; Pinta en el mapa la casilla marcada
	ld a,(0c370h)		;6a9a   ; 0xC370 0xFF: el mapa ya no se ve
	or a			;6a9d
	ret m			;6a9e   ; bit 7: nada que hacer
	ld hl,(0c376h)		;6a9f   ; 0xC376 casilla marcada en el mapa
	ld de,0c173h		;6aa2   ; 0xC173 origen de la casilla del robot
	or a			;6aa5   ; sin acarreo
	sbc hl,de		;6aa6
	call 0bfa9h		;6aa8   ; la casilla del mapa
	ld hl,0c7d9h		;6aab   ; 0xC7D9 su mitad de abajo
	ld b,003h		;6aae   ; con una raya de color 1
L_6AB0:
	ld (hl),011h		;6ab0   ; la raya: dos puntos de color 1
	inc hl			;6ab2
	ld a,(hl)			;6ab3
	and 00fh		;6ab4   ; y medio byte del otro lado
	or 010h		;6ab6   ; con la otra mitad en 1
	ld (hl),a			;6ab8   ; tres lineas
	inc hl			;6ab9
	djnz L_6AB0		;6aba
	ld hl,(0c376h)		;6abc   ; 0xC376 casilla marcada en el mapa
	ld de,0c173h		;6abf   ; 0xC173 origen de la casilla del robot
	or a			;6ac2   ; sin acarreo
	sbc hl,de		;6ac3
	push hl			;6ac5
	ld de,00258h		;6ac6
	add hl,de			;6ac9
	call sitio_casilla		;6aca   ; sitio_casilla: De fila y columna a la VRAM
	ld (0c008h),hl		;6acd   ; 0xC008 donde pintar la casilla (VRAM)
	pop de			;6ad0
	ld hl,0c00bh		;6ad1   ; 0xC00B mapa de dia y noche, 9 x 40
	add hl,de			;6ad4
	ld c,(hl)			;6ad5
	ld hl,(0c008h)		;6ad6   ; 0xC008 donde pintar la casilla (VRAM)
	jp pinta_casilla		;6ad9   ; y a la pantalla
quita_casilla:		; Una casilla marcada menos
	ld hl,0c31bh		;6adc   ; 0xC31B casillas marcadas por andar
	ld a,(hl)			;6adf   ; 0xC31B casillas marcadas por andar
	or a			;6ae0
	ret z			;6ae1   ; no hay
	dec (hl)			;6ae2   ; 0xC31B casillas marcadas por andar
	ld hl,0c31ch		;6ae3   ; 0xC31C casillas deshechas (no se usa)
	dec (hl)			;6ae6   ; 0xC31C casillas deshechas (no se usa)
	ld a,080h		;6ae7   ; puede acabar en pared
	ld (0c327h),a		;6ae9   ; 0xC327 0x80: acaba en una pared
	ld a,(0c370h)		;6aec   ; 0xC370 0xFF: el mapa ya no se ve
	or a			;6aef
	jp m,L_6B19		;6af0
	ld hl,(0c376h)		;6af3   ; 0xC376 casilla marcada en el mapa
	ld de,0c173h		;6af6   ; 0xC173 origen de la casilla del robot
	or a			;6af9   ; sin acarreo
	sbc hl,de		;6afa
	push hl			;6afc
	ld de,00258h		;6afd
	add hl,de			;6b00
	call sitio_casilla		;6b01   ; sitio_casilla: De fila y columna a la VRAM
	ld (0c008h),hl		;6b04   ; 0xC008 donde pintar la casilla (VRAM)
	pop de			;6b07
	ld hl,0c00bh		;6b08   ; 0xC00B mapa de dia y noche, 9 x 40
	add hl,de			;6b0b
	ld c,(hl)			;6b0c
	push bc			;6b0d
	ex de,hl			;6b0e
	call 0bfa9h		;6b0f   ; la casilla limpia
	pop bc			;6b12
	ld hl,(0c008h)		;6b13   ; 0xC008 donde pintar la casilla (VRAM)
	call pinta_casilla		;6b16   ; pinta_casilla: La de 0xC7D1, clara u oscura
L_6B19:
	ld a,(0c2eeh)		;6b19   ; 0xC2EE sentido del paso que se deshace
mueve_marca:		; La marca, una casilla al rumbo A
	ld hl,06b7bh		;6b1c   ; t_salto_casilla: Lo que se mueve en la tabla
	ld b,a			;6b1f
	add a,l			;6b20   ; HL + A
	ld l,a			;6b21
	jr nc,L_6B25		;6b22
	inc h			;6b24   ; con su acarreo
L_6B25:
	ld c,(hl)			;6b25
	ld hl,(0c376h)		;6b26   ; 0xC376 casilla marcada en el mapa
	ld a,b			;6b29
	or a			;6b2a   ; el norte y el oeste restan
	jr z,L_6B39		;6b2b
	cp 003h		;6b2d   ; el oeste
	jr z,L_6B39		;6b2f
	ld a,c			;6b31
	add a,l			;6b32   ; HL + A
	ld l,a			;6b33
	jr nc,L_6B37		;6b34
	inc h			;6b36   ; con su acarreo
L_6B37:
	jr L_6B41		;6b37
L_6B39:
	ld a,c			;6b39   ; resta
	neg		;6b3a
	add a,l			;6b3c
	ld l,a			;6b3d
	jr c,L_6B41		;6b3e
	dec h			;6b40
L_6B41:
	ld (0c376h),hl		;6b41   ; 0xC376 casilla marcada en el mapa
	ld a,b			;6b44
	add a,a			;6b45
	ld hl,06b7fh		;6b46   ; t_salto_mapa: X e Y de una casilla en cada rumbo
	add a,l			;6b49   ; X e Y en el mapa
	ld l,a			;6b4a
	jr nc,L_6B4E		;6b4b
	inc h			;6b4d   ; con su acarreo
L_6B4E:
	ld a,(0c37bh)		;6b4e   ; 0xC37B X de la marca
	add a,(hl)			;6b51
	ld (0c37bh),a		;6b52   ; 0xC37B X de la marca
	inc hl			;6b55
	ld a,(0c37dh)		;6b56   ; 0xC37D Y de la marca
	add a,(hl)			;6b59
	ld (0c37dh),a		;6b5a   ; 0xC37D Y de la marca
	ret			;6b5d
pon_casilla:		; Una casilla mas
	ld hl,0c31bh		;6b5e   ; 0xC31B casillas marcadas por andar
	ld a,(hl)			;6b61   ; 0xC31B casillas marcadas por andar
	cp 027h		;6b62   ; 39 seguidas como mucho
	ret nc			;6b64
	inc (hl)			;6b65   ; 0xC31B casillas marcadas por andar
	ld a,080h		;6b66   ; puede acabar en pared
	ld (0c327h),a		;6b68   ; 0xC327 0x80: acaba en una pared
	xor a			;6b6b   ; 0: calla el zumbido
	ld (0c2ech),a		;6b6c   ; 0xC2EC sonido del panel: 0 y 1 suenan
	call suena_panel		;6b6f   ; suena_panel: Segun 0xC2EC
	ld a,(0c2edh)		;6b72   ; 0xC2ED rumbo pedido: 0 norte, 1 sur, 2 este, 3 oeste
	call mueve_marca		;6b75   ; mueve_marca: La marca, una casilla al rumbo A
	jp raya_casilla		;6b78   ; raya_casilla: Pinta en el mapa la casilla marcada

; ----------------------------------------------------------------------
; DATOS t_salto_casilla: Lo que se mueve en la tabla: 40, 40, 1 y 1
;   0x6b7b..0x6b7f  (4 bytes)
DATA_t_salto_casilla:
	defb 028h,028h,001h,001h	; 6b7b

; ----------------------------------------------------------------------
; DATOS t_salto_mapa: X e Y de una casilla en cada rumbo
;   0x6b7f..0x6b87  (8 bytes)
DATA_t_salto_mapa:
	defb 000h,0f8h	; 6b7f
	defb 000h,008h	; 6b81
	defb 004h,000h	; 6b83
	defb 0fch,000h	; 6b85

; ======================================================================
; CODIGO 0x6b87..0x6c4f  (200 bytes)
; ======================================================================


sitio_casilla:		; De fila y columna a la VRAM
	ld b,000h		;6b87
	ld de,00028h		;6b89
	or a			;6b8c   ; sin acarreo
L_6B8D:
	sbc hl,de		;6b8d
	inc b			;6b8f
	jr nc,L_6B8D		;6b90
	add hl,de			;6b92
	ld a,l			;6b93
	add a,00ch		;6b94   ; el margen
	ld l,a			;6b96
	ld h,b			;6b97
	sla h		;6b98   ; x 8 lineas
	add hl,hl			;6b9a
	inc l			;6b9b
	ret			;6b9c
pinta_casilla:		; La de 0xC7D1, clara u oscura (C = 1)
	push hl			;6b9d
	ld a,c			;6b9e
	cp 001h		;6b9f
	call z,oscurece		;6ba1   ; oscurece: El color 5 de la casilla pasa a 0x0C
	ld de,0c7d1h		;6ba4   ; 0xC7D1 una casilla del mapa (16 bytes)
	ld b,008h		;6ba7   ; ocho lineas de 4 puntos
L_6BA9:
	di			;6ba9
	call 083ddh		;6baa   ; b01 vram_escribe: Prepara la VRAM para escribir en HL
	ld a,(de)			;6bad
	inc de			;6bae
	call 0f300h		;6baf   ; OUT (datos del VDP), A
	ld a,(de)			;6bb2
	inc de			;6bb3
	call 0f300h		;6bb4   ; OUT (datos del VDP), A
	ei			;6bb7
	ld a,080h		;6bb8   ; 128 bytes: la linea de abajo
	add a,l			;6bba
	ld l,a			;6bbb
	jr nc,L_6BBF		;6bbc
	inc h			;6bbe   ; con su acarreo
L_6BBF:
	djnz L_6BA9		;6bbf
	pop hl			;6bc1
	inc hl			;6bc2
	inc hl			;6bc3
	ret			;6bc4
oscurece:		; El color 5 de la casilla pasa a 0x0C
	ld de,0c7d1h		;6bc5   ; 0xC7D1 una casilla del mapa (16 bytes)
	ld b,010h		;6bc8   ; los 16 bytes
L_6BCA:
	ld a,(de)			;6bca
	call oscurece_dos		;6bcb   ; oscurece_dos: Dos puntos
	ld (de),a			;6bce
	inc de			;6bcf
	djnz L_6BCA		;6bd0
	ret			;6bd2
oscurece_dos:		; Dos puntos
	ld c,a			;6bd3
	and 00fh		;6bd4
	cp 005h		;6bd6   ; el punto de la derecha es tierra?
	ld a,c			;6bd8
	jr nz,L_6BE0		;6bd9
	and 0f0h		;6bdb
	or 00ch		;6bdd   ; en gris
	ld c,a			;6bdf
L_6BE0:
	and 0f0h		;6be0
	cp 050h		;6be2   ; y el de la izquierda?
	ld a,c			;6be4
	ret nz			;6be5
	and 00fh		;6be6   ; las unidades
	or 0c0h		;6be8   ; en gris
	ret			;6bea
partida_nueva:		; Todo a cero y los valores de salida
	xor a			;6beb
	ld (0c795h),a		;6bec   ; 0xC795 paso de la persiana de los botones
	ld hl,0c2deh		;6bef   ; 0xC2DE 0x80: mirando la calle, sin llamar al espia
	ld bc,00095h		;6bf2   ; de 0xC2DE a 0xC372
L_6BF5:
	ld (hl),000h		;6bf5
	inc hl			;6bf7
	dec bc			;6bf8
	ld a,b			;6bf9
	or c			;6bfa   ; quedan?
	jr nz,L_6BF5		;6bfb
	ld hl,06c4fh		;6bfd   ; d_partida: Mando suelto, el robot en 0xC2A5 y en
	ld de,0c373h		;6c00   ; 0xC373 mando: un 0 en cada direccion o boton
	ld bc,0000ch		;6c03   ; mando, robot y hora
	ldir		;6c06
	ld hl,0c37fh		;6c08   ; 0xC37F protector de la pantalla
	xor a			;6c0b
	ld b,003h		;6c0c   ; 0xC37F a 0xC381
L_6C0E:
	ld (hl),a			;6c0e
	inc hl			;6c0f
	djnz L_6C0E		;6c10
	ld hl,06c5bh		;6c12   ; t_duenos: 228 cientos de dolares y de que sitio es cada objeto
	ld de,0c382h		;6c15   ; dinero y duenos de los objetos
	ld bc,00016h		;6c18   ; 22 objetos
	ldir		;6c1b
	call 0a942h		;6c1d   ; b01 limpia_todo: Pantalla vacia y cursor arriba
	call 08710h		;6c20   ; b01 lee_mando: Deja en 0xC373 el mando
	call 085b2h		;6c23   ; b01 lee_teclas: Deja en 0xC30D la tecla recien pulsada
	xor a			;6c26
	ld (0c373h),a		;6c27   ; 0xC373 mando: un 0 en cada direccion o boton
	ld (0c30dh),a		;6c2a   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	ld a,0ffh		;6c2d   ; ningun objeto elegido
	ld (0c303h),a		;6c2f   ; 0xC303 objeto que se ofrece
	ld (0c30eh),a		;6c32   ; 0xC30E se pone a 0xFF y no se lee
	ld a,03fh		;6c35
	ld (0c30ch),a		;6c37   ; no la lee nadie
	ld hl,03f00h		;6c3a   ; los satelites, cada uno en su esquina
	ld (0c2e2h),hl		;6c3d   ; 0xC2E2 satelite 1, Y
	ld hl,00ac6h		;6c40
	ld (0c2e4h),hl		;6c43   ; 0xC2E4 satelite 1, X
	ld a,001h		;6c46   ; los sitios 6 y 9 no tienen trozo
	ld (0c367h),a		;6c48   ; 0xC367 sitio 6: no hay nadie
	ld (0c36ah),a		;6c4b   ; 0xC36A sitio 9: no tiene trozo
	ret			;6c4e

; ----------------------------------------------------------------------
; DATOS d_partida: Mando suelto, el robot en 0xC2A5 y en (0x70, 0xCE), fase 2
;   0x6c4f..0x6c5b  (12 bytes)
DATA_d_partida:
	defb 01fh,01fh,000h,0a5h,0c2h,0a5h,0c2h,070h,070h,0ceh,0ceh,002h	; 6c4f  .......pp...

; ----------------------------------------------------------------------
; DATOS t_duenos: 228 cientos de dolares y de que sitio es cada objeto; el
;   ultimo es "eso es todo"
;   0x6c5b..0x6c71  (22 bytes)
DATA_t_duenos:
	defb 0e4h,000h,000h,005h,005h,004h,004h,001h,001h,002h,002h,00bh,00bh,00ah,00ah,003h	; 6c5b  ................
	defb 003h,007h,007h,008h,008h,0ffh	; 6c6b

; ======================================================================
; CODIGO 0x6c71..0x6d55  (228 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- La portada ---
; ----------------------------------------------------------------------
portada:		; Letreros, dibujo, tres voces y tres colores que corren
	di			;6c71
	call 0836eh		;6c72   ; b01 borra_pantalla: Apaga, borra la pagina y los sprites
	ei			;6c75
	ld hl,06d73h		;6c76   ; el rotulo de 0x6D73
	call 084eah		;6c79   ; b01 texto_mudo: Rotulo
	ld hl,06d84h		;6c7c   ; el rotulo de 0x6D84
	call 084eah		;6c7f   ; b01 texto_mudo: Rotulo
	ld hl,06da1h		;6c82   ; el rotulo de 0x6DA1
	call 084eah		;6c85   ; b01 texto_mudo: Rotulo
	ld hl,06db4h		;6c88   ; el rotulo de 0x6DB4
	call 084eah		;6c8b   ; b01 texto_mudo: Rotulo
	di			;6c8e
	call 08338h		;6c8f   ; b01 enciende: Pantalla y sprites a la vista
	ei			;6c92
	ld a,(0c2eah)		;6c93   ; espera
	dec a			;6c96
	ld c,a			;6c97
L_6C98:
	ld a,(0c2eah)		;6c98   ; 255 cuadros
	cp c			;6c9b
	jr nz,L_6C98		;6c9c
	di			;6c9e
	call 08353h		;6c9f   ; b01 apaga: Pantalla y sprites fuera
	ei			;6ca2
	ld a,011h		;6ca3   ; el dibujo de la portada
	call 08d3ch		;6ca5   ; b01 saca_dibujo: El dibujo A
	di			;6ca8
	ld hl,06d55h		;6ca9   ; su paleta
	call 084b1h		;6cac   ; b01 pon_15_colores: Los colores 1 a 15 desde HL
	call 08338h		;6caf   ; b01 enciende: Pantalla y sprites a la vista
	ld a,(0ffe7h)		;6cb2   ; 0xFFE7 RG8SAV
	set 1,a		;6cb5   ; sin sprites
	ld c,008h		;6cb7   ; R#8
	ld b,a			;6cb9
	call 083bfh		;6cba   ; b01 vdp_reg: Escribe B en el registro C del VDP y guarda copia
	ei			;6cbd
	xor a			;6cbe
	ld (0c399h),a		;6cbf   ; 0xC399 volumen del final de la portada
	ld de,06dd0h		;6cc2   ; m_portada: La musica
	call toca		;6cc5   ; la musica
bucle_portada:		; Hasta que se pulse algo
	call 082d1h		;6cc8   ; b01 espera_cuadro: Espera a que suba el reloj
	call 085b2h		;6ccb   ; b01 lee_teclas: Deja en 0xC30D la tecla recien pulsada
	call 08710h		;6cce   ; b01 lee_mando: Deja en 0xC373 el mando
	ld a,(0c2eah)		;6cd1   ; 0xC2EA reloj: sube cada 4 cuadros
	and 00fh		;6cd4   ; cada 16 cuadros
	call z,corre_colores		;6cd6   ; los tres colores
	call un_cuadro_de_musica		;6cd9   ; la musica
	ld a,(0c399h)		;6cdc   ; 0xC399 volumen del final de la portada
	or a			;6cdf
	jr nz,fundido		;6ce0   ; ya se va
	ld a,(0c30dh)		;6ce2   ; 0xC30D tecla pulsada: 1 a 5 = F1 a F5
	or a			;6ce5
	jr nz,L_6CF1		;6ce6
	ld a,(0c373h)		;6ce8   ; 0xC373 mando: un 0 en cada direccion o boton
	cp 01fh		;6ceb   ; nada pulsado
	jr nz,L_6CF1		;6ced
	jr bucle_portada		;6cef   ; bucle_portada: Hasta que se pulse algo
L_6CF1:
	ld a,00ch		;6cf1   ; baja la musica
	ld (0c399h),a		;6cf3   ; 0xC399 volumen del final de la portada
	jr bucle_portada		;6cf6   ; bucle_portada: Hasta que se pulse algo
fundido:		; Un punto de volumen cada 16 cuadros
	cp 001h		;6cf8
	jr z,fin_portada		;6cfa   ; fin_portada: Callada, y a empezar
	ld hl,0c399h		;6cfc   ; 0xC399 volumen del final de la portada
	ld a,(0c39ah)		;6cff   ; 0xC39A cuenta del fundido
	inc a			;6d02
	and 00fh		;6d03   ; cada 16 vueltas
	ld (0c39ah),a		;6d05   ; 0xC39A cuenta del fundido
	jr nz,bucle_portada		;6d08   ; bucle_portada: Hasta que se pulse algo
	dec (hl)			;6d0a   ; 0xC399 volumen del final de la portada
	jr bucle_portada		;6d0b   ; bucle_portada: Hasta que se pulse algo
fin_portada:		; Callada, y a empezar
	ld e,000h		;6d0d   ; volumen 0
	ld a,008h		;6d0f
	call 00093h		;6d11   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,009h		;6d14
	call 00093h		;6d16   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,00ah		;6d19
	call 00093h		;6d1b   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	di			;6d1e
	call 08338h		;6d1f   ; b01 enciende: Pantalla y sprites a la vista
	call 084aeh		;6d22   ; la paleta del juego
	ei			;6d25
	call partida_nueva		;6d26   ; partida nueva
	jp 08019h		;6d29   ; b01 vuelve_a_empezar: Detras de la portada
corre_colores:		; Enciende por turno los colores 5, 6 y 7
	ld a,(0c398h)		;6d2c   ; 0xC398 color que se enciende en la portada
	inc a			;6d2f
	cp 003h		;6d30   ; tres
	jr c,L_6D35		;6d32
	xor a			;6d34
L_6D35:
	ld (0c398h),a		;6d35   ; 0xC398 color que se enciende en la portada
	add a,005h		;6d38   ; 5, 6 y 7
	ld c,a			;6d3a
	ld d,005h		;6d3b
L_6D3D:
	ld a,d			;6d3d
	cp c			;6d3e
	ld a,051h		;6d3f   ; encendido
	ld e,007h		;6d41
	jr z,L_6D49		;6d43
	ld a,000h		;6d45   ; apagado
	ld e,002h		;6d47
L_6D49:
	di			;6d49
	call 083adh		;6d4a   ; b01 paleta: El color D
	ei			;6d4d
	inc d			;6d4e
	ld a,d			;6d4f
	cp 008h		;6d50   ; los tres
	jr c,L_6D3D		;6d52
	ret			;6d54

; ----------------------------------------------------------------------
; DATOS t_paleta_portada: Los 15 colores
;   0x6d55..0x6d73  (30 bytes)
DATA_t_paleta_portada:
	defb 000h,000h,075h,000h,075h,005h,000h,000h,051h,007h,000h,002h,000h,002h,074h,003h	; 6d55  ..u.u...Q.....t.
	defb 054h,006h,032h,004h,043h,005h,000h,002h,000h,000h,055h,005h,077h,007h	; 6d65  T.2.C.....U.w.

; ----------------------------------------------------------------------
; DATOS s_original: "ORIGINAL GAME"
;   0x6d73..0x6d84  (17 bytes)
DATA_s_original:
	defb 00ch,02dh,000h,04fh,052h,049h,047h,049h,04eh,041h,04ch,020h,047h,041h,04dh,045h	; 6d73  .-.ORIGINAL GAME
	defb 000h	; 6d83

; ----------------------------------------------------------------------
; DATOS s_activision: "@ 1988 Activisition Inc.", con la errata
;   0x6d84..0x6da1  (29 bytes)
DATA_s_activision:
	defb 08ch,031h,000h,020h,040h,020h,031h,039h,038h,038h,020h,041h,063h,074h,069h,076h	; 6d84  .1. @ 1988 Activ
	defb 069h,073h,069h,074h,069h,06fh,06eh,020h,049h,06eh,063h,02eh,000h	; 6d94  isition Inc..

; ----------------------------------------------------------------------
; DATOS s_reprogramado: "REPROGRAMMED BY"
;   0x6da1..0x6db4  (19 bytes)
DATA_s_reprogramado:
	defb 08ch,03ah,000h,052h,045h,050h,052h,04fh,047h,052h,041h,04dh,04dh,045h,044h,020h	; 6da1  .:.REPROGRAMMED
	defb 042h,059h,000h	; 6db1

; ----------------------------------------------------------------------
; DATOS s_pony: "   1988 PONY CANYON INC."
;   0x6db4..0x6dd0  (28 bytes)
DATA_s_pony:
	defb 00ch,03fh,000h,020h,020h,020h,031h,039h,038h,038h,020h,050h,04fh,04eh,059h,020h	; 6db4  .?.   1988 PONY
	defb 043h,041h,04eh,059h,04fh,04eh,020h,049h,04eh,043h,02eh,000h	; 6dc4  CANYON INC..

; ----------------------------------------------------------------------
; DATOS m_portada: La musica: tres voces en letras, separadas por ':'
;   0x6dd0..0x6f28  (344 bytes)
DATA_m_portada:
	defb 02ah,030h,02ch,031h,032h,02ch,030h,02ch,030h,02ch,031h,032h,02ch,031h,030h,02ch,038h,030h,054h,032h,04fh,035h,052h,036h,034h,052h,024h,042h,034h,02bh,043h,047h	; 6dd0  *0,12,0,0,12,10,80T2O5R64R$B4+CG
	defb 02bh,046h,031h,032h,024h,042h,034h,02bh,043h,047h,02bh,045h,038h,047h,034h,024h,042h,02bh,043h,047h,038h,024h,042h,034h,02bh,043h,047h,02bh,046h,031h,032h,024h	; 6df0  +F12$B4+CG+E8G4$B+CG8$B4+CG+F12$
	defb 042h,034h,02bh,043h,047h,02bh,045h,038h,047h,034h,024h,042h,02bh,043h,047h,038h,024h,042h,034h,02bh,043h,047h,02bh,046h,031h,032h,024h,042h,034h,02bh,043h,047h	; 6e10  B4+CG+E8G4$B+CG8$B4+CG+F12$B4+CG
	defb 02bh,045h,038h,047h,034h,024h,042h,02bh,043h,047h,038h,024h,042h,034h,02bh,043h,047h,02bh,046h,031h,032h,024h,042h,034h,02bh,043h,047h,02bh,045h,038h,047h,034h	; 6e30  +E8G4$B+CG8$B4+CG+F12$B4+CG+E8G4
	defb 024h,042h,02bh,043h,047h,038h,024h,042h,034h,047h,024h,042h,02bh,043h,052h,047h,024h,042h,02bh,043h,052h,047h,024h,042h,02bh,043h,02bh,046h,02bh,045h,02bh,043h	; 6e50  $B+CG8$B4G$B+CRG$B+CRG$B+C+F+E+C
	defb 038h,024h,042h,034h,047h,024h,042h,02bh,043h,052h,047h,024h,042h,02bh,043h,052h,047h,024h,042h,02bh,043h,02bh,046h,038h,02bh,045h,024h,042h,034h,047h,024h,042h	; 6e70  8$B4G$B+CRG$B+CRG$B+C+F8+E$B4G$B
	defb 02bh,043h,052h,047h,024h,042h,02bh,043h,052h,047h,024h,042h,02bh,043h,02bh,046h,02bh,045h,02bh,043h,038h,024h,042h,034h,047h,024h,042h,02bh,043h,052h,047h,024h	; 6e90  +CRG$B+CRG$B+C+F+E+C8$B4G$B+CRG$
	defb 042h,02bh,043h,052h,047h,024h,042h,02bh,043h,02bh,046h,038h,02bh,045h,05dh,03ah,02ah,030h,02ch,031h,032h,02ch,030h,02ch,030h,02ch,031h,032h,02ch,037h,02ch,038h	; 6eb0  B+CRG$B+C+F8+E]:*0,12,0,0,12,7,8
	defb 030h,054h,032h,04fh,033h,024h,042h,038h,02bh,043h,034h,047h,052h,047h,038h,024h,042h,02bh,043h,047h,034h,024h,042h,02bh,043h,02bh,046h,038h,024h,042h,038h,02bh	; 6ed0  0T2O3$B8+C4GRG8$B+CG4$B+C+F8$B8+
	defb 043h,034h,047h,052h,047h,038h,024h,042h,02bh,043h,047h,034h,02bh,043h,024h,042h,047h,038h,05dh,03ah,02ah,030h,02ch,031h,035h,02ch,030h,02ch,031h,02ch,034h,02ch	; 6ef0  C4GRG8$B+CG4+C$BG8]:*0,15,0,1,4,
	defb 030h,02ch,030h,054h,032h,04fh,032h,043h,038h,043h,043h,043h,034h,043h,052h,043h,038h,043h,034h,043h,031h,036h,05dh,000h	; 6f10  0,0T2O2C8CCC4CRC8C4C16].

; ======================================================================
; CODIGO 0x6f28..0x71f4  (716 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; --- La musica de la portada: notas escritas con letras ---
; ----------------------------------------------------------------------
toca:		; Reparte las tres voces de DE
	push bc			;6f28
	push de			;6f29
	ld hl,0c39bh		;6f2a   ; 0xC39B las tres voces de la portada
	ld b,006h		;6f2d   ; seis bytes
L_6F2F:
	ld (hl),0ffh		;6f2f   ; sin voz
	inc hl			;6f31
	djnz L_6F2F		;6f32
	ld hl,0c39bh		;6f34   ; 0xC39B las tres voces de la portada
	ld b,003h		;6f37   ; tres voces
L_6F39:
	ld (hl),e			;6f39
	inc hl			;6f3a
	ld (hl),d			;6f3b
	inc hl			;6f3c
L_6F3D:
	ld a,(de)			;6f3d
	inc de			;6f3e
	or a			;6f3f
	jr z,L_6F48		;6f40
	cp 03ah		;6f42   ; ':': la siguiente
	jr nz,L_6F3D		;6f44
	djnz L_6F39		;6f46
L_6F48:
	ld e,03fh		;6f48   ; los tres tonos abiertos, sin ruido
	ld a,007h		;6f4a
	call 00093h		;6f4c   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld hl,0c39bh		;6f4f   ; 0xC39B las tres voces de la portada
	call empieza_voces		;6f52   ; empieza_voces: Las tres fichas de 20 bytes
	pop de			;6f55
	pop bc			;6f56
	ret			;6f57
empieza_voces:		; Las tres fichas de 20 bytes
	ld ix,0c3a6h		;6f58   ; 0xC3A6 ficha de la voz 1
	ld b,003h		;6f5c
	ld de,00014h		;6f5e   ; 20 bytes por ficha
L_6F61:
	ld c,(hl)			;6f61
	inc hl			;6f62
	ld (ix+001h),c		;6f63   ; +0x01 por donde lee (baja)
	ld (ix+003h),c		;6f66   ; +0x03 principio (baja)
	ld a,(hl)			;6f69
	inc hl			;6f6a
	ld (ix+002h),a		;6f6b   ; +0x02 por donde lee (alta)
	ld (ix+004h),a		;6f6e   ; +0x04 principio (alta)
	and c			;6f71
	add a,001h		;6f72   ; 0xFFFF: no hay
	sbc a,a			;6f74
	ld (ix+000h),a		;6f75   ; +0x00 fase de la envolvente; bit 7: callada
	ld (ix+005h),001h		;6f78   ; +0x05 lo que dura la nota (baja)
	ld (ix+006h),000h		;6f7c   ; +0x06 lo que dura la nota (alta)
	add ix,de		;6f80
	djnz L_6F61		;6f82
	ret			;6f84
un_cuadro_de_musica:		; Las tres voces; acarreo si ya no queda ninguna
	ld a,0ffh		;6f85
	ld (0c3a1h),a		;6f87   ; 0xC3A1 queda alguna voz
	ld ix,0c3a6h		;6f8a   ; 0xC3A6 ficha de la voz 1
	inc a			;6f8e
L_6F8F:
	ld (0c3a2h),a		;6f8f   ; 0xC3A2 voz en curso
	bit 7,(ix+000h)		;6f92   ; esa ha acabado
	jr nz,L_6F9F		;6f96
	xor a			;6f98
	ld (0c3a1h),a		;6f99   ; 0xC3A1 queda alguna voz
	call una_voz		;6f9c   ; una_voz: Un cuadro menos de la nota
L_6F9F:
	ld de,00014h		;6f9f
	add ix,de		;6fa2
	ld a,(0c3a2h)		;6fa4   ; 0xC3A2 voz en curso
	inc a			;6fa7
	cp 003h		;6fa8   ; tres voces
	jr c,L_6F8F		;6faa
	ld a,(0c3a1h)		;6fac   ; 0xC3A1 queda alguna voz
	or a			;6faf
	ret z			;6fb0   ; 0: nada que hacer
	scf			;6fb1
	ret			;6fb2
una_voz:		; Un cuadro menos de la nota; al acabar, lee la siguiente
	ld l,(ix+005h)		;6fb3   ; +0x05 lo que dura la nota (baja)
	ld h,(ix+006h)		;6fb6   ; +0x06 lo que dura la nota (alta)
	dec hl			;6fb9
	ld (ix+005h),l		;6fba   ; +0x05 lo que dura la nota (baja)
	ld (ix+006h),h		;6fbd   ; +0x06 lo que dura la nota (alta)
	ld a,l			;6fc0
	or h			;6fc1
	jr nz,L_7039		;6fc2   ; sigue la nota
	ld e,(ix+001h)		;6fc4   ; +0x01 por donde lee (baja)
	ld d,(ix+002h)		;6fc7   ; +0x02 por donde lee (alta)
	ld a,(ix+010h)		;6fca   ; su octava
	ld (0c3a3h),a		;6fcd   ; 0xC3A3 octava
	xor a			;6fd0
	ld (0c3a4h),a		;6fd1   ; sin alterar
L_6FD4:
	ld a,(de)			;6fd4
	or a			;6fd5
	jr z,voz_acabada		;6fd6   ; fin
	cp 03ah		;6fd8   ; fin de la voz
	jr z,voz_acabada		;6fda   ; voz_acabada: Callada para siempre
	inc de			;6fdc
	call orden_musical		;6fdd   ; orden_musical: Una letra
	jr L_6FD4		;6fe0
orden_musical:		; Una letra
	cp 05dh		;6fe2   ; ']': otra vez
	jr z,vuelta_de_la_voz		;6fe4   ; vuelta_de_la_voz: Al principio de la voz
	cp 02ah		;6fe6   ; '*': la envolvente
	jr z,orden_envolvente		;6fe8   ; orden_envolvente: Siete numeros
	cp 054h		;6fea   ; 'T': el tempo
	jr z,orden_tempo		;6fec   ; orden_tempo: T
	cp 056h		;6fee   ; 'V': el volumen
	jr z,orden_volumen		;6ff0   ; orden_volumen: V
	cp 04fh		;6ff2   ; 'O': la octava
	jp z,orden_octava		;6ff4   ; orden_octava: O, O+ y O-
	cp 02bh		;6ff7   ; '+': una octava mas, solo para esta nota
	jp z,una_octava_mas		;6ff9   ; una_octava_mas: +
	cp 02dh		;6ffc   ; '-': una menos
	jp z,una_octava_menos		;6ffe   ; una_octava_menos: -
	cp 023h		;7001   ; '#': sostenido
	jp z,sostenido		;7003   ; sostenido: #
	cp 024h		;7006   ; '$': bemol
	jp z,bemol		;7008   ; bemol: $
	pop hl			;700b   ; sera una nota
	call nota		;700c   ; nota: Busca la letra
	jr c,L_6FD4		;700f
	call longitud		;7011   ; su longitud
	call empieza_nota		;7014   ; la envolvente, desde el principio
	jr L_7024		;7017
voz_acabada:		; Callada para siempre
	xor a			;7019
	ld (ix+012h),a		;701a   ; +0x12 tono (baja)
	ld (ix+013h),a		;701d   ; +0x13 tono (alta)
	set 7,(ix+000h)		;7020   ; +0x00 fase de la envolvente; bit 7: callada
L_7024:
	ld (ix+001h),e		;7024   ; +0x01 por donde lee (baja)
	ld (ix+002h),d		;7027   ; +0x02 por donde lee (alta)
	ld l,(ix+012h)		;702a   ; +0x12 tono (baja)
	ld h,(ix+013h)		;702d   ; +0x13 tono (alta)
	ld a,(0c3a2h)		;7030   ; 0xC3A2 voz en curso
	ld c,a			;7033
	call escribe_tono		;7034   ; escribe_tono: El tono HL en la voz C, o callada
	jr L_703C		;7037
L_7039:
	call envolvente		;7039   ; envolvente: Un paso de volumen
L_703C:
	ld a,(0c3a2h)		;703c   ; 0xC3A2 voz en curso
	ld c,a			;703f
	ld a,(ix+00fh)		;7040   ; +0x0F volumen
	call pon_volumen		;7043   ; pon_volumen: El de la envolvente, o el del fundido
	ret			;7046
vuelta_de_la_voz:		; Al principio de la voz
	ld e,(ix+003h)		;7047   ; +0x03 principio (baja)
	ld d,(ix+004h)		;704a   ; +0x04 principio (alta)
	ret			;704d
orden_envolvente:		; Siete numeros: ataque, tope, ritmos, sostenido y final
	push ix		;704e
	pop hl			;7050
	ld bc,00008h		;7051
	add hl,bc			;7054
	ld b,007h		;7055   ; siete numeros
L_7057:
	call numero		;7057   ; numero: Un numero en letras
	ret c			;705a
	ld (hl),a			;705b
	inc hl			;705c
	dec b			;705d
	ret z			;705e
	ld a,(de)			;705f
	cp 02ch		;7060   ; una coma
	ret nz			;7062
	inc de			;7063
	jr L_7057		;7064
orden_tempo:		; T
	call numero		;7066   ; numero: Un numero en letras
	ret c			;7069
	ld (0c3a5h),a		;706a   ; 0xC3A5 tempo
	ret			;706d
orden_volumen:		; V: sin envolvente
	call numero		;706e   ; numero: Un numero en letras
	ret c			;7071
	ld (ix+00ch),a		;7072   ; +0x0C volumen sostenido
	xor a			;7075
	ld (ix+00ah),a		;7076   ; +0x0A ritmo del ataque
	ld (ix+00bh),a		;7079   ; +0x0B ritmo de la caida
	ld (ix+00eh),a		;707c   ; +0x0E cuando empieza el final
	ret			;707f
orden_octava:		; O, O+ y O-
	ld a,(de)			;7080
	cp 02bh		;7081
	jr z,L_708F		;7083
	cp 02dh		;7085
	jr z,L_7093		;7087
	call numero		;7089   ; numero: Un numero en letras
	ret c			;708c
	jr L_7099		;708d
L_708F:
	ld a,001h		;708f
	jr L_7095		;7091
L_7093:
	ld a,0ffh		;7093
L_7095:
	add a,(ix+010h)		;7095   ; +0x10 octava
	inc de			;7098
L_7099:
	ld (ix+010h),a		;7099   ; +0x10 octava
	ld (0c3a3h),a		;709c   ; 0xC3A3 octava
	ret			;709f
una_octava_mas:		; +
	ld hl,0c3a3h		;70a0   ; 0xC3A3 octava
	inc (hl)			;70a3   ; 0xC3A3 octava
	ret			;70a4
una_octava_menos:		; -
	ld hl,0c3a3h		;70a5   ; 0xC3A3 octava
	dec (hl)			;70a8   ; 0xC3A3 octava
	ret			;70a9
sostenido:		; #
	ld a,001h		;70aa
	ld (0c3a4h),a		;70ac   ; 0xC3A4 sostenido o bemol
	ret			;70af
bemol:		; $
	ld a,0ffh		;70b0
	ld (0c3a4h),a		;70b2   ; 0xC3A4 sostenido o bemol
	ret			;70b5
nota:		; Busca la letra; acarreo si no lo es
	ld b,008h		;70b6   ; siete notas y la R
	ld hl,071f4h		;70b8   ; ocho letras
L_70BB:
	cp (hl)			;70bb
	inc hl			;70bc
	jr z,L_70C4		;70bd
	inc hl			;70bf
	djnz L_70BB		;70c0
	scf			;70c2
	ret			;70c3
L_70C4:
	ld a,(hl)			;70c4
	cp 0ffh		;70c5   ; 0xFF: silencio
	jr z,L_70F3		;70c7
	ld a,(0c3a4h)		;70c9   ; con su alteracion
	add a,(hl)			;70cc
	add a,a			;70cd   ; x 2
	ld hl,07204h		;70ce   ; t_tonos: Los periodos de la primera octava, de do bemol a si sostenido
	ld c,a			;70d1
	ld b,000h		;70d2
	add hl,bc			;70d4
	ld a,(hl)			;70d5   ; la direccion
	inc hl			;70d6
	ld h,(hl)			;70d7   ; de la tabla
	ld l,a			;70d8
	ld a,(0c3a3h)		;70d9   ; 0xC3A3 octava
	or a			;70dc   ; la octava
	jp m,L_70E2		;70dd
	jr nz,L_70E4		;70e0
L_70E2:
	ld a,001h		;70e2
L_70E4:
	cp 009h		;70e4   ; ocho como mucho
	jr c,L_70EA		;70e6
	ld a,008h		;70e8   ; con ocho basta
L_70EA:
	dec a			;70ea
	jr z,L_70F6		;70eb
	srl h		;70ed   ; la mitad por octava
	rr l		;70ef
	jr L_70EA		;70f1
L_70F3:
	ld hl,00000h		;70f3   ; silencio
L_70F6:
	jr nc,L_70F9		;70f6   ; redondea
	inc hl			;70f8
L_70F9:
	ld (ix+012h),l		;70f9   ; +0x12 tono (baja)
	ld (ix+013h),h		;70fc   ; +0x13 tono (alta)
	xor a			;70ff
	ret			;7100
longitud:		; La de detras de la nota, o la de antes, por el tempo
	call numero		;7101   ; numero: Un numero en letras
	jr c,L_7109		;7104
	ld (ix+011h),a		;7106   ; +0x11 longitud por defecto
L_7109:
	ld c,(ix+011h)		;7109   ; +0x11 longitud por defecto
	ld a,(0c3a5h)		;710c   ; 0xC3A5 tempo
	ld hl,00000h		;710f
	ld b,h			;7112
L_7113:
	add hl,bc			;7113
	dec a			;7114
	jr nz,L_7113		;7115
	ld (ix+005h),l		;7117   ; +0x05 lo que dura la nota (baja)
	ld (ix+006h),h		;711a   ; +0x06 lo que dura la nota (alta)
	ret			;711d
envolvente:		; Un paso de volumen
	dec (ix+007h)		;711e   ; +0x07 cuadros del paso
	ret nz			;7121
	ld a,(ix+000h)		;7122   ; +0x00 fase de la envolvente; bit 7: callada
	or a			;7125   ; 0: ataque
	jr z,ataque		;7126   ; ataque: Sube
	dec a			;7128   ; 1: caida
	jr z,caida		;7129   ; caida: Baja
	dec a			;712b   ; 2: sostenido
	jr z,sostiene		;712c   ; sostiene: Espera al final de la nota
	dec a			;712e   ; 3: final
	jr z,final		;712f   ; final: Baja hasta callar
	ret			;7131
ataque:		; Sube
	inc (ix+00fh)		;7132   ; +0x0F volumen
	ld a,(ix+00fh)		;7135   ; +0x0F volumen
	cp (ix+009h)		;7138   ; +0x09 volumen del ataque
	jr nc,L_7190		;713b   ; ha llegado
	ld a,(ix+00ah)		;713d   ; +0x0A ritmo del ataque
	jp L_71CF		;7140
caida:		; Baja
	dec (ix+00fh)		;7143   ; +0x0F volumen
	ld a,(ix+00ch)		;7146   ; +0x0C volumen sostenido
	cp (ix+00fh)		;7149   ; +0x0F volumen
	jr nc,L_71A6		;714c
	ld a,(ix+00bh)		;714e   ; +0x0B ritmo de la caida
	jr L_71CF		;7151
sostiene:		; Espera al final de la nota
	ld a,(ix+006h)		;7153   ; +0x06 lo que dura la nota (alta)
	or a			;7156
	jr nz,L_7161		;7157
	ld a,(ix+00eh)		;7159   ; +0x0E cuando empieza el final
	cp (ix+005h)		;715c   ; +0x05 lo que dura la nota (baja)
	jr nc,L_71BE		;715f
L_7161:
	ld a,001h		;7161
	jr L_71CF		;7163
final:		; Baja hasta callar
	dec (ix+00fh)		;7165   ; +0x0F volumen
	jr z,L_71CA		;7168
	ld a,(ix+00dh)		;716a   ; +0x0D ritmo del final
	jr L_71CF		;716d
empieza_nota:		; Por donde empieza la envolvente
	ld a,(ix+012h)		;716f   ; +0x12 tono (baja)
	or (ix+013h)		;7172   ; +0x13 tono (alta)
	jr z,L_71CA		;7175   ; silencio
	ld a,(ix+008h)		;7177   ; +0x08 volumen de salida
	ld (ix+00fh),a		;717a   ; +0x0F volumen
	cp (ix+009h)		;717d   ; +0x09 volumen del ataque
	jr nc,L_7190		;7180   ; no hay ataque
	ld b,000h		;7182   ; fase 0: ataque
	ld a,(ix+00ah)		;7184   ; +0x0A ritmo del ataque
	or a			;7187
	jr nz,L_71CC		;7188   ; con su ritmo
	ld a,(ix+009h)		;718a   ; +0x09 volumen del ataque
	ld (ix+00fh),a		;718d   ; +0x0F volumen
L_7190:
	ld a,(ix+00ch)		;7190   ; +0x0C volumen sostenido
	cp (ix+00fh)		;7193   ; +0x0F volumen
	jr nc,L_71A6		;7196
	ld b,001h		;7198   ; fase 1: caida
	ld a,(ix+00bh)		;719a   ; +0x0B ritmo de la caida
	or a			;719d
	jr nz,L_71CC		;719e
	ld a,(ix+00ch)		;71a0   ; +0x0C volumen sostenido
	ld (ix+00fh),a		;71a3   ; +0x0F volumen
L_71A6:
	ld a,(ix+00fh)		;71a6   ; +0x0F volumen
	or a			;71a9
	jr z,L_71CA		;71aa
	ld a,(ix+006h)		;71ac   ; +0x06 lo que dura la nota (alta)
	or a			;71af
	jr nz,L_71B8		;71b0
	ld a,(ix+005h)		;71b2   ; +0x05 lo que dura la nota (baja)
	cp (ix+00eh)		;71b5   ; +0x0E cuando empieza el final
L_71B8:
	ld b,002h		;71b8   ; fase 2: sostenido
	ld a,001h		;71ba
	jr nc,L_71CC		;71bc
L_71BE:
	ld b,003h		;71be   ; fase 3: final
	ld a,(ix+00dh)		;71c0   ; +0x0D ritmo del final
	or a			;71c3
	jr nz,L_71CC		;71c4
	ld (ix+00fh),000h		;71c6   ; +0x0F volumen
L_71CA:
	ld b,004h		;71ca   ; fase 4: callada
L_71CC:
	ld (ix+000h),b		;71cc   ; +0x00 fase de la envolvente; bit 7: callada
L_71CF:
	ld (ix+007h),a		;71cf   ; +0x07 cuadros del paso
	ret			;71d2
numero:		; Un numero en letras; acarreo si no hay
	call cifra		;71d3   ; cifra: Una cifra
	ret c			;71d6
	push bc			;71d7
L_71D8:
	ld b,a			;71d8
	call cifra		;71d9   ; cifra: Una cifra
	jr c,L_71E7		;71dc
	ld c,a			;71de
	ld a,b			;71df   ; x 2
	add a,a			;71e0
	add a,a			;71e1   ; x 4
	add a,b			;71e2   ; x 5
	add a,a			;71e3   ; x 10
	add a,c			;71e4
	jr L_71D8		;71e5
L_71E7:
	ld a,b			;71e7
	or a			;71e8
	pop bc			;71e9
	ret			;71ea
cifra:		; Una cifra; acarreo si no lo es
	ld a,(de)			;71eb
	sub 030h		;71ec   ; de codigo a cifra
	cp 00ah		;71ee
	ccf			;71f0
	ret c			;71f1
	inc de			;71f2
	ret			;71f3

; ----------------------------------------------------------------------
; DATOS t_notas: C D E F G A B R, y su sitio en la tabla
;   0x71f4..0x7204  (16 bytes)
DATA_t_notas:
	defb 043h,001h	; 71f4
	defb 044h,003h	; 71f6
	defb 045h,005h	; 71f8
	defb 046h,006h	; 71fa
	defb 047h,008h	; 71fc
	defb 041h,00ah	; 71fe
	defb 042h,00ch	; 7200
	defb 052h,0ffh	; 7202

; ----------------------------------------------------------------------
; DATOS t_tonos: Los periodos de la primera octava, de do bemol a si sostenido
;   0x7204..0x7220  (28 bytes)
DATA_t_tonos:
	defw 00fd2h,00eeeh,00e18h,00d4dh,00c8eh,00bdah,00b2fh	; 7204
	defw 00a8fh,009f7h,00968h,008e1h,00861h,007e9h,00777h	; 7212

; ======================================================================
; CODIGO 0x7220..0x72a7  (135 bytes)
; ======================================================================


escribe_tono:		; El tono HL en la voz C, o callada
	ld a,h			;7220
	or l			;7221
	jr z,cierra_voz		;7222   ; cierra_voz: El 0
	call pon_tono		;7224   ; pon_tono: Los dos registros
	call abre_voz		;7227   ; abre_voz: Su bit del mezclador
	ret			;722a
pon_tono:		; Los dos registros
	push af			;722b
	push de			;722c
	ld a,c			;722d
	add a,a			;722e
	ld e,l			;722f
	call 00093h		;7230   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc a			;7233
	ld e,h			;7234
	call 00093h		;7235   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;7238
	pop af			;7239
	ret			;723a
abre_voz:		; Su bit del mezclador
	push af			;723b
	push de			;723c
	call bit_de_voz		;723d   ; bit_de_voz: E = 1 << C
	ld a,e			;7240
	cpl			;7241
	ld e,a			;7242
	ld a,007h		;7243
	call 00096h		;7245   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	and e			;7248
	ld e,a			;7249
	ld a,007h		;724a
	call 00093h		;724c   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;724f
	pop af			;7250
	ret			;7251
cierra_voz:		; El 0: silencio
	push af			;7252
	push de			;7253
	call bit_de_voz		;7254   ; bit_de_voz: E = 1 << C
	ld a,007h		;7257
	call 00096h		;7259   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	or e			;725c
	ld e,a			;725d
	ld a,007h		;725e
	call 00093h		;7260   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;7263
	pop af			;7264
	ret			;7265
bit_de_voz:		; E = 1 << C
	ld a,c			;7266
	ld e,001h		;7267
	or a			;7269
	ret z			;726a   ; 0: nada que hacer
L_726B:
	rlc e		;726b
	dec a			;726d
	jr nz,L_726B		;726e
	ret			;7270
pon_volumen:		; El de la envolvente, o el del fundido
	push de			;7271
	ld e,a			;7272
	ld a,(0c399h)		;7273   ; 0xC399 volumen del final de la portada
	or a			;7276
	jr z,L_727A		;7277
	ld e,a			;7279
L_727A:
	ld a,c			;727a
	or 008h		;727b   ; 8 + voz: el registro del volumen
	call 00093h		;727d   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;7280
	ret			;7281

; ----------------------------------------------------------------------
; --- Los efectos: cada uno, tres fichas (una por canal) ---
; ----------------------------------------------------------------------
suena_sonar:		; Bajo tierra y parado, cada 256 cuadros
	push ix		;7282   ; guarda los registros
	push hl			;7284
	push de			;7285
	push bc			;7286
	push af			;7287
	ld a,(0c2eah)		;7288   ; 0xC2EA reloj: sube cada 4 cuadros
	or a			;728b
	jr nz,L_72A0		;728c   ; no toca
	ld de,072a7h		;728e   ; el efecto de 0x72A7
	call efecto_a		;7291   ; efecto_a: El efecto de DE en el canal A
	ld de,072d3h		;7294   ; el efecto de 0x72D3
	call efecto_b		;7297   ; efecto_b: En el canal B
	ld de,072ffh		;729a   ; el efecto de 0x72FF
	call efecto_c		;729d   ; efecto_c: En el canal C
L_72A0:
	pop af			;72a0   ; los registros de antes
	pop bc			;72a1
	pop de			;72a2
	pop hl			;72a3
	pop ix		;72a4
	ret			;72a6

; ----------------------------------------------------------------------
; DATOS e_sonar_a: Sonar, canal A
;   0x72a7..0x72d3  (44 bytes)
DATA_e_sonar_a:
	defb 007h,0b1h,072h,000h,064h,001h,000h,008h,00ch,0ffh,008h,00ah,019h,008h,009h,019h	; 72a7  ..r.d...........
	defb 008h,008h,019h,008h,007h,019h,008h,006h,019h,008h,005h,01eh,008h,004h,01eh,008h	; 72b7  ................
	defb 003h,01eh,008h,002h,01eh,008h,001h,01eh,008h,000h,03ch,0ffh	; 72c7  ..........<.

; ----------------------------------------------------------------------
; DATOS e_sonar_b: Sonar, canal B
;   0x72d3..0x72ff  (44 bytes)
DATA_e_sonar_b:
	defb 007h,0ddh,072h,002h,0c9h,003h,000h,009h,00ch,0ffh,009h,00ah,019h,009h,009h,019h	; 72d3  ..r.............
	defb 009h,008h,019h,009h,007h,019h,009h,006h,019h,009h,005h,01eh,009h,004h,01eh,009h	; 72e3  ................
	defb 003h,01eh,009h,002h,01eh,009h,001h,01eh,009h,000h,03ch,0ffh	; 72f3  ..........<.

; ----------------------------------------------------------------------
; DATOS e_sonar_c: Sonar, canal C
;   0x72ff..0x732b  (44 bytes)
DATA_e_sonar_c:
	defb 007h,009h,073h,004h,064h,005h,000h,00ah,00ch,0ffh,00ah,00ah,019h,00ah,009h,019h	; 72ff  ..s.d...........
	defb 00ah,008h,019h,00ah,007h,019h,00ah,006h,019h,00ah,005h,01eh,00ah,004h,01eh,00ah	; 730f  ................
	defb 003h,01eh,00ah,002h,01eh,00ah,001h,01eh,00ah,000h,03ch,0ffh	; 731f  ..........<.

; ======================================================================
; CODIGO 0x732b..0x7354  (41 bytes)
; ======================================================================


suena_letra:		; El golpe de cada letra; ni el espacio, ni el salto, ni las marcas
	push ix		;732b   ; guarda los registros
	push hl			;732d
	push de			;732e
	push bc			;732f
	push af			;7330
	ld a,(0c30fh)		;7331   ; 0xC30F letra que se pinta
	or a			;7334
	jr z,L_734D		;7335
	cp 020h		;7337   ; el espacio
	jr z,L_734D		;7339
	cp 00dh		;733b   ; RETURN o boton
	jr z,L_734D		;733d
	cp 0deh		;733f   ; la marca sonora
	jr z,L_734D		;7341
	cp 0dfh		;7343   ; la semisonora
	jr z,L_734D		;7345
L_7347:
	ld de,07354h		;7347   ; el efecto de 0x7354
	call efecto_c		;734a   ; efecto_c: En el canal C
L_734D:
	pop af			;734d   ; los registros de antes
	pop bc			;734e
	pop de			;734f
	pop hl			;7350
	pop ix		;7351
	ret			;7353

; ----------------------------------------------------------------------
; DATOS e_letra: Golpe de letra, canal C
;   0x7354..0x7371  (29 bytes)
DATA_e_letra:
	defb 003h,05eh,073h,004h,064h,005h,000h,00ah,00fh,0ffh,00ah,00fh,001h,00ah,00ch,001h	; 7354  .^s.d...........
	defb 00ah,009h,001h,00ah,006h,001h,00ah,003h,001h,00ah,000h,001h,0ffh	; 7364  .............

; ======================================================================
; CODIGO 0x7371..0x73a9  (56 bytes)
; ======================================================================


suena_panel:		; Segun 0xC2EC: 1 el zumbido, 0 lo calla
	push ix		;7371   ; guarda los registros
	push hl			;7373
	push de			;7374
	push bc			;7375
	push af			;7376
	ld a,(0c2ech)		;7377   ; 0xC2EC sonido del panel: 0 y 1 suenan
	or a			;737a
	jr z,$-52		;737b   ; sale por el final de la rutina de antes
	cp 001h		;737d   ; 1: el zumbido
	jr nz,L_739A		;737f
	ld de,073a9h		;7381   ; el efecto de 0x73A9
	call efecto_a		;7384   ; efecto_a: El efecto de DE en el canal A
	ld de,073b7h		;7387   ; el efecto de 0x73B7
	call efecto_b		;738a   ; efecto_b: En el canal B
	ld de,073c5h		;738d   ; el efecto de 0x73C5
	call efecto_c		;7390   ; efecto_c: En el canal C
	pop af			;7393   ; los registros de antes
	pop bc			;7394
	pop de			;7395
	pop hl			;7396
	pop ix		;7397
	ret			;7399
L_739A:
	ld hl,07830h		;739a   ; la lista de 0x7830
	di			;739d
	call registros_psg		;739e   ; registros_psg: Parejas registro, valor
	ei			;73a1
	pop af			;73a2   ; los registros de antes
	pop bc			;73a3
	pop de			;73a4
	pop hl			;73a5
	pop ix		;73a6
	ret			;73a8

; ----------------------------------------------------------------------
; DATOS e_panel_a: Zumbido del panel, canal A
;   0x73a9..0x73b7  (14 bytes)
DATA_e_panel_a:
	defb 001h,0b3h,073h,000h,0aah,001h,000h,008h,00fh,0ffh,008h,00fh,001h,0ffh	; 73a9  ..s...........

; ----------------------------------------------------------------------
; DATOS e_panel_b: Canal B
;   0x73b7..0x73c5  (14 bytes)
DATA_e_panel_b:
	defb 001h,0c1h,073h,002h,004h,003h,002h,009h,00fh,0ffh,009h,00fh,001h,0ffh	; 73b7  ..s...........

; ----------------------------------------------------------------------
; DATOS e_panel_c: Canal C
;   0x73c5..0x73d3  (14 bytes)
DATA_e_panel_c:
	defb 001h,0cfh,073h,004h,064h,005h,000h,00ah,00fh,0ffh,00ah,00fh,001h,0ffh	; 73c5  ..s.d.........

; ======================================================================
; CODIGO 0x73d3..0x7432  (95 bytes)
; ======================================================================


suena_motor:		; Los tres canales, en bucle; el tono del C lo lleva b00:7400
	push ix		;73d3   ; guarda los registros
	push hl			;73d5
	push de			;73d6
	push bc			;73d7
	push af			;73d8
	ld de,07432h		;73d9   ; el efecto de 0x7432
	call efecto_a		;73dc   ; efecto_a: El efecto de DE en el canal A
	ld de,07440h		;73df   ; el efecto de 0x7440
	call efecto_b		;73e2   ; efecto_b: En el canal B
	ld de,0744eh		;73e5   ; el efecto de 0x744E
	ld b,0dbh		;73e8   ; el C, con ruido
	call efecto_en_c		;73ea   ; efecto_en_c: Con otra mascara
	ld hl,008f3h		;73ed   ; el tono de salida
	ld (0c3e2h),hl		;73f0   ; 0xC3E2 tono del motor
	ld hl,00001h		;73f3   ; y el paso
	ld (0c3e4h),hl		;73f6   ; 0xC3E4 cuanto cambia el tono del motor
	pop af			;73f9   ; los registros de antes
	pop bc			;73fa
	pop de			;73fb
	pop hl			;73fc
	pop ix		;73fd
	ret			;73ff
tono_motor:		; Lo pasa a los registros 4 y 5
	push ix		;7400   ; guarda los registros
	push hl			;7402
	push de			;7403
	push bc			;7404
	push af			;7405
	ld hl,018fbh		;7406   ; el tono es 0x18FB menos esto, entre 8
	ld de,(0c3e2h)		;7409   ; 0xC3E2 tono del motor
	or a			;740d   ; sin acarreo
	sbc hl,de		;740e
	ld a,l			;7410
	srl h		;7411   ; entre 8
	rra			;7413
	srl h		;7414
	rra			;7416
	srl h		;7417
	rra			;7419
	ld l,a			;741a
	ld a,004h		;741b   ; el tono del canal C, byte bajo
	ld e,l			;741d
	call 00093h		;741e   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,005h		;7421
	ld e,h			;7423
	inc e			;7424
	call 00093h		;7425   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop af			;7428   ; los registros de antes
	pop bc			;7429
	pop de			;742a
	pop hl			;742b
	pop ix		;742c
	ret			;742e
calla_motor:		; A b00:77F5
	jp calla		;742f   ; calla: Todo, menos los pasos si se esta leyendo el accidente

; ----------------------------------------------------------------------
; DATOS e_motor_a: Motor, canal A
;   0x7432..0x7440  (14 bytes)
DATA_e_motor_a:
	defb 004h,03ch,074h,000h,017h,001h,002h,008h,00fh,0ffh,008h,00ah,004h,0feh	; 7432  .<t...........

; ----------------------------------------------------------------------
; DATOS e_motor_b: Canal B
;   0x7440..0x744e  (14 bytes)
DATA_e_motor_b:
	defb 004h,04ah,074h,002h,019h,003h,006h,009h,00ch,0ffh,009h,00ch,004h,0feh	; 7440  .Jt...........

; ----------------------------------------------------------------------
; DATOS e_motor_c: Canal C
;   0x744e..0x745e  (16 bytes)
DATA_e_motor_c:
	defb 004h,05ah,074h,004h,000h,005h,000h,006h,000h,00ah,00fh,0ffh,00ah,00fh,004h,0feh	; 744e  .Zt.............

; ======================================================================
; CODIGO 0x745e..0x7471  (19 bytes)
; ======================================================================


suena_aviso:		; Al encenderse el boton 5
	push ix		;745e   ; guarda los registros
	push hl			;7460
	push de			;7461
	push bc			;7462
	push af			;7463
	ld de,07471h		;7464   ; el efecto de 0x7471
	call efecto_b		;7467   ; efecto_b: En el canal B
	pop af			;746a   ; los registros de antes
	pop bc			;746b
	pop de			;746c
	pop hl			;746d
	pop ix		;746e
	ret			;7470

; ----------------------------------------------------------------------
; DATOS e_aviso: Aviso, canal B
;   0x7471..0x74ac  (59 bytes)
DATA_e_aviso:
	defb 003h,07bh,074h,002h,0ffh,003h,000h,009h,00fh,0ffh,009h,00fh,004h,009h,00eh,004h	; 7471  .{t.............
	defb 009h,00dh,004h,009h,00ch,004h,009h,00bh,004h,009h,00ah,004h,009h,009h,004h,009h	; 7481  ................
	defb 008h,004h,009h,007h,004h,009h,006h,004h,009h,005h,004h,009h,004h,004h,009h,003h	; 7491  ................
	defb 004h,009h,002h,004h,009h,001h,004h,009h,000h,001h,0ffh	; 74a1  ...........

; ======================================================================
; CODIGO 0x74ac..0x74cb  (31 bytes)
; ======================================================================


suena_disparo:		; El laser de la prueba
	push ix		;74ac   ; guarda los registros
	push hl			;74ae
	push de			;74af
	push bc			;74b0
	push af			;74b1
	ld de,074cbh		;74b2   ; el efecto de 0x74CB
	call efecto_a		;74b5   ; efecto_a: El efecto de DE en el canal A
	ld de,074f4h		;74b8   ; el efecto de 0x74F4
	call efecto_b		;74bb   ; efecto_b: En el canal B
	ld de,0751dh		;74be   ; el efecto de 0x751D
	call efecto_c		;74c1   ; efecto_c: En el canal C
	pop af			;74c4   ; los registros de antes
	pop bc			;74c5
	pop de			;74c6
	pop hl			;74c7
	pop ix		;74c8
	ret			;74ca

; ----------------------------------------------------------------------
; DATOS e_disparo_a: Disparo, canal A
;   0x74cb..0x74f4  (41 bytes)
DATA_e_disparo_a:
	defb 000h,0d5h,074h,000h,07bh,001h,000h,008h,000h,0ffh,008h,006h,004h,008h,008h,004h	; 74cb  ..t.{...........
	defb 008h,009h,004h,008h,00ah,004h,008h,00bh,004h,008h,00ch,004h,008h,00dh,004h,008h	; 74db  ................
	defb 00eh,004h,008h,00fh,004h,008h,000h,001h,0ffh	; 74eb  .........

; ----------------------------------------------------------------------
; DATOS e_disparo_b: Canal B
;   0x74f4..0x751d  (41 bytes)
DATA_e_disparo_b:
	defb 000h,0feh,074h,002h,029h,003h,000h,009h,000h,0ffh,009h,006h,004h,009h,008h,004h	; 74f4  ..t.)...........
	defb 009h,009h,004h,009h,00ah,004h,009h,00bh,004h,009h,00ch,004h,009h,00dh,004h,009h	; 7504  ................
	defb 00eh,004h,009h,00fh,004h,009h,000h,001h,0ffh	; 7514  .........

; ----------------------------------------------------------------------
; DATOS e_disparo_c: Canal C
;   0x751d..0x7546  (41 bytes)
DATA_e_disparo_c:
	defb 000h,027h,075h,004h,020h,005h,000h,00ah,000h,0ffh,00ah,006h,004h,00ah,008h,004h	; 751d  .'u. ...........
	defb 00ah,009h,004h,00ah,00ah,004h,00ah,00bh,004h,00ah,00ch,004h,00ah,00dh,004h,00ah	; 752d  ................
	defb 00eh,004h,00ah,00fh,004h,00ah,000h,001h,0ffh	; 753d  .........

; ======================================================================
; CODIGO 0x7546..0x756e  (40 bytes)
; ======================================================================


suena_destapa:		; Al empezar a destaparse la ventana del ascensor
	push af			;7546
	ld a,(0c324h)		;7547   ; 0xC324 columnas de la ventana que tapa el borde
	cp 009h		;754a   ; el primer paso de los ultimos
	jr nz,L_756C		;754c
	push ix		;754e   ; guarda los registros
	push hl			;7550
	push de			;7551
	push bc			;7552
	push af			;7553
	ld de,0756eh		;7554   ; el efecto de 0x756E
	call efecto_a		;7557   ; efecto_a: El efecto de DE en el canal A
	ld de,075a9h		;755a   ; el efecto de 0x75A9
	call efecto_b		;755d   ; efecto_b: En el canal B
	ld de,075e4h		;7560   ; el efecto de 0x75E4
	call efecto_c		;7563   ; efecto_c: En el canal C
	pop af			;7566   ; los registros de antes
	pop bc			;7567
	pop de			;7568
	pop hl			;7569
	pop ix		;756a
L_756C:
	pop af			;756c
	ret			;756d

; ----------------------------------------------------------------------
; DATOS e_ascensor_a: Ascensor, canal A
;   0x756e..0x75a9  (59 bytes)
DATA_e_ascensor_a:
	defb 005h,078h,075h,000h,0fah,001h,003h,008h,00fh,0ffh,008h,00fh,006h,008h,00eh,006h	; 756e  .xu.............
	defb 008h,00dh,006h,008h,00ch,006h,008h,00bh,006h,008h,00ah,006h,008h,009h,006h,008h	; 757e  ................
	defb 008h,006h,008h,007h,006h,008h,006h,006h,008h,005h,006h,008h,004h,006h,008h,003h	; 758e  ................
	defb 006h,008h,002h,006h,008h,001h,006h,008h,000h,001h,0ffh	; 759e  ...........

; ----------------------------------------------------------------------
; DATOS e_ascensor_b: Canal B
;   0x75a9..0x75e4  (59 bytes)
DATA_e_ascensor_b:
	defb 005h,0b3h,075h,002h,0fch,003h,001h,009h,00fh,0ffh,009h,00fh,006h,009h,00eh,006h	; 75a9  ..u.............
	defb 009h,00dh,006h,009h,00ch,006h,009h,00bh,006h,009h,00ah,006h,009h,009h,006h,009h	; 75b9  ................
	defb 008h,006h,009h,007h,006h,009h,006h,006h,009h,005h,006h,009h,004h,006h,009h,003h	; 75c9  ................
	defb 006h,009h,002h,006h,009h,001h,006h,009h,000h,001h,0ffh	; 75d9  ...........

; ----------------------------------------------------------------------
; DATOS e_ascensor_c: Canal C
;   0x75e4..0x761f  (59 bytes)
DATA_e_ascensor_c:
	defb 005h,0eeh,075h,004h,0ffh,005h,001h,00ah,00fh,0ffh,00ah,00fh,006h,00ah,00eh,006h	; 75e4  ..u.............
	defb 00ah,00dh,006h,00ah,00ch,006h,00ah,00bh,006h,00ah,00ah,006h,00ah,009h,006h,00ah	; 75f4  ................
	defb 008h,006h,00ah,007h,006h,00ah,006h,006h,00ah,005h,006h,00ah,004h,006h,00ah,003h	; 7604  ................
	defb 006h,00ah,002h,006h,00ah,001h,006h,00ah,000h,001h,0ffh	; 7614  ...........

; ======================================================================
; CODIGO 0x761f..0x7673  (84 bytes)
; ======================================================================


suena_tapa:		; Al empezar a taparse: el mismo sonido
	push af			;761f
	ld a,(0c324h)		;7620   ; 0xC324 columnas de la ventana que tapa el borde
	cp 001h		;7623   ; el primero de todos
	jr nz,L_7645		;7625
	push ix		;7627   ; guarda los registros
	push hl			;7629
	push de			;762a
	push bc			;762b
	push af			;762c
	ld de,0756eh		;762d   ; el efecto de 0x756E
	call efecto_a		;7630   ; efecto_a: El efecto de DE en el canal A
	ld de,075a9h		;7633   ; el efecto de 0x75A9
	call efecto_b		;7636   ; efecto_b: En el canal B
	ld de,075e4h		;7639   ; el efecto de 0x75E4
	call efecto_c		;763c   ; efecto_c: En el canal C
	pop af			;763f   ; los registros de antes
	pop bc			;7640
	pop de			;7641
	pop hl			;7642
	pop ix		;7643
L_7645:
	pop af			;7645
	ret			;7646
suena_entrega:		; En los pasos 16 y 22 de la entrega
	push af			;7647
	ld a,(0c2f9h)		;7648   ; 0xC2F9 paso de la entrega
	cp 010h		;764b   ; sale el maletin
	jr z,L_7653		;764d
	cp 016h		;764f   ; y se lo queda
	jr nz,L_7671		;7651
L_7653:
	push ix		;7653   ; guarda los registros
	push hl			;7655
	push de			;7656
	push bc			;7657
	push af			;7658
	ld de,07673h		;7659   ; el efecto de 0x7673
	call efecto_a		;765c   ; efecto_a: El efecto de DE en el canal A
	ld de,07696h		;765f   ; el efecto de 0x7696
	call efecto_b		;7662   ; efecto_b: En el canal B
	ld de,076b9h		;7665   ; el efecto de 0x76B9
	call efecto_c		;7668   ; efecto_c: En el canal C
	pop af			;766b   ; los registros de antes
	pop bc			;766c
	pop de			;766d
	pop hl			;766e
	pop ix		;766f
L_7671:
	pop af			;7671
	ret			;7672

; ----------------------------------------------------------------------
; DATOS e_entrega_a: Entrega, canal A
;   0x7673..0x7696  (35 bytes)
DATA_e_entrega_a:
	defb 002h,07dh,076h,000h,072h,001h,000h,008h,00fh,0ffh,008h,00fh,003h,008h,00eh,003h	; 7673  .}v.r...........
	defb 008h,00ch,003h,008h,00ah,003h,008h,008h,003h,008h,004h,003h,008h,002h,003h,008h	; 7683  ................
	defb 000h,001h,0ffh	; 7693

; ----------------------------------------------------------------------
; DATOS e_entrega_b: Canal B
;   0x7696..0x76b9  (35 bytes)
DATA_e_entrega_b:
	defb 002h,0a0h,076h,002h,01ch,003h,000h,009h,00fh,0ffh,009h,00fh,003h,009h,00eh,003h	; 7696  ..v.............
	defb 009h,00ch,003h,009h,00ah,003h,009h,008h,003h,009h,004h,003h,009h,002h,003h,009h	; 76a6  ................
	defb 000h,001h,0ffh	; 76b6

; ----------------------------------------------------------------------
; DATOS e_entrega_c: Canal C
;   0x76b9..0x76dc  (35 bytes)
DATA_e_entrega_c:
	defb 002h,0c3h,076h,004h,070h,005h,000h,00ah,00fh,0ffh,00ah,00fh,003h,00ah,00eh,003h	; 76b9  ..v.p...........
	defb 00ah,00ch,003h,00ah,00ah,003h,00ah,008h,003h,00ah,004h,003h,00ah,002h,003h,00ah	; 76c9  ................
	defb 000h,001h,0ffh	; 76d9

; ======================================================================
; CODIGO 0x76dc..0x76f1  (21 bytes)
; ======================================================================


suena_paso:		; Un paso del espia
	push ix		;76dc   ; guarda los registros
	push hl			;76de
	push de			;76df
	push bc			;76e0
	push af			;76e1
	ld de,076f1h		;76e2   ; el efecto de 0x76F1
	ld b,0f7h		;76e5   ; solo ruido
	call efecto_en_a		;76e7   ; efecto_en_a: Lo mismo, con otra mascara
	pop af			;76ea   ; los registros de antes
	pop bc			;76eb
	pop de			;76ec
	pop hl			;76ed
	pop ix		;76ee
	ret			;76f0

; ----------------------------------------------------------------------
; DATOS e_paso: Paso, canal A, solo ruido
;   0x76f1..0x7707  (22 bytes)
DATA_e_paso:
	defb 006h,0f7h,076h,006h,00dh,0ffh,008h,00fh,001h,008h,00bh,001h,008h,007h,001h,008h	; 76f1  ..v.............
	defb 003h,001h,008h,000h,001h,0ffh	; 7701

; ======================================================================
; CODIGO 0x7707..0x7726  (31 bytes)
; ======================================================================


suena_alarma:		; La del accidente, en bucle
	push ix		;7707   ; guarda los registros
	push hl			;7709
	push de			;770a
	push bc			;770b
	push af			;770c
	ld de,07726h		;770d   ; el efecto de 0x7726
	call efecto_a		;7710   ; efecto_a: El efecto de DE en el canal A
	ld de,0775eh		;7713   ; el efecto de 0x775E
	call efecto_b		;7716   ; efecto_b: En el canal B
	ld de,07796h		;7719   ; el efecto de 0x7796
	call efecto_c		;771c   ; efecto_c: En el canal C
	pop af			;771f   ; los registros de antes
	pop bc			;7720
	pop de			;7721
	pop hl			;7722
	pop ix		;7723
	ret			;7725

; ----------------------------------------------------------------------
; DATOS e_alarma_a: Alarma, canal A
;   0x7726..0x775e  (56 bytes)
DATA_e_alarma_a:
	defb 006h,030h,077h,000h,053h,001h,000h,008h,000h,0ffh,008h,001h,001h,008h,002h,002h	; 7726  .0w.S...........
	defb 008h,003h,001h,008h,004h,002h,008h,005h,001h,008h,006h,002h,008h,007h,001h,008h	; 7736  ................
	defb 008h,002h,008h,009h,001h,008h,00ah,002h,008h,00bh,001h,008h,00ch,002h,008h,00dh	; 7746  ................
	defb 001h,008h,00eh,002h,008h,00fh,00ah,0feh	; 7756  ........

; ----------------------------------------------------------------------
; DATOS e_alarma_b: Canal B
;   0x775e..0x7796  (56 bytes)
DATA_e_alarma_b:
	defb 006h,068h,077h,002h,0a1h,003h,002h,009h,000h,0ffh,009h,001h,001h,009h,002h,002h	; 775e  .hw.............
	defb 009h,003h,001h,009h,004h,002h,009h,005h,001h,009h,006h,002h,009h,007h,001h,009h	; 776e  ................
	defb 008h,002h,009h,009h,001h,009h,00ah,002h,009h,00bh,001h,009h,00ch,002h,009h,00dh	; 777e  ................
	defb 001h,009h,00eh,002h,009h,00fh,00ah,0feh	; 778e  ........

; ----------------------------------------------------------------------
; DATOS e_alarma_c: Canal C
;   0x7796..0x77ce  (56 bytes)
DATA_e_alarma_c:
	defb 006h,0a0h,077h,004h,040h,005h,005h,00ah,000h,0ffh,00ah,001h,001h,00ah,002h,002h	; 7796  ..w.@...........
	defb 00ah,003h,001h,00ah,004h,002h,00ah,005h,001h,00ah,006h,002h,00ah,007h,001h,00ah	; 77a6  ................
	defb 008h,002h,00ah,009h,001h,00ah,00ah,002h,00ah,00bh,001h,00ah,00ch,002h,00ah,00dh	; 77b6  ................
	defb 001h,00ah,00eh,002h,00ah,00fh,00ah,0feh	; 77c6  ........

; ======================================================================
; CODIGO 0x77ce..0x7830  (98 bytes)
; ======================================================================


ruido_basura:		; Un pitido al azar en el canal A
	push af			;77ce
	push de			;77cf
	call 082eeh		;77d0   ; b01 azar: Un numero al azar en L
	and 00fh		;77d3
	add a,028h		;77d5   ; 0x28 a 0x37
	ld e,a			;77d7
	ld a,000h		;77d8
	call 00093h		;77da   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld e,000h		;77dd
	ld a,001h		;77df
	call 00093h		;77e1   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld e,00fh		;77e4   ; a tope
	ld a,008h		;77e6
	call 00093h		;77e8   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld e,03eh		;77eb   ; solo el tono de A
	ld a,007h		;77ed
	call 00093h		;77ef   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;77f2
	pop af			;77f3
	ret			;77f4
calla:		; Todo, menos los pasos si se esta leyendo el accidente
	push ix		;77f5   ; guarda los registros
	push hl			;77f7
	push de			;77f8
	push bc			;77f9
	push af			;77fa
	ld a,(0c307h)		;77fb   ; 0xC307 texto o paso en curso
	cp 011h		;77fe   ; "accidente"
	jr nz,L_7815		;7800
	ld a,(0c4b2h)		;7802   ; 0xC4B2 ficha 6 del canal A: los pasos
	or a			;7805
	jr z,L_7815		;7806
	ld a,00ah		;7808   ; el volumen del C a cero
	ld e,000h		;780a
	call 00093h		;780c   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	xor a			;780f
	ld (0c55ch),a		;7810   ; 0xC55C ficha 3 del canal C
	jr L_7829		;7813
L_7815:
	ld hl,0c476h		;7815   ; 0xC476 efectos del canal A (10 fichas)
	ld bc,00135h		;7818
L_781B:
	ld (hl),000h		;781b
	inc hl			;781d
	dec bc			;781e
	ld a,b			;781f
	or c			;7820   ; quedan?
	jr nz,L_781B		;7821
	ld hl,07830h		;7823   ; la lista de 0x7830
	call registros_psg		;7826   ; registros_psg: Parejas registro, valor
L_7829:
	pop af			;7829   ; los registros de antes
	pop bc			;782a
	pop de			;782b
	pop hl			;782c
	pop ix		;782d
	ret			;782f

; ----------------------------------------------------------------------
; DATOS r_callado: Mezclador y volumenes a cero
;   0x7830..0x7839  (9 bytes)
DATA_r_callado:
	defb 007h,0bfh,008h,000h,009h,000h,00ah,000h,0ffh	; 7830  .........

; ======================================================================
; CODIGO 0x7839..0x7881  (72 bytes)
; ======================================================================


registros_psg:		; Parejas registro, valor
	ld a,(hl)			;7839
	cp 0ffh		;783a
	ret z			;783c
	inc hl			;783d
	ld e,(hl)			;783e
	inc hl			;783f
	call 00093h		;7840   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	jr registros_psg		;7843   ; registros_psg: Parejas registro, valor
efecto_a:		; El efecto de DE en el canal A
	ld b,0feh		;7845   ; tono del canal A
efecto_en_a:		; Lo mismo, con otra mascara (B)
	ld hl,0c476h		;7847   ; 0xC476 efectos del canal A (10 fichas)
	jr pon_efecto		;784a   ; pon_efecto: Llena la ficha
efecto_b:		; En el canal B
	ld b,0fdh		;784c   ; tono del canal B
	ld hl,0c4dah		;784e   ; 0xC4DA efectos del canal B (10 fichas)
	jr pon_efecto		;7851   ; pon_efecto: Llena la ficha
efecto_c:		; En el canal C
	ld b,0fbh		;7853   ; tono del canal C
efecto_en_c:		; Con otra mascara
	ld hl,0c53eh		;7855   ; 0xC53E efectos del canal C (10 fichas)
pon_efecto:		; Llena la ficha: numero, principio y registros de arranque
	ld a,(de)			;7858
	inc de			;7859
	ld c,a			;785a   ; numero x 10
	add a,a			;785b
	add a,a			;785c
	add a,c			;785d
	add a,a			;785e
	add a,l			;785f   ; HL + A
	ld l,a			;7860
	jr nc,L_7864		;7861
	inc h			;7863   ; con su acarreo
L_7864:
	ld (hl),002h		;7864   ; 2: recien puesta
	inc hl			;7866
	ld (hl),b			;7867   ; la mascara
	inc hl			;7868
	ld a,(de)			;7869
	ld c,a			;786a
	inc de			;786b
	ld a,(de)			;786c
	ld b,a			;786d
	inc de			;786e
	ld (hl),c			;786f   ; por donde va
	inc hl			;7870
	ld (hl),b			;7871
	inc hl			;7872
	ld (hl),c			;7873   ; y a donde vuelve
	inc hl			;7874
	ld (hl),b			;7875
	inc hl			;7876
	inc bc			;7877
	inc bc			;7878
	ld a,(bc)			;7879   ; lo que dura el primer paso
	dec a			;787a
	ld (hl),a			;787b
	inc hl			;787c
	ld (hl),e			;787d   ; los registros de arranque
	inc hl			;787e
	ld (hl),d			;787f
	ret			;7880

; ----------------------------------------------------------------------
; DATOS ceros: Relleno
;   0x7881..0x8000  (1919 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7881  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7891  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7901  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7911  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7921  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7931  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7941  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7951  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7961  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7971  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7981  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7991  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a61  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7aa1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ab1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ac1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ad1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ae1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7af1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b61  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ba1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bb1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7be1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bf1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c61  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ca1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cb1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ce1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cf1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d61  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7da1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7db1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7de1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7df1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e61  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ea1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7eb1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ec1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ed1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ee1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ef1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f61  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fa1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fb1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fe1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ff1  ...............
