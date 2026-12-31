@echo off
rem Abre JOSM con un perfil propio de AC3. Uso: josm-perfil.bat indoor   (o aceras, rios, desastres)
rem No necesita el josm.jnlp: pone las opciones de Java y, si no hay jar, lo baja.
rem Si tu josm-tested.jar está en otro lado: set JOSM_JAR=C:\ruta\josm-tested.jar antes de correrlo.
setlocal
set P=%1
if "%P%"=="" ( echo Uso: josm-perfil.bat indoor^|aceras^|rios^|desastres & exit /b 1 )
if "%JOSM_JAR%"=="" ( set "JAR=%USERPROFILE%\josm-tested.jar" ) else ( set "JAR=%JOSM_JAR%" )
set "DIR=%USERPROFILE%\.josm-perfiles\%P%"
set CONF=https://raw.githubusercontent.com/ac3colombia/josm-perfiles/main/perfiles/%P%/config.xml
if not exist "%JAR%" (
  echo No encontre %JAR%. Bajando JOSM de josm.openstreetmap.de...
  curl -fL --retry 2 -o "%JAR%" https://josm.openstreetmap.de/josm-tested.jar || (
    echo Fallo; bajando la copia de AC3 en GitHub...
    curl -fL --retry 2 -o "%JAR%" https://github.com/ac3colombia/josm-perfiles/releases/latest/download/josm-tested.jar || exit /b 1
  )
)
rem Opciones de Java para Java 17 o mas nuevo (van ANTES de -jar).
set OPC=--add-modules=java.scripting,java.sql --add-exports=java.base/sun.security.action=ALL-UNNAMED --add-exports=java.desktop/com.sun.imageio.spi=ALL-UNNAMED --add-exports=java.desktop/com.sun.imageio.plugins.jpeg=ALL-UNNAMED --add-opens=java.base/java.lang=ALL-UNNAMED --add-opens=java.base/java.nio=ALL-UNNAMED --add-opens=java.base/jdk.internal.loader=ALL-UNNAMED --add-opens=java.base/jdk.internal.ref=ALL-UNNAMED --add-opens=java.desktop/javax.imageio.spi=ALL-UNNAMED --add-opens=java.desktop/javax.swing.text.html=ALL-UNNAMED --add-opens=java.prefs/java.util.prefs=ALL-UNNAMED
if not exist "%DIR%" (
  mkdir "%DIR%"
  rem JOSM no puede bajar la configuracion por https al arrancar: se baja aqui y se pasa como archivo local.
  curl -fsSL -o "%DIR%\ac3-perfil-config.xml" %CONF% || ( echo No pude bajar la configuracion del perfil. & rmdir "%DIR%" & exit /b 1 )
  set "LOCAL=%DIR%\ac3-perfil-config.xml"
  call set "LOCALURL=file:///%%LOCAL:\=/%%"
  call java %OPC% -Djosm.home="%DIR%" -jar "%JAR%" --load-preferences="%%LOCALURL%%"
) else (
  java %OPC% -Djosm.home="%DIR%" -jar "%JAR%"
)
