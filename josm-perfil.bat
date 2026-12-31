@echo off
rem Abre JOSM sin OpenWebStart ni josm.jnlp, con las opciones de Java ya puestas.
rem Uso: josm-perfil.bat [indoor^|aceras^|rios^|desastres^|normal]   (sin nada, pregunta)
rem «normal» abre tu JOSM de siempre. Los perfiles de AC3 se actualizan solos al abrir.
rem Para no actualizar: set AC3_NO_ACTUALIZAR=1 antes de correrlo.
rem Si tu josm-tested.jar esta en otro lado: set JOSM_JAR=C:\ruta\josm-tested.jar
setlocal
set "P=%~1"
if not "%P%"=="" goto :validar
echo Que quieres abrir?
echo   1) indoor     interiores de edificios
echo   2) aceras     andenes, bordillos y cruces
echo   3) rios       rios y quebradas
echo   4) desastres  danos por desastres
echo   5) normal     tu JOSM de siempre, sin perfil de AC3
set /p R=Escribe el numero y Enter: 
if "%R%"=="1" set P=indoor
if "%R%"=="2" set P=aceras
if "%R%"=="3" set P=rios
if "%R%"=="4" set P=desastres
if "%R%"=="5" set P=normal
:validar
for %%x in (indoor aceras rios desastres normal) do if /i "%P%"=="%%x" goto :ok
echo Perfil desconocido: %P%
exit /b 1
:ok
if "%JOSM_JAR%"=="" ( set "JAR=%USERPROFILE%\josm-tested.jar" ) else ( set "JAR=%JOSM_JAR%" )
if exist "%JAR%" goto :java
echo No encontre %JAR%. Bajando JOSM de josm.openstreetmap.de...
curl -fL --retry 2 -o "%JAR%" https://josm.openstreetmap.de/josm-tested.jar && goto :java
echo Fallo; bajando la copia de AC3 en GitHub...
curl -fL --retry 2 -o "%JAR%" https://github.com/ac3colombia/josm-perfiles/releases/latest/download/josm-tested.jar || exit /b 1
:java
rem Opciones de Java para Java 17 o mas nuevo (van ANTES de -jar).
set OPC=--add-modules=java.scripting,java.sql --add-exports=java.base/sun.security.action=ALL-UNNAMED --add-exports=java.desktop/com.sun.imageio.spi=ALL-UNNAMED --add-exports=java.desktop/com.sun.imageio.plugins.jpeg=ALL-UNNAMED --add-opens=java.base/java.lang=ALL-UNNAMED --add-opens=java.base/java.nio=ALL-UNNAMED --add-opens=java.base/jdk.internal.loader=ALL-UNNAMED --add-opens=java.base/jdk.internal.ref=ALL-UNNAMED --add-opens=java.desktop/javax.imageio.spi=ALL-UNNAMED --add-opens=java.desktop/javax.swing.text.html=ALL-UNNAMED --add-opens=java.prefs/java.util.prefs=ALL-UNNAMED
if /i "%P%"=="normal" ( java %OPC% -jar "%JAR%" & exit /b )
set "DIR=%USERPROFILE%\.josm-perfiles\%P%"
set "CONF=https://raw.githubusercontent.com/ac3colombia/josm-perfiles/main/perfiles/%P%/config.xml"
set "LOCAL=%DIR%\ac3-perfil-config.xml"
if not exist "%DIR%" mkdir "%DIR%"
rem JOSM no puede bajar la configuracion por https al arrancar: se baja aqui y se pasa como archivo local.
set CARGAR=
if exist "%LOCAL%" goto :revisar
curl -fsSL -o "%LOCAL%" "%CONF%" || ( echo No pude bajar la configuracion del perfil. & exit /b 1 )
set CARGAR=1
goto :abrir
:revisar
if not "%AC3_NO_ACTUALIZAR%"=="" goto :abrir
curl -fsSL -o "%LOCAL%.nuevo" "%CONF%" || ( echo Sin conexion a GitHub: abro el perfil como estaba. & del "%LOCAL%.nuevo" 2>nul & goto :abrir )
fc /b "%LOCAL%" "%LOCAL%.nuevo" >nul && ( del "%LOCAL%.nuevo" & goto :abrir )
move /y "%LOCAL%.nuevo" "%LOCAL%" >nul
echo El perfil %P% cambio en GitHub: lo actualizo.
set CARGAR=1
:abrir
set "LOCALURL=file:///%LOCAL:\=/%"
if "%CARGAR%"=="1" ( java %OPC% -Djosm.home="%DIR%" -jar "%JAR%" --load-preferences="%LOCALURL%" ) else ( java %OPC% -Djosm.home="%DIR%" -jar "%JAR%" )
