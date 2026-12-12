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
conda activate modem-vivo
make doctor
make check
make probe IP=192.168.15.1
```

O ambiente `modem-vivo` usa Python 3.12 e uv, instalados pelo Conda. `make setup` prepara o ambiente e executa `make install` dentro dele por meio de `conda run`. O shell pai não é ativado automaticamente.

Depois de ativar o ambiente, `make check-env` verifica `CONDA_DEFAULT_ENV`, `CONDA_PREFIX` e a ausência de `VIRTUAL_ENV`. Os targets install, doctor, check e probe dependem dessa validação e falham no base, em outro ambiente ou fora do Conda. A instalação e a verificação via uv recebem o caminho explícito do Python (python.exe no Windows, bin/python no Linux/macOS), sem executar Python para descobrir o caminho. O nome do ambiente é fixo neste projeto.

O endereço padrão é 192.168.15.1, configurável por IP. O usuário padrão é admin, configurável por USUARIO. A senha é solicitada interativamente; não use redirecionamentos no target probe.

## Critérios de aceite

1. Identificar modelo e versões retornadas.
2. Verificar GPON e potências RX/TX em dBm contra os valores da interface web.
3. Identificar disponibilidade dos marcadores de contadores Ethernet/Wi-Fi.
4. Se a coleta for incompleta, inspecionar manualmente as requisições de leitura na interface web; compartilhar somente nomes de campos, caminhos sem tokens e valores autorizados.
5. Somente após homologação, avaliar uma interface de telemetria estável e coleta periódica.

Códigos de saída: 0 = modelo, flag GPON e ambos os níveis ópticos reconhecidos; 1 = erro de coleta; 2 = coleta incompleta ou erro de argumentos. O código 0 não implica que GPON esteja operacional.

## Estado

Aguardando primeira execução no modem real. Nenhuma compatibilidade adicional ou métrica física foi validada.
