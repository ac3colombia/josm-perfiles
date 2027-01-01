#!/bin/sh
# Abre JOSM sin OpenWebStart ni josm.jnlp, con las opciones de Java ya puestas.
# Uso: ./josm-perfil.sh [indoor|evacuacion|aceras|rios|desastres|notas|normal]
#   Sin nada, pregunta cuál abrir.
#   «normal» abre tu JOSM de siempre (tus preferencias de siempre), solo que sin fallar por Java.
#   Los perfiles de AC3 tienen su carpeta (~/.josm-perfiles/<perfil>) y se actualizan solos:
#   cada vez que abres, el script mira si el perfil cambió en GitHub y, si cambió, lo vuelve a cargar.
#   También actualiza JOSM si hay una versión probada más nueva (josm.openstreetmap.de/tested).
#   Para no actualizar nada: AC3_NO_ACTUALIZAR=1 ./josm-perfil.sh indoor
#   Si no hay Java 17 o más nuevo, ofrece bajar uno portátil a ~/.josm-perfiles/java.
#   Para usar un java concreto: AC3_JAVA=/ruta/a/bin/java ./josm-perfil.sh indoor
set -e
# --- El script se actualiza solo --------------------------------------------------------
# Si en GitHub hay una versión distinta de este archivo, la baja, se reemplaza y vuelve a arrancar
# (así aparecen los perfiles nuevos del menú). AC3_NO_ACTUALIZAR=1 lo evita.
if [ -z "$AC3_NO_ACTUALIZAR" ] && [ -z "$AC3_YA_ACTUALIZADO" ] && [ -f "$0" ] && [ -w "$0" ]; then
  NUEVO=$(mktemp 2>/dev/null || echo "/tmp/josm-perfil.$$")
  URL_YO=https://raw.githubusercontent.com/ac3colombia/josm-perfiles/main/josm-perfil.sh
  if { curl -fsSL --max-time 15 -o "$NUEVO" "$URL_YO" 2>/dev/null || wget -qT 15 -O "$NUEVO" "$URL_YO" 2>/dev/null; } &&
     head -1 "$NUEVO" | grep -q '^#!/bin/sh' && grep -q 'PERFILES=' "$NUEVO" && ! cmp -s "$NUEVO" "$0"; then
    cat "$NUEVO" > "$0"; rm -f "$NUEVO"
    echo "Actualicé josm-perfil.sh con la versión nueva de GitHub."
    AC3_YA_ACTUALIZADO=1 exec sh "$0" "$@"
  fi
  rm -f "$NUEVO"
fi
PERFILES="indoor aceras rios desastres notas evacuacion"
P="$1"
if [ -z "$P" ]; then
  echo "¿Qué quieres abrir?"
  echo "  1) indoor     interiores de edificios"
  echo "  2) aceras     andenes, bordillos y cruces"
  echo "  3) rios       ríos y quebradas"
  echo "  4) desastres  daños por desastres"
  echo "  5) notas      resolver notas de OSM"
  echo "  6) evacuacion rutas de evacuación en interiores"
  echo "  7) normal     tu JOSM de siempre, sin perfil de AC3"
  printf "Escribe el número y Enter: "
  read -r R
  case "$R" in 1) P=indoor;; 2) P=aceras;; 3) P=rios;; 4) P=desastres;; 5) P=notas;; 6) P=evacuacion;; 7) P=normal;; *) echo "Opción no válida"; exit 1;; esac
fi
case " $PERFILES normal " in *" $P "*) ;; *) echo "Perfil desconocido: $P (usa: $PERFILES normal)"; exit 1;; esac

traer() { # $1 = URL, $2 = destino; silencioso
  if command -v curl >/dev/null 2>&1; then curl -fsSL --retry 2 -o "$2" "$1"; else wget -qO "$2" "$1"; fi
}

