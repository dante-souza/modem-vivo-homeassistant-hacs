# Homologação GPON — fase 01

## Objetivo

Validar o cliente upstream, destinado ao Askey RTF8225VW, em outros modelos/firmwares Askey, incluindo o candidato RTF8115VW. Compatibilidade não confirmada. Não instalar HACS nem iniciar coleta periódica nesta fase.

## Limites

- Uma autenticação normal com credencial local autorizada, seguida de GET nas três páginas de status/conteúdo. Sem alterações de configuração, reboot, reset ou tentativa repetida de login.
- O upstream usa HTTP e ofuscação XOR na autenticação; isso não é criptografia. Execute somente na rede de gerenciamento confiável.
- A sonda não grava senha nem respostas HTML; não inclua credenciais em argumentos de linha de comando, Git ou capturas compartilhadas. Revise a saída antes de compartilhá-la.
- Campos ausentes são desconhecidos (null), não desligados ou zero. Marcadores indicam presença de variáveis, não prova conclusiva de autenticação ou compatibilidade.
- O código original permanece intacto. O coletor completo contém identificadores de rede e variáveis brutas filtradas por uma lista de nomes; essa filtragem não garante ausência de segredos.
- Não foi encontrada licença explícita na raiz/metadados do upstream durante o inventário; esclarecer direitos antes de redistribuir/adaptar código original além do fork.

## Execução

Na raiz do fork, com Conda e GNU Make disponíveis no PATH (PowerShell ou Linux):

```sh
make setup
make doctor
make check
make probe IP=192.168.15.1
```

O ambiente `modem-vivo` usa Python 3.12 e uv, instalados pelo Conda. As dependências de `requirements.txt` são instaladas exclusivamente por `uv pip install -r requirements.txt` executado por `conda run`, que ativa o ambiente e define `CONDA_PREFIX`. Não há venv nem necessidade de ativar o ambiente manualmente. `make setup` também atualiza um ambiente existente; `make install` reinstala/atualiza as dependências conforme o requirements.

O endereço padrão é 192.168.15.1, configurável por IP. O usuário padrão é admin, configurável por USUARIO. A senha é solicitada interativamente; não use redirecionamentos no target probe. Se o terminal/Conda não preservar o TTY, execute diretamente:

```sh
conda activate modem-vivo
python probe_gpon.py --ip 192.168.15.1 --usuario admin
```

Para escolher outro ambiente, use `make setup ENV=outro-nome` e a mesma variável nos demais targets.

## Critérios de aceite

1. Identificar modelo e versões retornadas.
2. Verificar GPON e potências RX/TX em dBm contra os valores da interface web.
3. Identificar disponibilidade dos marcadores de contadores Ethernet/Wi-Fi.
4. Se a coleta for incompleta, inspecionar manualmente as requisições de leitura na interface web; compartilhar somente nomes de campos, caminhos sem tokens e valores autorizados.
5. Somente após homologação, avaliar uma interface de telemetria estável e coleta periódica.

Códigos de saída: 0 = modelo, flag GPON e ambos os níveis ópticos reconhecidos; 1 = erro de coleta; 2 = coleta incompleta ou erro de argumentos. O código 0 não implica que GPON esteja operacional.

## Estado

Aguardando primeira execução no modem real. Nenhuma compatibilidade adicional ou métrica física foi validada.
