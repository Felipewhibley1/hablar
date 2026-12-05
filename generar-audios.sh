#!/bin/bash
# Graba las frases de frases.txt con la voz "Juan" (español de México) del Mac.
# Uso: ./generar-audios.sh   (desde la carpeta del repositorio)
set -e
cd "$(dirname "$0")"
VOZ=""
for pref in Premium Enhanced Mejorada; do
  c=$(say -v '?' | grep -E "^Juan.*$pref" | sed -E 's/ +[a-z]{2}_[A-Z]{2}.*//' | head -1)
  if [ -n "$c" ] && [ -z "$VOZ" ]; then VOZ="$c"; fi
done
[ -z "$VOZ" ] && VOZ=$(say -v '?' | grep -E '^Juan ' | sed -E 's/ +[a-z]{2}_[A-Z]{2}.*//' | head -1)
if [ -z "$VOZ" ]; then echo "No encontré la voz Juan en este Mac. Descárgala en Ajustes del Sistema > Accesibilidad > Contenido leído > Voz del sistema > Gestionar voces > Español (México) > Juan."; exit 1; fi
echo "Usando la voz: $VOZ"
mkdir -p audio
TMP=$(mktemp -d)
while IFS='|' read -r id texto; do
  [ -z "$id" ] && continue
  say -v "$VOZ" -o "$TMP/$id.aiff" "$texto"
  afconvert -f m4af -d aac -b 64000 "$TMP/$id.aiff" "audio/$id.m4a"
  echo "$id  $texto"
done < frases.txt
rm -rf "$TMP"
echo "Listo: $(ls audio | wc -l) audios en ./audio"