# --- Java ---------------------------------------------------------------------------------
# JOSM necesita Java 17 o más nuevo. Si no hay (o es viejo), ofrece bajar un Java portátil
# (Temurin 21 de Adoptium) a ~/.josm-perfiles/java: sin sudo y sin instalar nada en el sistema.
JDIR="$HOME/.josm-perfiles/java"
version_java() { # $1 = ejecutable de java; imprime la versión mayor (8, 17, 21...) o nada
  "$1" -version 2>&1 | sed -n 's/.*version "\([0-9][0-9.]*\).*/\1/p' | head -1 |
    awk -F. '{ if ($1 == 1) print $2; else print $1 }'
}
java_portatil() { # imprime la ruta del java portátil si ya está
  for j in "$JDIR/jre/bin/java" "$JDIR/jre/Contents/Home/bin/java"; do
    [ -x "$j" ] && { echo "$j"; return 0; }
  done
  return 1
}
como_instalar_java() {
  echo "Para instalar Java 21 a mano:"
  echo "  Ubuntu/Debian: sudo apt install openjdk-21-jre"
  echo "  Fedora:        sudo dnf install java-21-openjdk"
  echo "  Mac:           brew install --cask temurin@21"
  echo "  Windows:       winget install EclipseAdoptium.Temurin.21.JRE"
  echo "  O descárgalo de https://adoptium.net"
  echo "Luego vuelve a correr este script."
}
bajar_java() {
  case "$(uname -s)" in Linux) SO=linux;; Darwin) SO=mac;; *) echo "Sistema no reconocido: $(uname -s)"; return 1;; esac
  case "$(uname -m)" in x86_64|amd64) AR=x64;; aarch64|arm64) AR=aarch64;; *) echo "Procesador no reconocido: $(uname -m)"; return 1;; esac
  API="https://api.adoptium.net/v3"
  # La API de Adoptium dice cuál es el último Java 21 y dónde está su suma de verificación (sha256).
  SUMA_URL=$(traer "$API/assets/latest/21/hotspot?os=$SO&architecture=$AR&image_type=jre&vendor=eclipse" /dev/stdout 2>/dev/null |
    sed -n 's/.*"checksum_link": *"\([^"]*\.tar\.gz\.sha256\.txt\)".*/\1/p' | head -1)
  if [ -n "$SUMA_URL" ]; then URL="${SUMA_URL%.sha256.txt}"
  else URL="$API/binary/latest/21/ga/$SO/$AR/jre/hotspot/normal/eclipse"; fi
  rm -rf "$JDIR/.tmp"; mkdir -p "$JDIR/.tmp"
  echo "Bajando Java 21 portátil (unos 50 MB) de Adoptium..."
  if command -v curl >/dev/null 2>&1; then curl -fL --retry 2 -o "$JDIR/.tmp/jre.tar.gz" "$URL"
  else wget -O "$JDIR/.tmp/jre.tar.gz" "$URL"; fi || { echo "No se pudo bajar Java."; rm -rf "$JDIR/.tmp"; return 1; }
  if [ -n "$SUMA_URL" ]; then
    ESPERADA=$(traer "$SUMA_URL" /dev/stdout 2>/dev/null | awk '{print $1}')
    if command -v sha256sum >/dev/null 2>&1; then REAL=$(sha256sum "$JDIR/.tmp/jre.tar.gz" | awk '{print $1}')
    else REAL=$(shasum -a 256 "$JDIR/.tmp/jre.tar.gz" | awk '{print $1}'); fi
    if [ -z "$ESPERADA" ] || [ "$ESPERADA" != "$REAL" ]; then
      echo "La descarga de Java no coincide con su suma de verificación (sha256): la borro."
      rm -rf "$JDIR/.tmp"; return 1
    fi
    echo "Suma de verificación (sha256) correcta."
  fi
  tar -xzf "$JDIR/.tmp/jre.tar.gz" -C "$JDIR/.tmp" || { echo "El archivo de Java está dañado."; rm -rf "$JDIR/.tmp"; return 1; }
  rm -f "$JDIR/.tmp/jre.tar.gz"
  rm -rf "$JDIR/jre"; mv "$JDIR/.tmp/"*/ "$JDIR/jre" && rm -rf "$JDIR/.tmp"
  J=$(java_portatil) || { echo "No encontré java dentro de lo que bajé."; rm -rf "$JDIR/jre"; return 1; }
  V=$(version_java "$J"); [ -n "$V" ] && [ "$V" -ge 17 ] || { echo "El Java que bajé no arranca."; rm -rf "$JDIR/jre"; return 1; }
}
if [ -n "$AC3_JAVA" ]; then JAVA="$AC3_JAVA"            # para forzar un java concreto
elif JAVA=$(java_portatil); then :                         # ya bajado antes: se usa sin preguntar
else
  JAVA=java; V=""
  [ -z "$AC3_SIN_JAVA" ] && command -v java >/dev/null 2>&1 && V=$(version_java java)   # AC3_SIN_JAVA=1 simula «sin java» (pruebas)
  if [ -z "$V" ] || [ "$V" -lt 17 ]; then
    if [ -z "$V" ]; then echo "No encontré Java en este equipo. JOSM necesita Java 17 o más nuevo."
    else echo "Tu Java es la versión $V y JOSM necesita la 17 o más nueva."; fi
    if [ ! -t 0 ]; then
      echo "Puedo bajar un Java portátil (Temurin 21) a $JDIR, sin instalar nada,"
      echo "pero tengo que preguntarte primero: corre el script en una terminal."
      como_instalar_java; exit 1
    fi
    printf "¿Bajo un Java 21 portátil a %s? No necesita sudo ni instala nada (s/n): " "$JDIR"
    read -r R
    case "$R" in
      s|S|si|sí|Si|Sí|SI|y|Y) bajar_java || { como_instalar_java; exit 1; }; JAVA=$(java_portatil)
         echo "Listo: uso $JAVA";;
      *) como_instalar_java; exit 1;;
    esac
  fi
fi

