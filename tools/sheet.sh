#!/bin/sh
# Menyusun screenshot jadi satu lembar: tools/sheet.sh hasil.png kolom gambar...
out=$1; cols=$2; shift 2
n=$#; rows=$(( (n + cols - 1) / cols )); args=""; f=""; i=0
for p in "$@"; do set -- "$@" -i "$p"; done
shift $n
for p in $(seq 0 $((n-1))); do f="$f[$p]scale=960:-2,setsar=1[v$p];"; done
l=""; for p in $(seq 0 $((n-1))); do l="$l[v$p]"; done
pos=""; for p in $(seq 0 $((n-1))); do c=$((p%cols)); r=$((p/cols)); pos="$pos|$((c*960))_$((r*540))"; done
ffmpeg -v error -y "$@" -filter_complex "$f${l}xstack=inputs=$n:layout=${pos#|}:fill=black" -frames:v 1 "$out"
