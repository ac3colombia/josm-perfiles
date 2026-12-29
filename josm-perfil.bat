@echo off
rem Abre JOSM con un perfil propio de AC3. Uso: josm-perfil.bat indoor   (o aceras, o rios)
rem Ajusta JAR a la ruta de tu josm-tested.jar.
set P=%1
if "%P%"=="" ( echo Uso: josm-perfil.bat indoor^|aceras & exit /b 1 )
set JAR=%USERPROFILE%\josm-tested.jar
set DIR=%USERPROFILE%\.josm-perfiles\%P%
set CONF=https://raw.githubusercontent.com/ac3colombia/josm-perfiles/main/perfiles/%P%/config.xml
if not exist "%DIR%" (
  mkdir "%DIR%"
  java -Djosm.home="%DIR%" -jar "%JAR%" --load-preferences=%CONF%
) else (
  java -Djosm.home="%DIR%" -jar "%JAR%"
)
