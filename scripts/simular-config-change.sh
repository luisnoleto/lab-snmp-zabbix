#!/bin/bash
# ============================================================
#  Alterar configuração SNMP em tempo real (Atividade 3)
#  Troca o nome do sistema para disparar detecção de mudança
#  Uso: ./simular-config-change.sh
# ============================================================
NOVO_NOME="snmp-host-alterado-$(date +%s)"

echo "[*] Alterando sysName para: $NOVO_NOME"
sed -i "s/^sysname .*/sysname  $NOVO_NOME/" /etc/snmp/snmpd.conf

echo "[*] Reiniciando snmpd..."
kill -HUP $(cat /var/run/snmpd.pid 2>/dev/null || pgrep snmpd)
sleep 2

echo "[*] Verificando novo sysName:"
snmpget -v2c -c public 127.0.0.1 sysName.0
echo "[*] Alteração concluída."
