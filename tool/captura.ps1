param([string]$destino, [string[]]$acciones)
# Captura de pantalla del emulador Android para la documentación.
# Ejecuta acciones de adb y guarda la captura en $destino (ruta .png).
# Acciones: "tap X Y", "key CODIGO", "text TEXTO", "sleep SEG",
#           "swipe X1 Y1 X2 Y2", "open" (abre Claqueta).
# Ejemplo: .\tool\captura.ps1 docs\capturas\inicio.png @('open','sleep 20')
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
foreach ($a in $acciones) {
  $p = $a -split ' ', 2
  switch ($p[0]) {
    'tap'   { $xy = $p[1] -split ' '; & $adb shell input tap $xy[0] $xy[1] }
    'key'   { & $adb shell input keyevent $p[1] }
    'text'  { & $adb shell input text $p[1] }
    'sleep' { Start-Sleep -Seconds ([double]$p[1]) }
    'swipe' { $v = $p[1] -split ' '; & $adb shell input swipe $v[0] $v[1] $v[2] $v[3] 400 }
    'open'  { & $adb shell monkey -p co.alexpino.claqueta -c android.intent.category.LAUNCHER 1 | Out-Null }
  }
  Start-Sleep -Milliseconds 700
}
& $adb shell screencap -p /sdcard/s.png
& $adb pull /sdcard/s.png $destino | Out-Null
