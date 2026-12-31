# Ayudante de josm-perfil.bat (Windows). Lo baja y lo corre el .bat; no hace falta abrirlo a mano.
# Uso: josm-perfil-ayuda.ps1 -BuscarJava
#        Busca Java 17 o más nuevo; si no hay, ofrece bajar un Java 21 portátil (Temurin, de Adoptium)
#        a %USERPROFILE%\.josm-perfiles\java, sin instalar nada. Deja en
#        %USERPROFILE%\.josm-perfiles\java-ruta.txt cuál java usar: «java» (el del sistema) o
#        «PORTATIL» (el bajado); solo texto ASCII, para que cmd lo lea bien aunque el usuario
#        tenga tildes en su nombre. Sale con 1 si no hay Java.
#      josm-perfil-ayuda.ps1 -Jar <ruta del jar> [-Java <java.exe>] [-Config <config.xml> -Plugins <carpeta>]
#        1) Si hay una versión probada de JOSM más nueva que la del jar, la baja (salvo AC3_NO_ACTUALIZAR).
#        2) Baja los plugins del perfil que falten, con sus dependencias.
param([string]$Jar = "", [string]$Java = "java", [string]$Config = "", [string]$Plugins = "", [switch]$BuscarJava)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
# Windows PowerShell 5.1 puede no usar TLS 1.2 por defecto (GitHub y Adoptium lo exigen).
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}

function VersionJava($exe) {
  # java -version escribe en stderr: con "Stop", PowerShell 5.1 lo tomaría como error.
  $ErrorActionPreference = "Continue"
  try { $t = (& $exe -version 2>&1 | ForEach-Object { "$_" }) -join " " } catch { return 0 }
  if ($t -match 'version "1\.(\d+)') { return [int]$Matches[1] }
  if ($t -match 'version "(\d+)') { return [int]$Matches[1] }
  return 0
}

function VersionJosm($exe, $jar) {
  $ErrorActionPreference = "Continue"
  try { return (& $exe -jar $jar --version 2>$null | Select-Object -First 1) } catch { return "" }
}

if ($BuscarJava) {
  $base = Join-Path $env:USERPROFILE ".josm-perfiles"
  $jdir = Join-Path $base "java"
  $ruta = Join-Path $base "java-ruta.txt"
  $portatil = Join-Path $jdir "jre\bin\java.exe"
  New-Item -ItemType Directory -Force $base | Out-Null
  function ComoInstalar {
    Write-Host "Para instalar Java 21 a mano:"
    Write-Host "  winget install EclipseAdoptium.Temurin.21.JRE"
    Write-Host "  o descárgalo de https://adoptium.net"
    Write-Host "Luego vuelve a abrir josm-perfil.bat."
  }
  if (Test-Path $portatil) { Set-Content -Path $ruta -Value "PORTATIL" -Encoding ASCII; exit 0 }
  $v = 0
  if (-not $env:AC3_SIN_JAVA -and (Get-Command java -ErrorAction SilentlyContinue)) { $v = VersionJava "java" }
  if ($v -ge 17) { Set-Content -Path $ruta -Value "java" -Encoding ASCII; exit 0 }
  if ($v -eq 0) { Write-Host "No encontré Java en este equipo. JOSM necesita Java 17 o más nuevo." }
  else { Write-Host "Tu Java es la versión $v y JOSM necesita la 17 o más nueva." }
  if ([Console]::IsInputRedirected -or -not [Environment]::UserInteractive) {
    Write-Host "Puedo bajar un Java portátil (Temurin 21) a $jdir, sin instalar nada,"
    Write-Host "pero tengo que preguntarte primero: abre josm-perfil.bat en una ventana."
    ComoInstalar; exit 1
  }
  $r = Read-Host "¿Bajo un Java 21 portátil a ${jdir}? No necesita permisos de administrador ni instala nada (s/n)"
  if ($r -notmatch '^\s*(s|si|sí|y|yes)\s*$') { ComoInstalar; exit 1 }
  try {
    $ar = $env:PROCESSOR_ARCHITEW6432; if (-not $ar) { $ar = $env:PROCESSOR_ARCHITECTURE }
    if ($ar -eq "ARM64") { $ar = "aarch64" } else { $ar = "x64" }
    $api = "https://api.adoptium.net/v3"
    $url = "$api/binary/latest/21/ga/windows/$ar/jre/hotspot/normal/eclipse"; $suma = ""
    try {
      $a = Invoke-RestMethod -UseBasicParsing "$api/assets/latest/21/hotspot?os=windows&architecture=$ar&image_type=jre&vendor=eclipse"
      $pkg = @($a)[0].binary.package
      if ($pkg.link -and $pkg.checksum) { $url = $pkg.link; $suma = $pkg.checksum }
    } catch { Write-Host "No pude leer la suma de verificación de Adoptium; reviso al menos que el zip abra." }
    $tmp = Join-Path $jdir ".tmp"
    if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
    New-Item -ItemType Directory -Force $tmp | Out-Null
    $zip = Join-Path $tmp "jre.zip"
    Write-Host "Bajando Java 21 portátil (unos 50 MB) de Adoptium..."
    Invoke-WebRequest -UseBasicParsing $url -OutFile $zip
    if ($suma) {
      $real = (Get-FileHash -Algorithm SHA256 $zip).Hash.ToLower()
      if ($real -ne $suma.ToLower()) { throw "La descarga de Java no coincide con su suma de verificación (sha256)." }
      Write-Host "Suma de verificación (sha256) correcta."
    }
    Expand-Archive -Path $zip -DestinationPath $tmp -Force
    Remove-Item -Force $zip
    $dentro = @(Get-ChildItem -Directory $tmp)[0]
    $jre = Join-Path $jdir "jre"
    if (Test-Path $jre) { Remove-Item -Recurse -Force $jre }
    Move-Item $dentro.FullName $jre
    Remove-Item -Recurse -Force $tmp
    if (-not (Test-Path $portatil)) { throw "No encontré java.exe dentro de lo que bajé." }
    if ((VersionJava $portatil) -lt 17) { Remove-Item -Recurse -Force $jre; throw "El Java que bajé no arranca." }
    Write-Host "Listo: uso $portatil"
    Set-Content -Path $ruta -Value "PORTATIL" -Encoding ASCII; exit 0
  } catch {
    Write-Host "No se pudo bajar Java: $($_.Exception.Message)"
    if ($tmp -and (Test-Path $tmp)) { Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $tmp }
    ComoInstalar; exit 1
  }
}

