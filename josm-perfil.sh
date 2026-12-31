#!/bin/sh
# Abre JOSM con un perfil propio de AC3. Uso: ./josm-perfil.sh indoor   (o aceras, rios, desastres)
# Cada perfil tiene su carpeta (~/.josm-perfiles/<perfil>) con sus preferencias, plugins y caché.
# La primera vez carga la configuración del perfil; después JOSM recuerda lo que cambies.
# No necesita el josm.jnlp: este script pone las opciones de Java y, si no hay jar, lo baja.
set -e
P="${1:?Uso: $0 indoor|aceras|rios|desastres}"
JAR="${JOSM_JAR:-$HOME/josm-tested.jar}"
DIR="$HOME/.josm-perfiles/$P"
CONF="https://raw.githubusercontent.com/ac3colombia/josm-perfiles/main/perfiles/$P/config.xml"
OFICIAL="https://josm.openstreetmap.de/josm-tested.jar"
COPIA="https://github.com/ac3colombia/josm-perfiles/releases/latest/download/josm-tested.jar"

bajar() { # $1 = URL; descarga a un temporal y solo reemplaza si salió bien
  if command -v curl >/dev/null 2>&1; then curl -fL --retry 2 -o "$JAR.tmp" "$1"
  else wget -O "$JAR.tmp" "$1"; fi && mv "$JAR.tmp" "$JAR"
}
if [ ! -s "$JAR" ]; then
  echo "No encontré $JAR. Bajando JOSM (versión probada) de josm.openstreetmap.de..."
  bajar "$OFICIAL" || { echo "Falló; bajando la copia de AC3 en GitHub..."; bajar "$COPIA"; }
fi

# Opciones de Java que JOSM necesita con Java 17 o más nuevo (las mismas del josm.jnlp,
# sin JavaFX, que casi nunca está instalado). Van ANTES de -jar.
OPC="--add-modules=java.scripting,java.sql \
--add-exports=java.base/sun.security.action=ALL-UNNAMED \
--add-exports=java.desktop/com.sun.imageio.spi=ALL-UNNAMED \
--add-exports=java.desktop/com.sun.imageio.plugins.jpeg=ALL-UNNAMED \
--add-opens=java.base/java.lang=ALL-UNNAMED \
--add-opens=java.base/java.nio=ALL-UNNAMED \
--add-opens=java.base/jdk.internal.loader=ALL-UNNAMED \
--add-opens=java.base/jdk.internal.ref=ALL-UNNAMED \
--add-opens=java.desktop/javax.imageio.spi=ALL-UNNAMED \
--add-opens=java.desktop/javax.swing.text.html=ALL-UNNAMED \
--add-opens=java.prefs/java.util.prefs=ALL-UNNAMED"
[ "$(uname)" = "Darwin" ] && OPC="$OPC --add-exports=java.desktop/com.apple.eawt=ALL-UNNAMED"

if [ ! -d "$DIR" ]; then
  mkdir -p "$DIR"
  # JOSM no puede bajar --load-preferences por https al arrancar («HTTP factory has not been set»):
  # se baja aquí y se le pasa como archivo local (file://).
  LOCAL="$DIR/ac3-perfil-config.xml"
  if command -v curl >/dev/null 2>&1; then curl -fsSL -o "$LOCAL" "$CONF"; else wget -qO "$LOCAL" "$CONF"; fi || {
    echo "No pude bajar la configuración del perfil ($CONF)."; rmdir "$DIR" 2>/dev/null; exit 1; }
  exec java $OPC -Djosm.home="$DIR" -jar "$JAR" --load-preferences="file://$LOCAL"
fi
exec java $OPC -Djosm.home="$DIR" -jar "$JAR"
