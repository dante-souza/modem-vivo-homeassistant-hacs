# Modem Vivo - Conda + uv
.DEFAULT_GOAL := help

CONDA ?= conda
override PROJECT_ENV := modem-vivo
IP ?= 192.168.15.1
USUARIO ?= admin

ifeq ($(OS),Windows_NT)
ENV_PYTHON := $(CONDA_PREFIX)/python.exe
else
ENV_PYTHON := $(CONDA_PREFIX)/bin/python
endif

.PHONY: help setup env check-env install doctor check probe version

help:
	@echo Modem Vivo - comandos operacionais
	@echo "  make setup      Prepara Conda e instala dependencias via uv"
	@echo "  make env        Cria/atualiza ambiente Conda"
	@echo "  make check-env  Valida o ambiente Conda ativo"
	@echo "  make install    Instala requirements.txt via uv"
	@echo "  make doctor     Exibe versoes e interpretador efetivo"
	@echo "  make check      Valida sintaxe Python e dependencias"
	@echo "  make probe      Executa sonda GPON interativa"
	@echo "  make version    Exibe branch e commit atual"
	@echo "  Ambiente: $(PROJECT_ENV) | IP=$(IP) | USUARIO=$(USUARIO)"

setup: env
	$(CONDA) run --no-capture-output --name "$(PROJECT_ENV)" $(MAKE) install
	@echo "Execute conda activate $(PROJECT_ENV) antes dos demais targets."

env:
	$(CONDA) env update --name "$(PROJECT_ENV)" --file environment.yml

check-env:
ifneq ($(CONDA_DEFAULT_ENV),$(PROJECT_ENV))
	$(error Ambiente Conda incorreto. Execute: conda activate $(PROJECT_ENV))
endif
ifeq ($(strip $(CONDA_PREFIX)),)
	$(error CONDA_PREFIX ausente. Execute: conda activate $(PROJECT_ENV))
endif
ifneq ($(strip $(VIRTUAL_ENV)),)
	$(error VIRTUAL_ENV ativo. Desative o venv antes de continuar)
endif
	@echo "Ambiente Conda OK: $(PROJECT_ENV)"
	@echo "Prefixo: $(CONDA_PREFIX)"

install: check-env
	uv pip install --python "$(ENV_PYTHON)" -r requirements.txt

doctor: check-env
	$(CONDA) --version
	"$(ENV_PYTHON)" --version
	uv --version
	uv pip show --python "$(ENV_PYTHON)" requests

check: check-env
	"$(ENV_PYTHON)" -m compileall -q modem_vivo custom_components/modem_vivo probe_gpon.py
	uv pip check --python "$(ENV_PYTHON)"

probe: check-env
	"$(ENV_PYTHON)" probe_gpon.py --ip "$(IP)" --usuario "$(USUARIO)"

version:
	git status -sb
	git log -1 --oneline
