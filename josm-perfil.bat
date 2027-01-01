@echo off
rem Abre JOSM sin OpenWebStart ni josm.jnlp, con las opciones de Java ya puestas.
rem Uso: josm-perfil.bat [indoor^|evacuacion^|aceras^|rios^|desastres^|notas^|normal]   (sin nada, pregunta)
rem «normal» abre tu JOSM de siempre. Los perfiles de AC3 se actualizan solos al abrir,
rem bajan los plugins que falten y JOSM se actualiza si hay version probada nueva.
rem Para no actualizar: set AC3_NO_ACTUALIZAR=1 antes de correrlo.
rem Si no hay Java 17 o mas nuevo, ofrece bajar uno portatil (no instala nada).
rem Si tu josm-tested.jar esta en otro lado: set JOSM_JAR=C:\ruta\josm-tested.jar
setlocal
set "P=%~1"
if not "%P%"=="" goto :validar
echo Que quieres abrir?
echo   1) indoor     interiores de edificios
echo   2) aceras     andenes, bordillos y cruces
echo   3) rios       rios y quebradas
echo   4) desastres  danos por desastres
echo   5) notas      resolver notas de OSM
echo   6) evacuacion rutas de evacuacion en interiores
echo   7) normal     tu JOSM de siempre, sin perfil de AC3
set /p R=Escribe el numero y Enter: 
if "%R%"=="1" set P=indoor
if "%R%"=="2" set P=aceras
if "%R%"=="3" set P=rios
if "%R%"=="4" set P=desastres
if "%R%"=="5" set P=notas
if "%R%"=="6" set P=evacuacion
if "%R%"=="7" set P=normal
:validar
for %%x in (indoor aceras rios desastres notas evacuacion normal) do if /i "%P%"=="%%x" goto :ok
rem Ayudante en PowerShell: busca Java (o baja uno portatil), actualiza JOSM si hay version
rem probada nueva y baja los plugins que falten.
if not exist "%USERPROFILE%\.josm-perfiles" mkdir "%USERPROFILE%\.josm-perfiles"
set "AYUDA=%USERPROFILE%\.josm-perfiles\josm-perfil-ayuda.ps1"
curl -fsSL -o "%AYUDA%.nuevo" https://raw.githubusercontent.com/ac3colombia/josm-perfiles/main/josm-perfil-ayuda.ps1 && move /y "%AYUDA%.nuevo" "%AYUDA%" >nul
del "%AYUDA%.nuevo" 2>nul
rem Java 17 o mas nuevo. Si no hay, el ayudante ofrece bajar un Java 21 portatil a
rem %USERPROFILE%\.josm-perfiles\java (sin instalar nada). Para forzar uno: set AC3_JAVA=C:\ruta\java.exe
set "JAVA=java"
if "%AC3_JAVA%"=="" goto :buscarjava
set "JAVA=%AC3_JAVA%"
goto :tengojava
:buscarjava
if not exist "%AYUDA%" goto :tengojava
powershell -NoProfile -ExecutionPolicy Bypass -File "%AYUDA%" -BuscarJava
if errorlevel 1 ( pause & exit /b 1 )
set "JTOKEN=java"
set /p JTOKEN=<"%USERPROFILE%\.josm-perfiles\java-ruta.txt"
if /i "%JTOKEN%"=="PORTATIL" set "JAVA=%USERPROFILE%\.josm-perfiles\java\jre\bin\java.exe"
:tengojava
echo Perfil desconocido: %P%
exit /b 1
:ok
if "%JOSM_JAR%"=="" ( set "JAR=%USERPROFILE%\josm-tested.jar" ) else ( set "JAR=%JOSM_JAR%" )
if exist "%JAR%" goto :tengojar
echo No encontre %JAR%. Bajando JOSM de josm.openstreetmap.de...
curl -fL --retry 2 -o "%JAR%" https://josm.openstreetmap.de/josm-tested.jar && goto :tengojar
echo Fallo; bajando la copia de AC3 en GitHub...
curl -fL --retry 2 -o "%JAR%" https://github.com/ac3colombia/josm-perfiles/releases/latest/download/josm-tested.jar || exit /b 1
:tengojar
rem Opciones de Java para Java 17 o mas nuevo (van ANTES de -jar).
set OPC=--add-modules=java.scripting,java.sql --add-exports=java.base/sun.security.action=ALL-UNNAMED --add-exports=java.desktop/com.sun.imageio.spi=ALL-UNNAMED --add-exports=java.desktop/com.sun.imageio.plugins.jpeg=ALL-UNNAMED --add-opens=java.base/java.lang=ALL-UNNAMED --add-opens=java.base/java.nio=ALL-UNNAMED --add-opens=java.base/jdk.internal.loader=ALL-UNNAMED --add-opens=java.base/jdk.internal.ref=ALL-UNNAMED --add-opens=java.desktop/javax.imageio.spi=ALL-UNNAMED --add-opens=java.desktop/javax.swing.text.html=ALL-UNNAMED --add-opens=java.prefs/java.util.prefs=ALL-UNNAMED
if /i not "%P%"=="normal" goto :perfil
if exist "%AYUDA%" powershell -NoProfile -ExecutionPolicy Bypass -File "%AYUDA%" -Jar "%JAR%" -Java "%JAVA%"
"%JAVA%" %OPC% -jar "%JAR%"
exit /b
:perfil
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
set CARGAR=2
:abrir
if exist "%AYUDA%" powershell -NoProfile -ExecutionPolicy Bypass -File "%AYUDA%" -Jar "%JAR%" -Java "%JAVA%" -Config "%LOCAL%" -Plugins "%DIR%\plugins"
rem JOSM guarda hasta una semana su copia de los estilos de AC3: se borra para traer siempre la de GitHub.
del /q "%DIR%\cache\mirror_*ac3colombia*" 2>nul
del /q "%DIR%\cache\images\mirror_*ac3colombia*" 2>nul
rem Al actualizar el perfil se conserva la ultima zona descargada: la de Colombia solo va la primera vez.
if "%CARGAR%"=="2" ( findstr /v /c:"osm-download.bounds" /c:"upload.comment." "%LOCAL%" > "%DIR%\ac3-perfil-actualizacion.xml" & set "LOCAL=%DIR%\ac3-perfil-actualizacion.xml" & set CARGAR=1 )
set "LOCALURL=file:///%LOCAL:\=/%"
if "%CARGAR%"=="1" ( "%JAVA%" %OPC% -Djosm.home="%DIR%" -jar "%JAR%" --load-preferences="%LOCALURL%" ) else ( "%JAVA%" %OPC% -Djosm.home="%DIR%" -jar "%JAR%" )