if (-not $env:AC3_NO_ACTUALIZAR) {
  try {
    $nueva = [int]((Invoke-WebRequest -UseBasicParsing "https://josm.openstreetmap.de/tested").Content.Trim())
    $txt = (VersionJosm $Java $Jar)
    if ($txt -match '\((\d+)') {
      $actual = [int]$Matches[1]
      if ($nueva -gt $actual) {
        Write-Host "Hay una versión probada más nueva de JOSM ($actual -> $nueva). Bajándola..."
        Invoke-WebRequest -UseBasicParsing "https://josm.openstreetmap.de/josm-tested.jar" -OutFile "$Jar.tmp"
        Move-Item -Force "$Jar.tmp" $Jar
      }
    }
  } catch { Write-Host "No pude revisar o bajar la versión nueva de JOSM; sigo con la que hay." }
}
if ($Config -and (Test-Path $Config)) {
  [xml]$x = Get-Content -Raw $Config
  $pedidos = @($x.SelectNodes("//list[@key='plugins']/entry") | ForEach-Object { $_.value })
  if ($pedidos.Count -gt 0) {
    New-Item -ItemType Directory -Force $Plugins | Out-Null
    $faltan = $pedidos | Where-Object { -not (Test-Path (Join-Path $Plugins "$_.jar")) }
    if ($faltan) {
      try {
        $lista = (Invoke-WebRequest -UseBasicParsing "https://josm.openstreetmap.de/plugin").Content -split "`n"
        $url = @{}; $req = @{}; $cur = ""
        foreach ($l in $lista) {
          if ($l -match '^([^\s;]+)\.jar;(\S+)') { $cur = $Matches[1]; $url[$cur] = $Matches[2] }
          elseif ($cur -and $l -match 'Plugin-Requires:\s*(.+)$') { $req[$cur] = $Matches[1].Trim() }
        }
        $hecho = @{}; $orden = New-Object System.Collections.ArrayList
        function Poner($n) {
          if (-not $n -or $hecho.ContainsKey($n)) { return }; $hecho[$n] = 1
          if ($req.ContainsKey($n)) { foreach ($d in ($req[$n] -split '[;, ]+')) { Poner $d } }
          [void]$orden.Add($n)
        }
        foreach ($p in $pedidos) { Poner $p }
        foreach ($n in $orden) {
          $dest = Join-Path $Plugins "$n.jar"
          if (-not (Test-Path $dest) -and $url.ContainsKey($n)) {
            Write-Host "Bajando el plugin $n..."
            try { Invoke-WebRequest -UseBasicParsing $url[$n] -OutFile $dest } catch { Remove-Item -ErrorAction SilentlyContinue $dest }
          }
        }
      } catch { Write-Host "No pude bajar la lista de plugins de JOSM; actívalos en Preferencias > Plugins." }
    }
  }
}
