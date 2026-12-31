# Ayudante de josm-perfil.bat (Windows). Lo baja y lo corre el .bat; no hace falta abrirlo a mano.
# Uso: josm-perfil-ayuda.ps1 -Jar <ruta del jar> [-Config <config.xml> -Plugins <carpeta de plugins>]
# 1) Si hay una versión probada de JOSM más nueva que la del jar, la baja (salvo AC3_NO_ACTUALIZAR).
# 2) Baja los plugins del perfil que falten, con sus dependencias.
param([string]$Jar, [string]$Config = "", [string]$Plugins = "")
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
if (-not $env:AC3_NO_ACTUALIZAR) {
  try {
    $nueva = [int]((Invoke-WebRequest -UseBasicParsing "https://josm.openstreetmap.de/tested").Content.Trim())
    $txt = (& java -jar $Jar --version 2>$null | Select-Object -First 1)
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
