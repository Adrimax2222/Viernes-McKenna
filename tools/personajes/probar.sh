#!/bin/sh
# Reimporta en Godot y saca la pasarela de personajes en $1
cd "$(dirname "$0")/../../game"
G="${GODOT:-/c/Users/adrim/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
# fuerza a reimportar los modelos (y a volver a extraer sus texturas)
rm -f .godot/imported/adri.glb-* .godot/imported/victor.glb-* .godot/imported/aleix.glb-* .godot/imported/gabriel.glb-* .godot/imported/dalmau.glb-* .godot/imported/joan.glb-* .godot/imported/valero.glb-*
"$G" --headless --path . --import >/dev/null 2>&1
"$G" --path . res://tools/pasarela_personajes.tscn -- "--out=$1" 2>&1 | grep -E "SCRIPT ERROR|^ERROR" | grep -v "leaked\|Unreferenced\|Pages in use" | head
