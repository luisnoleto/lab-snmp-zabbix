#!/bin/bash
# ============================================================
#  Simular carga de CPU (Atividade 3)
#  Uso: ./simular-cpu.sh [segundos]  (padrão: 60)
# ============================================================
DURACAO=${1:-60}
echo "[*] Gerando carga de CPU por ${DURACAO}s..."
stress-ng --cpu $(nproc) --timeout ${DURACAO}s --metrics-brief
echo "[*] Simulação de CPU finalizada."
