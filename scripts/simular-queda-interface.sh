#!/bin/bash
# ============================================================
#  Simular queda e restauração da interface de rede (Atividade 3)
#  Uso: ./simular-queda-interface.sh [segundos_fora]  (padrão: 30)
#  REQUER: cap_add NET_ADMIN no container
# ============================================================
DURACAO=${1:-30}
INTERFACE="eth0"

echo "[*] Derrubando interface $INTERFACE por ${DURACAO}s..."
ip link set $INTERFACE down
sleep $DURACAO
echo "[*] Restaurando interface $INTERFACE..."
ip link set $INTERFACE up
echo "[*] Interface restaurada. Verificando:"
ip addr show $INTERFACE
