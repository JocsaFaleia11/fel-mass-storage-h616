#!/bin/bash
# Uso: coloque a placa em FEL (sem cartao SD, so depois insira o cartao), rode ./start.sh
# Se o endereco do script for diferente, mude SCRIPTADDR (veja: printenv fel_scriptaddr
# no console do U-Boot).
set -e
cd "$(dirname "$0")"

SCRIPTADDR=${SCRIPTADDR:-0x4fc00000}

echo "[1/2] Verificando FEL..."
sunxi-fel ver | tee /tmp/fel-ver.txt
grep -q "H616" /tmp/fel-ver.txt || { echo "ERRO: chip nao identificado como H616."; exit 1; }

echo "[2/2] Enviando U-Boot + boot.scr..."
sunxi-fel -v uboot u-boot-sunxi-with-spl.bin write "$SCRIPTADDR" boot.scr

echo "Se tudo deu certo, o SD aparece no PC como disco (veja: dmesg -w)."
