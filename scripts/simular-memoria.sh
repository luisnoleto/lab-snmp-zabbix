#!/bin/bash
# ============================================================
#  Simular consumo de memória (Atividade 3)
#  Uso: ./simular-memoria.sh [segundos]  (padrão: 60)
# ============================================================
DURACAO=${1:-60}
echo "[*] Gerando carga de memória por ${DURACAO}s..."
stress-ng --vm 2 --vm-bytes 128M --timeout ${DURACAO}s --metrics-brief
echo "[*] Simulação de memória finalizada."
