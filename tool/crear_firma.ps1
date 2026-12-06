# Crea la clave de firma de RELEASE de Claqueta (una sola vez).
#
# - La clave (.jks) queda FUERA del repositorio: %USERPROFILE%\.claqueta\
# - Escribe android/key.properties (ignorado por git) para que Gradle firme.
# - Pide la contraseña aquí, oculta. Nunca la escribas en el chat.
# - Al final muestra la huella SHA-1 (va en Google Cloud).
#
# Uso (desde la carpeta del proyecto):  .\tool\crear_firma.ps1
$ErrorActionPreference = 'Stop'

$keytool = 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe'
if (-not (Test-Path $keytool)) { throw "No encontré keytool en $keytool" }

$carpeta = Join-Path $env:USERPROFILE '.claqueta'
$jks = Join-Path $carpeta 'claqueta-release.jks'
$alias = 'claqueta'
$proyecto = Split-Path -Parent $PSScriptRoot
$props = Join-Path $proyecto 'android\key.properties'

if (Test-Path $jks) {
  throw "Ya existe una clave en $jks. No la sobrescribo (perderías la firma). Si de verdad quieres otra, muévela antes."
}
New-Item -ItemType Directory -Force $carpeta | Out-Null

function Leer-Clave([string]$texto) {
  $s = Read-Host $texto -AsSecureString
  $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)
  try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
}

Write-Host ''
Write-Host 'Clave de firma de Claqueta' -ForegroundColor Yellow
Write-Host 'Elige una contraseña de al menos 6 caracteres y guárdala en un lugar seguro.'
do {
  $c1 = Leer-Clave 'Contraseña'
  $c2 = Leer-Clave 'Repite la contraseña'
  if ($c1 -ne $c2) { Write-Host 'No coinciden. Otra vez.' -ForegroundColor Red; continue }
  if ($c1.Length -lt 6) { Write-Host 'Debe tener al menos 6 caracteres.' -ForegroundColor Red; continue }
  break
} while ($true)

& $keytool -genkeypair -keystore $jks -storetype JKS `
  -alias $alias -keyalg RSA -keysize 2048 -validity 10000 `
  -storepass $c1 -keypass $c1 `
  -dname 'CN=Alexander Pino Caro, O=Claqueta, C=CO' | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'keytool no pudo crear la clave.' }

# key.properties sin BOM (Gradle lo lee como archivo de propiedades).
$ruta = $jks -replace '\\', '/'
$contenido = "storePassword=$c1`nkeyPassword=$c1`nkeyAlias=$alias`nstoreFile=$ruta`n"
[IO.File]::WriteAllText($props, $contenido, (New-Object Text.UTF8Encoding($false)))
$c1 = $null; $c2 = $null

Write-Host ''
Write-Host "Listo. Clave creada en: $jks" -ForegroundColor Green
Write-Host 'HAZ UNA COPIA de ese archivo (USB o Drive) junto con la contraseña: sin ellos no podrás actualizar la app con la misma firma.'
Write-Host ''
Write-Host 'Huella SHA-1 (para Google Cloud):' -ForegroundColor Yellow
& $keytool -list -v -keystore $jks -alias $alias -storepass (Get-Content $props | Select-String '^storePassword=' | ForEach-Object { $_.Line.Substring(14) }) |
  Select-String 'SHA1:' | ForEach-Object { $_.Line.Trim() }
