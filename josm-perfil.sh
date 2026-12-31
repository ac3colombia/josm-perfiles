#!/bin/sh
# Abre JOSM sin OpenWebStart ni josm.jnlp, con las opciones de Java ya puestas.
# Uso: ./josm-perfil.sh [indoor|aceras|rios|desastres|normal]
#   Sin nada, pregunta cuál abrir.
#   «normal» abre tu JOSM de siempre (tus preferencias de siempre), solo que sin fallar por Java.
#   Los perfiles de AC3 tienen su carpeta (~/.josm-perfiles/<perfil>) y se actualizan solos:
#   cada vez que abres, el script mira si el perfil cambió en GitHub y, si cambió, lo vuelve a cargar.
#   Para no actualizar: AC3_NO_ACTUALIZAR=1 ./josm-perfil.sh indoor
set -e
PERFILES="indoor aceras rios desastres"
P="$1"
if [ -z "$P" ]; then
  echo "¿Qué quieres abrir?"
  echo "  1) indoor     interiores de edificios"
  echo "  2) aceras     andenes, bordillos y cruces"
  echo "  3) rios       ríos y quebradas"
  echo "  4) desastres  daños por desastres"
  echo "  5) normal     tu JOSM de siempre, sin perfil de AC3"
  printf "Escribe el número y Enter: "
  read -r R
  case "$R" in 1) P=indoor;; 2) P=aceras;; 3) P=rios;; 4) P=desastres;; 5) P=normal;; *) echo "Opción no válida"; exit 1;; esac
fi
case " $PERFILES normal " in *" $P "*) ;; *) echo "Perfil desconocido: $P (usa: $PERFILES normal)"; exit 1;; esac

JAR="${JOSM_JAR:-$HOME/josm-tested.jar}"
OFICIAL="https://josm.openstreetmap.de/josm-tested.jar"
COPIA="https://github.com/ac3colombia/josm-perfiles/releases/latest/download/josm-tested.jar"
traer() { # $1 = URL, $2 = destino; silencioso
  if command -v curl >/dev/null 2>&1; then curl -fsSL --retry 2 -o "$2" "$1"; else wget -qO "$2" "$1"; fi
}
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

if [ "$P" = normal ]; then
  exec java $OPC -jar "$JAR"
fi

DIR="$HOME/.josm-perfiles/$P"
CONF="https://raw.githubusercontent.com/ac3colombia/josm-perfiles/main/perfiles/$P/config.xml"
LOCAL="$DIR/ac3-perfil-config.xml"
mkdir -p "$DIR"
# JOSM no puede bajar --load-preferences por https al arrancar («HTTP factory has not been set»):
# el script baja el config.xml y se lo pasa como archivo local (file://).
CARGAR=""
if [ ! -s "$LOCAL" ]; then
  traer "$CONF" "$LOCAL" || { echo "No pude bajar la configuración del perfil ($CONF)."; exit 1; }
  CARGAR=1
elif [ -z "$AC3_NO_ACTUALIZAR" ]; then
  if traer "$CONF" "$LOCAL.nuevo" 2>/dev/null; then
    if cmp -s "$LOCAL" "$LOCAL.nuevo"; then rm -f "$LOCAL.nuevo"
    else
      mv "$LOCAL.nuevo" "$LOCAL"; CARGAR=1
      echo "El perfil $P cambió en GitHub: lo actualizo (se conservan tu sesión de OSM, historial y ventanas)."
    fi
  else
    rm -f "$LOCAL.nuevo"; echo "Sin conexión a GitHub: abro el perfil como estaba."
  fi
fi
if [ -n "$CARGAR" ]; then
  exec java $OPC -Djosm.home="$DIR" -jar "$JAR" --load-preferences="file://$LOCAL"
fi
exec java $OPC -Djosm.home="$DIR" -jar "$JAR"
