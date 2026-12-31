#!/bin/sh
# Alle Tests: Syntax, danach jeder Teil in einer eigenen nachgebauten Spielwelt.
# Aufruf: sh tests/run.sh [Ordner des Addons], ohne Angabe wird dieses hier geprueft.
hier="$(cd "$(dirname "$0")" && pwd)"
ordner="${1:-$hier/..}"
find "$ordner" -name '*.lua' -exec luac5.1 -p {} + || exit 1
fehler=0
for teil in $(lua5.1 "$hier/emberstone.lua" "$ordner"); do
    lua5.1 "$hier/emberstone.lua" "$ordner" "$teil" || fehler=$((fehler + 1))
done
echo "Teile mit Fehlern: $fehler"
[ "$fehler" -eq 0 ]
