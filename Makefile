# Modem Vivo - Conda + uv
.DEFAULT_GOAL := help

CONDA ?= conda
IP ?= 192.168.15.1
USUARIO ?= admin

.PHONY: help setup env check-env install doctor check probe version

help:
	@echo Modem Vivo - comandos operacionais
	@echo "  make env        Cria/atualiza ambiente Conda, se necessario"
	@echo "  make setup      Instala dependencias no ambiente ativo"
	@echo "  make check-env  Recusa Python bare e Conda base"
	@echo "  make install    Instala requirements.txt via uv"
	@echo "  make doctor     Exibe versoes"
	@echo "  make check      Valida sintaxe Python e dependencias"
	@echo "  make probe      Executa sonda GPON interativa"
	@echo "  make version    Exibe branch e commit atual"

env:
	$(CONDA) env update --file environment.yml

setup: install

check-env:
ifeq ($(strip $(CONDA_PREFIX)),)
	$(error Nenhum ambiente Conda ativo. Execute conda activate)
endif
ifeq ($(strip $(CONDA_DEFAULT_ENV)),base)
	$(error Ambiente base nao permitido. Ative o ambiente do projeto)
endif
	@echo "Ambiente Conda OK: $(CONDA_DEFAULT_ENV)"

install: check-env
	uv pip install -r requirements.txt

doctor: check-env
	$(CONDA) --version
	python --version
	uv --version
	uv pip show requests

check: check-env
	python -m compileall -q modem_vivo custom_components/modem_vivo probe_gpon.py
	uv pip check

probe: check-env
	python probe_gpon.py --ip "$(IP)" --usuario "$(USUARIO)"

version:
	git status -sb
	git log -1 --oneline
