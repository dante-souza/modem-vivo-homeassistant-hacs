# Homologação GPON — fase 01

## Objetivo

Validar o cliente upstream, destinado ao Askey RTF8225VW, em outros modelos/firmwares Askey, incluindo o RTF8115VW. A primeira coleta GPON nesse modelo foi bem-sucedida; a compatibilidade integral ainda não foi verificada. Não instalar HACS nem iniciar coleta periódica nesta fase.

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
conda activate modem-vivo-homeassistant-hacs
make setup
make doctor
make check
make probe IP=192.168.15.1
```

O ambiente Conda normalmente tem o nome do repositório (`modem-vivo-homeassistant-hacs`). Caso ainda não exista, `make env` pode criá-lo com Python 3.12 e uv via environment.yml. Caso já exista, basta ativá-lo e garantir que uv está instalado.

O Makefile pressupõe um ambiente Conda já ativo. `make check-env` recusa apenas a ausência de CONDA_PREFIX (Python bare) e CONDA_DEFAULT_ENV igual a base. Não exige correspondência de nomes. Os targets install, setup, doctor, check e probe dependem dessa proteção. `make install` usa diretamente `uv pip install -r requirements.txt`. Não é uma proteção contra outros ambientes Conda ou contra um venv sobreposto; mantenha somente o ambiente do projeto ativo.

O endereço padrão é 192.168.15.1, configurável por IP. O usuário padrão é admin, configurável por USUARIO. A senha é solicitada interativamente; não use redirecionamentos no target probe.

## Critérios de aceite

1. Identificar modelo e versões retornadas.
2. Verificar GPON e potências RX/TX em dBm contra os valores da interface web.
3. Identificar disponibilidade dos marcadores de contadores Ethernet/Wi-Fi.
4. Se a coleta for incompleta, inspecionar manualmente as requisições de leitura na interface web; compartilhar somente nomes de campos, caminhos sem tokens e valores autorizados.
5. Somente após homologação, avaliar uma interface de telemetria estável e coleta periódica.

Códigos de saída: 0 = modelo, flag GPON e ambos os níveis ópticos reconhecidos; 1 = erro de coleta; 2 = coleta incompleta ou erro de argumentos. O código 0 não implica que GPON esteja operacional.

## Estado

### 2026-12-12 — Primeira coleta real bem-sucedida

Ambiente: Windows, PowerShell 7.6.11, Conda `modem-vivo-homeassistant-hacs`, Python 3.14.10. O environment.yml permanece com Python 3.12 como versão de criação; não foi necessário alterar o ambiente existente.

| Comando | Resultado observado |
| --- | --- |
| make install | uv selecionou o ambiente Conda correto; instalou cinco dependências |
| make check | compileall sem erros; uv pip check verificou seis pacotes compatíveis |
| make probe | autenticação e coleta concluídas; gpon_probe_complete = true |

Identificação confirmada: Askey RTF8115VW, hardware REV5, firmware BR_SV_g14.17_RTF_TEF001_V9.21_V023. Estado GPON OPERATION (O5), gpon_up e ppp_up verdadeiros. RX e TX foram extraídos como valores numéricos em dBm. Todos os sete marcadores esperados estavam presentes: model, gponUp, gponStatus_or_gponSt, opticalPower, gponSn, ethIntfSts e wlanIntfSts.

Não houve necessidade de modificar a autenticação ou os parsers originais utilizados pela sonda. A saída foi fornecida pelo operador após execução local. Por privacidade, não foram publicados valores ópticos específicos, endereço de gerenciamento local, caminhos pessoais ou identificadores de rede.

Dependências observadas: certifi 2026.11.20, charset-normalizer 3.5.3, idna 3.22, requests 2.34.2, urllib3 2.8.0. São versões observadas, não um lockfile.

### Pendências

- Comparar os valores ópticos com a interface web no mesmo intervalo de coleta.
- Validar os contadores Ethernet e Wi-Fi, não apenas a presença dos marcadores.
- Verificar campos adicionais disponíveis e comportamento de sessão/expiração.
- Validar repetibilidade e polling controlado antes de integrar telemetria contínua.
- Não inferir limites de potência óptica específicos sem especificação do equipamento.
- HACS, cliente completo e comportamento em outros firmwares não foram homologados neste teste.
