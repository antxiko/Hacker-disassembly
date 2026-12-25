# Hacker (Activision / Pony Canyon, MSX2) - desensamblado
#
# El orden de las cosas: trazar el flujo -> generar el listado -> comprobar que vuelve a dar la ROM byte a byte ->
# las comprobaciones que el reensamblado NO cubre.
#
# MegaROM ASCII de 16 KB, 128 KB, 8 bancos. Cada banco es un modulo (b00..b07) con el org de la ventana en la que corre
# o se lee (tools/cartucho.py), su trazado, sus notas y su listado.
#
# La ROM no se distribuye. Hace falta en la raiz como hacker.rom, y `make comprueba` verifica el sha256.

ROM      = hacker.rom
SHA      = cc4f1938d56528928ff46e1365aea43d7d6dcfc02c1e64763693a59c9569f00a
SRC      = src
WORK     := work
TITULO   = Hacker - Activision / Pony Canyon - MSX2 - MegaROM de 128 KB (ASCII 16 KB)
BANCOS   = 00 01 02 03 04 05 06 07

all: listado verify sanity test

$(ROM):
	@echo "=================================================================="
	@echo " Falta $(ROM), y este repositorio NO lo distribuye."
	@echo ""
	@echo " Es Hacker (Activision / Pony Canyon) para MSX2, 131072 bytes exactos."
	@echo " Ponlo aqui con ese nombre. Para comprobar que es el mismo:"
	@echo "     sha256sum $(ROM)"
	@echo "     $(SHA)"
	@echo "=================================================================="
	@false

comprueba: $(ROM)
	@echo "$(SHA)  $(ROM)" | sha256sum -c -

$(WORK)/b07.bin: $(ROM)
	@mkdir -p $(WORK)
	python3 -c "d=open('$(ROM)','rb').read(); [open('$(WORK)/b%02X.bin'%b,'wb').write(d[b*0x4000:(b+1)*0x4000]) for b in range(8)]"

# El trazado de los ocho bancos.
trace: $(WORK)/b07.bin
	python3 tools/bancos.py

listado: trace
	@for b in $(BANCOS); do \
	  python3 tools/mkasm.py $(WORK)/b$$b.bin `python3 tools/cartucho.py org $$b` \
	        $(WORK)/b$$b.trace.json $(SRC)/b$$b.notes $(WORK)/msx.sym $(SRC)/hacker_b$$b.asm \
	        "$(TITULO) - banco $$b" || exit 1; \
	done

# Las notas se escriben en src/bNN.mano; esto les suma los comentarios automaticos (tools/anota.py) y deja src/bNN.notes. Detras, `make listado`.
notas: listado
	python3 tools/anota.py --escribe

# La prueba que decide si el desensamblado es fiable: cada banco reensambla a sus 16384 bytes, y los ocho
# dan el fichero entero.
verify: $(WORK)/b07.bin
	@for b in $(BANCOS); do \
	  sh tools/verify_build.sh $(SRC)/hacker_b$$b.asm $(WORK)/b$$b.bin \
	     `python3 tools/cartucho.py org $$b` $(WORK)/b$$b.out.bin || exit 1; \
	done
	@cat $(foreach b,$(BANCOS),$(WORK)/b$(b).out.bin) > $(WORK)/reensamblada.rom
	@echo "$(SHA)  $(WORK)/reensamblada.rom" | sha256sum -c -

# Lo que el reensamblado NO puede cazar: que el trazado se haya quedado viejo frente a lo declarado
# (src/bNN.entries, tools/cartucho.py), y que quede algun byte sin explicar.
sanity: $(WORK)/b07.bin
	@python3 tools/bancos.py > $(WORK)/bancos.txt
	@cat $(WORK)/bancos.txt
	@echo "== ni un byte sin explicar =="
	@python3 tools/presupuesto.py > $(WORK)/presupuesto.txt || (cat $(WORK)/presupuesto.txt; false)
	@tail -1 $(WORK)/presupuesto.txt

densidad:
	@for b in $(BANCOS); do \
	  echo "-- b$$b"; python3 tools/densidad.py $(SRC)/hacker_b$$b.asm | tail -2; \
	done

PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
# Las pruebas rapidas (listado) y las lentas (el cartucho ejecutado; piden gcc, PIL, numpy y las ROM de un MSX2).
test:
	@python3 -m unittest tests.test_listado -v
	@$(PYIMG) -m unittest tests.test_juego -v

# El material de la web, sacado de la ROM, en work/web.
imagenes: $(ROM)
	$(PYIMG) tools/imagenes.py $(WORK)/web

gif: $(ROM)
	$(PYIMG) tools/escenas.py $(WORK)/web

sonidos: $(ROM)
	$(PYIMG) tools/sonidos.py $(WORK)/web

.PHONY: all comprueba trace listado notas verify sanity densidad test imagenes gif sonidos clean

clean:
	rm -f $(WORK)/b*.trace.json $(WORK)/b*.blocks $(WORK)/b*.out.bin $(WORK)/reensamblada.rom

# La web: docs/ con Jekyll.
JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
