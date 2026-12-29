#!/bin/sh
# Abre JOSM con un perfil propio de AC3. Uso: ./josm-perfil.sh indoor   (o aceras, o rios)
# Cada perfil tiene su carpeta (~/.josm-perfiles/<perfil>) con sus preferencias, plugins y caché.
# La primera vez carga la configuración del perfil; después JOSM recuerda lo que cambies.
set -e
P="${1:?Uso: $0 indoor|aceras|rios}"
JAR="${JOSM_JAR:-$HOME/josm-tested.jar}"
DIR="$HOME/.josm-perfiles/$P"
CONF="https://raw.githubusercontent.com/ac3colombia/josm-perfiles/main/perfiles/$P/config.xml"
if [ ! -d "$DIR" ]; then
  mkdir -p "$DIR"
  exec java -Djosm.home="$DIR" -jar "$JAR" --load-preferences="$CONF"
fi
exec java -Djosm.home="$DIR" -jar "$JAR"
