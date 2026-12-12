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

No PowerShell, a partir da raiz do fork na branch dev (Python 3.10+):

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe probe_gpon.py --ip 192.168.0.1 --usuario admin
```

Substitua o endereço pelo IP de gerenciamento real do seu modem. A senha é solicitada interativamente.

No Linux, use `python3 -m venv .venv` e `.venv/bin/python` nos comandos equivalentes.

## Critérios de aceite

1. Identificar modelo e versões retornadas.
2. Verificar GPON e potências RX/TX em dBm contra os valores da interface web.
3. Identificar disponibilidade dos marcadores de contadores Ethernet/Wi-Fi.
4. Se a coleta for incompleta, inspecionar manualmente as requisições de leitura na interface web; compartilhar somente nomes de campos, caminhos sem tokens e valores autorizados.
5. Somente após homologação, avaliar uma interface de telemetria estável e coleta periódica.

Códigos de saída: 0 = modelo, flag GPON e ambos os níveis ópticos reconhecidos; 1 = erro de coleta; 2 = coleta incompleta ou erro de argumentos. O código 0 não implica que GPON esteja operacional.

## Estado

Aguardando primeira execução no modem real. Nenhuma compatibilidade adicional ou métrica física foi validada.
