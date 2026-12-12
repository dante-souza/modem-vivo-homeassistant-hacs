# Modem Vivo - Conda + uv
.DEFAULT_GOAL := help

CONDA ?= conda
ENV ?= modem-vivo
IP ?= 192.168.15.1
USUARIO ?= admin

RUN = $(CONDA) run --no-capture-output --name "$(ENV)"

.PHONY: help setup env install doctor check probe version

help:
	@echo Modem Vivo - comandos operacionais
	@echo "  make setup    Cria/atualiza ambiente Conda e instala dependencias via uv"
	@echo "  make env      Cria/atualiza ambiente Conda"
	@echo "  make install  Instala requirements.txt via uv no ambiente Conda"
	@echo "  make doctor   Exibe versoes e interpretador efetivo"
	@echo "  make check    Valida sintaxe Python e dependencias"
	@echo "  make probe    Executa sonda GPON interativa"
	@echo "  make version  Exibe branch e commit atual"
	@echo "  Variaveis: ENV=$(ENV) IP=$(IP) USUARIO=$(USUARIO)"

setup: env
	$(MAKE) install

env:
	$(CONDA) env update --name "$(ENV)" --file environment.yml

install:
	$(RUN) python -c "import sys, subprocess; subprocess.check_call(['uv', 'pip', 'install', '--python', sys.executable, '-r', 'requirements.txt'])"

doctor:
	$(CONDA) --version
	$(RUN) python --version
	$(RUN) uv --version
	$(RUN) python -c "import sys, requests; print('Python:', sys.executable); print('Prefix:', sys.prefix); print('requests:', requests.__version__)"

check:
	$(RUN) python -m compileall -q modem_vivo custom_components/modem_vivo probe_gpon.py
	$(RUN) python -c "import sys, subprocess; subprocess.check_call(['uv', 'pip', 'check', '--python', sys.executable])"

probe:
	$(RUN) python probe_gpon.py --ip "$(IP)" --usuario "$(USUARIO)"

version:
	git status -sb
	git log -1 --oneline
