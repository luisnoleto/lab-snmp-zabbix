#!/bin/bash
# ============================================================
#  Simular tráfego de rede (Atividade 3)
#  Faz download de arquivo grande para gerar tráfego
#  Uso: ./simular-trafego.sh
# ============================================================
echo "[*] Gerando tráfego de rede (download ISO Ubuntu)..."
wget -q --show-progress -O /dev/null \
  "https://releases.ubuntu.com/22.04.5/ubuntu-22.04.5-live-server-amd64.iso" &
WGET_PID=$!
echo "[*] Download em andamento (PID: $WGET_PID)"
echo "[*] Para parar: kill $WGET_PID"
wait $WGET_PID 2>/dev/null
echo "[*] Download finalizado ou interrompido."
