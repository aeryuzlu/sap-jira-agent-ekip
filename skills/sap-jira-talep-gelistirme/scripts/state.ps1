# Talep basina kalici durum: %USERPROFILE%\.claude\sap-jira-work\<JIRA>\state.json
# Konusma kapansa da hangi fazda kalindigi, hangi kapilarin onaylandigi, request no ve dosyalar burada durur.
#   state.ps1 -Key TILES-1500                      -> klasoru olusturur (yoksa), durumu yazar
#   state.ps1 -Key TILES-1500 -Set phase=2,request=TSDK900123,program=ZMM_P_0030
#   state.ps1 -Key TILES-1500 -Gate 2              -> Onay Kapisi 2 onaylandi (zaman damgali)
#   state.ps1 -Key TILES-1500 -Event "TSD test 7/7 gecti"
#   state.ps1 -Key TILES-1500 -File orig_I02=C:\...\I02_orig.abap
# Cikti: WORKDIR=<klasor> ve state.json icerigi. Talebin tum dosyalarini WORKDIR altinda tut.
param(
  [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9-]+$')][string]$Key,
  [string[]]$Set = @(),
  [ValidateRange(1, 4)][int]$Gate = 0,
  [string]$Event = '',
  [string[]]$File = @()
)
$dir = Join-Path $env:USERPROFILE ".claude\sap-jira-work\$Key"
$path = Join-Path $dir 'state.json'
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
$now = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
if (Test-Path $path) {
  $st = Get-Content -Raw -Encoding UTF8 $path | ConvertFrom-Json -AsHashtable
} else {
  $st = [ordered]@{ key = $Key; created = $now; phase = '0'; gates = [ordered]@{}; files = [ordered]@{}; events = @() }
  $st.events += [ordered]@{ t = $now; text = 'talep baslatildi' }
}
function Split-Pair([string]$p) {
  $i = $p.IndexOf('=')
  if ($i -lt 1) { throw "ALAN=deger bekleniyor: $p" }
  , @($p.Substring(0, $i).Trim(), $p.Substring($i + 1).Trim())
}
foreach ($p in $Set) {
  $kv = Split-Pair $p
  if ($kv[0] -in 'gates', 'files', 'events', 'key', 'created') { throw "Bu alan -Set ile degistirilemez: $($kv[0])" }
  if ("$($st[$kv[0]])" -ne $kv[1]) { $st.events += [ordered]@{ t = $now; text = "$($kv[0]) = $($kv[1])" } }
  $st[$kv[0]] = $kv[1]
}
foreach ($p in $File) { $kv = Split-Pair $p; $st.files[$kv[0]] = $kv[1] }
if ($Gate -gt 0) {
  $st.gates["$Gate"] = $now
  $st.events += [ordered]@{ t = $now; text = "Onay Kapisi $Gate onaylandi" }
}
if ($Event) { $st.events += [ordered]@{ t = $now; text = $Event } }
$st.updated = $now
[System.IO.File]::WriteAllText($path, ($st | ConvertTo-Json -Depth 6), (New-Object Text.UTF8Encoding $false))
"WORKDIR=$dir"
Get-Content -Raw -Encoding UTF8 $path
