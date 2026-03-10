# Laboratório SNMP + Zabbix (Docker)

## Arquitetura

```
┌─────────────────────────────────────────────────────┐
│                  Docker Network 172.20.0.0/24        │
│                                                      │
│  ┌────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │ PostgreSQL  │  │ Zabbix Server│  │ Zabbix Web   │ │
│  │ (zabbix-db) │←─│  :10051      │←─│  :8080       │ │
│  └────────────┘  └──────┬───────┘  └──────────────┘ │
│                         │ SNMP polling               │
│                         ▼                            │
│                  ┌──────────────┐                     │
│                  │  snmp-host   │                     │
│                  │ 172.20.0.100 │                     │
│                  │  SNMP :161   │                     │
│                  └──────────────┘                     │
└─────────────────────────────────────────────────────┘
```

## Pré-requisitos

- Docker Desktop instalado e rodando
- Docker Compose v2+

## Subir o ambiente

```powershell
cd ~/lab-snmp-zabbix
docker compose up -d --build
```

Aguardar ~2 minutos para o Zabbix inicializar completamente.

---

## Atividade 1 – Configuração de SNMP

### 1. Verificar que o serviço SNMP está ativo

```powershell
docker exec snmp-host service snmpd status
```

### 2. Testar comunicação SNMP

```powershell
# De dentro da rede Docker (via container Zabbix):
docker exec zabbix-server snmpwalk -v2c -c public 172.20.0.100 sysDescr

# Teste completo:
docker exec zabbix-server snmpwalk -v2c -c public 172.20.0.100
```

### 3. Verificar OIDs específicos

```powershell
# Nome do sistema
docker exec zabbix-server snmpget -v2c -c public 172.20.0.100 sysName.0

# Uptime
docker exec zabbix-server snmpget -v2c -c public 172.20.0.100 sysUpTime.0

# Interfaces de rede
docker exec zabbix-server snmpwalk -v2c -c public 172.20.0.100 ifDescr

# CPU Load
docker exec zabbix-server snmpwalk -v2c -c public 172.20.0.100 laLoad

# Memória
docker exec zabbix-server snmpwalk -v2c -c public 172.20.0.100 hrStorageUsed
```

---

## Atividade 2 – Monitoramento com Zabbix

### 1. Acessar o Zabbix

- URL: **http://localhost:8080**
- Usuário: **Admin**
- Senha: **zabbix**

### 2. Adicionar o host SNMP

1. Vá em **Data collection → Hosts → Create host**
2. Preencha:
   - **Host name:** `snmp-host`
   - **Groups:** Clique em _Select_ → **Linux servers**
   - **Interfaces:** Clique _Add_ → escolha **SNMP**
     - IP: `172.20.0.100`
     - Port: `161`
3. Aba **Templates**: busque e adicione:
   - `Linux by SNMP` ← template principal (CPU, memória, interfaces)
4. Aba **Macros**: adicione:
   - Macro: `{$SNMP_COMMUNITY}`
   - Valor: `public`
5. Clique **Add**

### 3. Verificar coleta

- Vá em **Monitoring → Latest data**
- Filtre por host `snmp-host`
- Aguarde ~5 minutos para os primeiros dados aparecerem
- Você verá métricas de: **CPU**, **Memória**, **Interfaces de rede**, **Disco**

### 4. Ver gráficos

- **Monitoring → Hosts → snmp-host → Graphs**
- Gráficos disponíveis: CPU utilization, Memory usage, Network traffic

---

## Atividade 3 – Análise de Desempenho

### Simulação 1: Carga de CPU

```powershell
docker exec snmp-host /opt/scripts/simular-cpu.sh 120
```

### Simulação 2: Consumo de memória

```powershell
docker exec snmp-host /opt/scripts/simular-memoria.sh 120
```

### Simulação 3: Tráfego de rede

```powershell
docker exec snmp-host /opt/scripts/simular-trafego.sh
```

### Simulação 4: Queda de interface

```powershell
# ATENÇÃO: isso derruba a rede do container por 30s
docker exec snmp-host /opt/scripts/simular-queda-interface.sh 30
```

### Simulação 5: Alteração de configuração

```powershell
docker exec snmp-host /opt/scripts/simular-config-change.sh
```

### Onde observar os resultados

| O que observar      | Onde no Zabbix                                   |
| ------------------- | ------------------------------------------------ |
| Alertas gerados     | **Monitoring → Problems**                        |
| Logs do servidor    | `docker logs zabbix-server --tail 50`            |
| Gráficos de CPU     | **Monitoring → Hosts → snmp-host → Graphs**      |
| Gráficos de rede    | **Monitoring → Hosts → snmp-host → Graphs**      |
| Dados mais recentes | **Monitoring → Latest data** (filtrar snmp-host) |

---

## Configurar Alertas (Triggers)

O template **Linux by SNMP** já inclui triggers padrão:

- CPU utilization alta (>90%)
- Memória disponível baixa (<20%)
- Interface down
- Alto uso de disco

Para ver triggers ativas: **Monitoring → Problems**

---

## Comandos úteis

```powershell
# Ver status dos containers
docker compose ps

# Ver logs de qualquer serviço
docker compose logs -f zabbix-server
docker compose logs -f snmp-host

# Reiniciar tudo
docker compose restart

# Parar e remover tudo
docker compose down

# Parar e remover tudo + volumes (limpa banco)
docker compose down -v
```

---

## Estrutura de arquivos

```
lab-snmp-zabbix/
├── docker-compose.yml       # Stack completo
├── Dockerfile.snmp          # Imagem do host monitorado
├── snmpd.conf              # Configuração SNMP
├── scripts/
│   ├── simular-cpu.sh
│   ├── simular-memoria.sh
│   ├── simular-trafego.sh
│   ├── simular-queda-interface.sh
│   └── simular-config-change.sh
└── README.md               # Este arquivo
```