JAR="${JOSM_JAR:-$HOME/josm-tested.jar}"
OFICIAL="https://josm.openstreetmap.de/josm-tested.jar"
COPIA="https://github.com/ac3colombia/josm-perfiles/releases/latest/download/josm-tested.jar"
bajar() { # $1 = URL; descarga a un temporal y solo reemplaza si salió bien
  if command -v curl >/dev/null 2>&1; then curl -fL --retry 2 -o "$JAR.tmp" "$1"
  else wget -O "$JAR.tmp" "$1"; fi && mv "$JAR.tmp" "$JAR"
}
if [ ! -s "$JAR" ]; then
  echo "No encontré $JAR. Bajando JOSM (versión probada) de josm.openstreetmap.de..."
  bajar "$OFICIAL" || { echo "Falló; bajando la copia de AC3 en GitHub..."; bajar "$COPIA"; }
elif [ -z "$AC3_NO_ACTUALIZAR" ]; then
  # ¿Hay una versión probada más nueva? josm.openstreetmap.de/tested publica su número (p. ej. 19700).
  NUEVA=$(traer "https://josm.openstreetmap.de/tested" /dev/stdout 2>/dev/null | tr -dc '0-9')
  ACTUAL=$("$JAVA" -jar "$JAR" --version 2>/dev/null | sed -n 's/^JOSM[^(]*(\([0-9]*\).*/\1/p' | head -1)
  if [ -n "$NUEVA" ] && [ -n "$ACTUAL" ] && [ "$NUEVA" -gt "$ACTUAL" ]; then
    echo "Hay una versión probada más nueva de JOSM ($ACTUAL -> $NUEVA). Bajándola..."
    bajar "$OFICIAL" || echo "No se pudo bajar; sigo con la $ACTUAL."
  fi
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
  exec "$JAVA" $OPC -jar "$JAR"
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
      mv "$LOCAL.nuevo" "$LOCAL"; CARGAR=2
      echo "El perfil $P cambió en GitHub: lo actualizo (se conservan tu sesión de OSM, historial y ventanas)."
    fi
  else
    rm -f "$LOCAL.nuevo"; echo "Sin conexión a GitHub: abro el perfil como estaba."
  fi
fi
# JOSM no baja solo los plugins de un perfil nuevo («no ha podido encontrar información sobre
# los complementos»): el script baja los que falten, con sus dependencias, a $DIR/plugins.
PLUG=$(sed -n '/<list key="plugins">/,/<\/list>/s/.*<entry value="\([^"]*\)".*/\1/p' "$LOCAL")
if [ -n "$PLUG" ]; then
  mkdir -p "$DIR/plugins"
  FALTA=""; for x in $PLUG; do [ -s "$DIR/plugins/$x.jar" ] || FALTA=1; done
  if [ -n "$FALTA" ] && traer "https://josm.openstreetmap.de/plugin" "$DIR/plugins/.lista.txt"; then
    TODOS=$(awk -v pedidos="$PLUG" '
      /^[^\t ]/ { split($0, a, ";"); n = a[1]; sub(/\.jar$/, "", n); url[n] = substr($0, length(a[1]) + 2); cur = n; next }
      /Plugin-Requires:/ { r = $0; sub(/.*Plugin-Requires:[ \t]*/, "", r); req[cur] = r }
      function poner(x,   i, k, d) { if (x == "" || (x in hecho)) return; hecho[x] = 1
        k = split(req[x], d, /[;, ]+/); for (i = 1; i <= k; i++) poner(d[i]); print x ";" url[x] }
      END { k = split(pedidos, p, /[ \n]+/); for (i = 1; i <= k; i++) poner(p[i]) }' "$DIR/plugins/.lista.txt")
    for linea in $TODOS; do
      n=${linea%%;*}; u=${linea#*;}
      if [ ! -s "$DIR/plugins/$n.jar" ] && [ -n "$u" ]; then
        echo "Bajando el plugin $n..."; traer "$u" "$DIR/plugins/$n.jar" || rm -f "$DIR/plugins/$n.jar"
      fi
    done
    rm -f "$DIR/plugins/.lista.txt"
  fi
fi
# JOSM guarda hasta una semana su copia de los estilos, reglas y preajustes que baja de internet.
# Se borra la copia de los de AC3 para que cada vez que abres el perfil traiga la versión de GitHub.
rm -f "$DIR"/cache/mirror_*ac3colombia* "$DIR"/cache/images/mirror_*ac3colombia* 2>/dev/null
if [ "$CARGAR" = 2 ]; then
  # Al actualizar el perfil no se toca la zona de descarga: se conserva la última que bajaste.
  # La zona de Colombia (osm-download.bounds) y el hashtag #AC3 del comentario solo se ponen la primera vez.
  grep -v -e 'key="osm-download.bounds"' -e 'key="upload.comment.' "$LOCAL" > "$DIR/ac3-perfil-actualizacion.xml"
  exec "$JAVA" $OPC -Djosm.home="$DIR" -jar "$JAR" --load-preferences="file://$DIR/ac3-perfil-actualizacion.xml"
fi
if [ -n "$CARGAR" ]; then
  exec "$JAVA" $OPC -Djosm.home="$DIR" -jar "$JAR" --load-preferences="file://$LOCAL"
fi
exec "$JAVA" $OPC -Djosm.home="$DIR" -jar "$JAR"
