# King James Bible (KJV) - Linux 1.0: script tests, on Windows (run after linux\empacotar.sh and
# linux\testar-wslg.sh, which already takes the screenshots of the real app in WSLg).
#  1. Copy text (John 3:16 marked, and the whole of Psalm 23) in Edge, the same format as the site plus "Read online",
#     and "remember the last chapter".
#  2. All 1,189 chapters on screen: text = VPL minus only the leading "¶ ", 2,970 paragraph spaces, no "¶" shown.
#  3. Forbidden words in the app texts, in the package README.txt, in README.md and RELEASE.md = 0.
#  4. Top icon and title open Home; Psalms 23; Genesis 1:1; GitHub of this app in About.
# Edge runs without a window (--headless), with its own temporary profile, and closes by itself: it never touches
# the owner's browser.
# Output: release-1.0\_capturas\resultado-testes.txt (outside git). Every line must say OK, and "Forbidden words: 0".
# Run (in the repository folder): powershell -ExecutionPolicy Bypass -File ferramentas\testes.ps1
$ErrorActionPreference = 'Continue'
$raiz  = Split-Path -Parent $PSScriptRoot
$out   = Join-Path $raiz 'release-1.0\_capturas'
New-Item -ItemType Directory -Force $out | Out-Null
$edge  = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$perfil = Join-Path $env:TEMP 'kjv-linux-edge-profile'
$base  = 'file:///' + ((Join-Path $raiz 'ui\index.html') -replace '\\', '/')
$repo  = 'https://github.com/RomuloCSR/bible-king-james-version-kjv-linux-app'
$site  = 'https://www.biblialivre.app.br/bible-king-james-version-kjv/'
$log = New-Object Collections.Generic.List[string]
function L($s) { $log.Add($s); $s }
function Dom($url, $nome, $tempo) {
  $dom = Join-Path $env:TEMP "kjv-linux-$nome.txt"
  Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom -ArgumentList `
    '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-$nome`"", "--virtual-time-budget=$tempo", '--dump-dom', "`"$url`""
  return [IO.File]::ReadAllText($dom, [Text.Encoding]::UTF8)
}
function Pagina($arq) { 'file:///' + ((Join-Path $PSScriptRoot $arq) -replace '\\', '/') }

# ---------- 1. Copy text and remember ----------
function TextoCopiar($q, $nome) {
  $h = Dom "$base$q" $nome 4000
  if ($h -match '(?s)<pre id="teste-copiar" hidden="">(.*?)</pre>') { return [uri]::UnescapeDataString($Matches[1]) }
  return $null
}
$fim = "`n`nDownload the app:`nAndroid (phone): https://github.com/RomuloCSR/bible-king-james-version-kjv-android-app-apk" +
  "`nWindows (computer): https://github.com/RomuloCSR/bible-king-james-version-kjv-windows-app" +
  "`nLinux (computer): https://github.com/RomuloCSR/bible-king-james-version-kjv-linux-app" +
  "`nRead online: $site`n`n—`nHoly Bible · King James Version (KJV)`nVersion 12/2026 · Public Domain" +
  "`nOpen project: https://github.com/RomuloCSR/bible-king-james-version-kjv`nVoluntary donations to the ministry via PayPal: rocosari@gmail.com"
$jo = TextoCopiar '?copiar=1&cap=43-3&marcar=16' 'dom1'
$ok1 = $jo -eq ("John 3:16`n`n[16] For God so loved the world, that he gave his only begotten Son, that whosoever believeth in him should not perish, but have everlasting life.`n`n${site}john/john3.html" + $fim)
L "1a. Copy John 3:16 marked (no ¶, link, apps, Read online, PayPal): $(if ($ok1) {'OK'} else {'FAILED'})"
if ($jo) { [IO.File]::WriteAllText((Join-Path $out 'copy-john-3-16.txt'), $jo, (New-Object Text.UTF8Encoding $false)) }
$sl = TextoCopiar '?copiar=1&cap=19-23' 'dom2'
$ok2 = $sl -and $sl.StartsWith("Psalm 23`n`n[1] A Psalm of David. The LORD [is] my shepherd; I shall not want.`n`n[2] ") -and
  $sl.EndsWith("${site}psalms/psalms23.html$fim") -and $sl.Contains("[6] Surely goodness and mercy shall follow me")
L "1b. Copy the whole of Psalm 23 ([brackets] kept, 'Psalm' in the heading): $(if ($ok2) {'OK'} else {'FAILED'})"
$h2 = Dom (Pagina 'teste-lembrar.html') 'remember' 6000
L "1c. Remember the last chapter (Genesis 4, close and open): $(if ($h2 -match 'LEMBROU_OK') {'OK'} else {'FAILED'})"

# ---------- 2. All chapters on screen ----------
$h4 = Dom (Pagina 'teste-texto.html') 'text' 120000
$r4 = if ($h4 -match '<pre id="r">(.*?)</pre>') { $Matches[1] } else { 'no answer' }
L "2. All chapters on screen equal to the VPL (minus only the '¶ '): $(if ($r4 -match '^TEXTO_OK') {'OK'} else {'FAILED'}) - $r4"

# ---------- 3. Forbidden words ----------
$tmp = Join-Path $env:TEMP 'kjv-linux-package'
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $tmp | Out-Null
tar -xzf (Join-Path $raiz 'release-1.0\BibleKingJamesVersionKJV-Linux.tar.gz') -C $tmp
# In all texts: what the brief forbids (the verses themselves are not checked: they stay as they are).
$proibidas = '(?<!-)\bchild(ren)?\b', '\bkids?\b', '\bPIX\b', '\bNKJV\b', 'New King James', '\bKJ21\b', '\bMEV\b', '\bNIV\b', '\bESV\b', '\bupdated\b', '\bmoderni[sz]ed\b', 'youtube', 'adsense'
# Only in what the user reads: leftovers in Spanish/Portuguese from the model app.
# Whole words, case-sensitive (element ids such as btnCopiar or btnInicio are code, not screen text).
$restos = '\bReina\b', '\bValera\b', '\bBiblia\b', 'Bíblia', 'Capítulo', '\bCopiar\b', '\bEnviar\b', '\bAcerca\b', '\bDonativos\b', '\bInicio\b', 'Início', '\bSig\.', '\bAnt\.', 'rv1909', 'Traduzida', '21980934118'
$arquivos = @(Get-ChildItem (Join-Path $raiz 'ui') -Recurse -File | Where-Object { $_.Name -ne 'biblia.js' -and $_.Extension -ne '.png' })
$arquivos += Get-ChildItem (Join-Path $raiz 'linux') -File -Filter *.sh
$arquivos += Get-ChildItem (Join-Path $raiz 'linux\src\app_linux.c')
$leitura = @(Get-ChildItem (Join-Path $raiz 'ui\index.html'))
$leitura += Get-ChildItem (Join-Path $tmp 'BibleKingJamesVersionKJV\README.txt')
$leitura += Get-ChildItem (Join-Path $raiz 'README.md') -ErrorAction SilentlyContinue
$leitura += Get-ChildItem (Join-Path $raiz 'release-1.0\RELEASE.md') -ErrorAction SilentlyContinue
$achou = 0
foreach ($f in (($arquivos + $leitura) | Sort-Object FullName -Unique)) {
  $txt = [IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8)
  $lista = if ($leitura.FullName -contains $f.FullName) { $proibidas + $restos } else { $proibidas }
  foreach ($p in $lista) {
    $modo = if ($restos -contains $p) { 'None' } else { 'IgnoreCase' }
    $m = [regex]::Matches($txt, $p, $modo)
    if ($m.Count) { $achou += $m.Count; L "   FORBIDDEN '$p' x$($m.Count) in $($f.FullName)" }
  }
}
# Screen texts in leitor.js (outside comments)
$js = [IO.File]::ReadAllText((Join-Path $raiz 'ui\js\leitor.js'), [Text.Encoding]::UTF8)
$js = [regex]::Replace($js, '(?s)/\*.*?\*/', '')
foreach ($p in $restos) { $m = [regex]::Matches($js, $p); if ($m.Count) { $achou += $m.Count; L "   LEFTOVER '$p' x$($m.Count) in leitor.js" } }
L "3. Forbidden words ($($arquivos.Count + $leitura.Count) files + leitor.js): $achou"
$n = (Get-ChildItem $out -Filter 'linux-*.png').Count
L "   (screenshots of the app in WSLg in release-1.0\_capturas: $n)"

# ---------- 4. Home by the icon and by the title ----------
$h3 = Dom (Pagina 'teste-inicio.html') 'home' 6000
$r5 = if ($h3 -match '<pre id="r">(.*?)</pre>') { $Matches[1] } else { 'no answer' }
$okGh = $r5 -match ('GITHUB=' + [regex]::Escape([uri]::EscapeDataString($repo)) + '(\s|$)')
foreach ($k in 'ROTULO', 'ICONE', 'TITULO', 'ABRIU', 'GN11') { L "4. $k`: $(if ($r5 -match "$k`_OK") {'OK'} else {'FAILED'})" }
L "4. GitHub of this app in About: $(if ($okGh) {'OK'} else {'FAILED'})"

[IO.File]::WriteAllText((Join-Path $out 'resultado-testes.txt'), ($log -join "`r`n"), (New-Object Text.UTF8Encoding $false))
