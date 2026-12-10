# Program birikimi icin kaynak icerik karmasi (SAP'ye dokunmaz).
# se38_read.vbs ile indirilen include'larin SHA-256 karmasini _programlar\<ANA_PROGRAM>\kaynak-karma.json
# dosyasiyla karsilastirir (check) ya da oraya yazar (save). Satir sayisi ayni kalip icerigi degisen
# include'u da yakalar; analiz.md'deki bulgularin bayat olup olmadigi buna gore karar verilir.
# Ornek:
#   prog_hash.ps1 -Mode check -Program ZMM_P_0030 -Items "ZMM_P_0030_TOP=$w\TOP_tsd.abap","ZMM_P_0030_I02=$w\I02_tsd.abap"
#   prog_hash.ps1 -Mode save  -Program ZMM_P_0030 -Items "ZMM_P_0030_I02=$w\I02_tsd.abap" -Jira TILES-1500
# Cikis kodlari: 0 hepsi ayni (check) / yazildi (save), 3 en az bir include degisti ya da kayitta yok (check), 2 kullanim/dosya hatasi
param(
  [Parameter(Mandatory)][ValidateSet('check','save')][string]$Mode,
  [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9_/]+$')][string]$Program,
  [Parameter(Mandatory)][string[]]$Items,          # "INCLUDE_ADI=dosya yolu" (se38_read ciktisi, UTF-16)
  [string]$Jira = '',                               # save: karmayi yazan talep
  [string]$Root = (Join-Path $env:USERPROFILE '.claude\sap-jira-work\_programlar')
)
$dir = Join-Path $Root ($Program -replace '/', '_')
$file = Join-Path $dir 'kaynak-karma.json'
$utf8 = New-Object Text.UTF8Encoding $false

function Get-SourceHash([string]$path) {
  # Satir sonu ve satir sonundaki bosluk farklari karma'yi degistirmesin: her satirin sonu kirpilir,
  # dosya sonundaki bos satirlar atilir, satirlar LF ile birlestirilir.
  $lines = [System.IO.File]::ReadAllLines($path, [Text.Encoding]::Unicode) | ForEach-Object { $_.TrimEnd() }
  $n = @($lines).Count
  $last = $n - 1
  while ($last -ge 0 -and @($lines)[$last] -eq '') { $last-- }
  $body = if ($last -ge 0) { (@($lines)[0..$last]) -join "`n" } else { '' }
  $sha = [System.Security.Cryptography.SHA256]::Create()
  $hex = -join ($sha.ComputeHash($utf8.GetBytes($body)) | ForEach-Object { $_.ToString('x2') })
  [pscustomobject]@{ satir = $n; karma = $hex }
}

$cur = [ordered]@{}
foreach ($it in $Items) {
  $k = $it.IndexOf('=')
  if ($k -lt 1) { "DUR: -Items 'INCLUDE=dosya' biciminde olmali: $it"; exit 2 }
  $name = $it.Substring(0, $k).Trim().ToUpperInvariant(); $path = $it.Substring($k + 1).Trim()
  if (-not (Test-Path -LiteralPath $path)) { "DUR: dosya yok: $path"; exit 2 }
  $cur[$name] = Get-SourceHash $path
}

$saved = @{}
if (Test-Path -LiteralPath $file) {
  $j = [System.IO.File]::ReadAllText($file, $utf8) | ConvertFrom-Json
  foreach ($p in $j.PSObject.Properties) { $saved[$p.Name] = $p.Value }
}

if ($Mode -eq 'check') {
  if ($saved.Count -eq 0) { "KAYIT YOK: $file (bu program icin karma daha once yazilmamis; analiz.md varsa satir sayisiyla karsilastir, Faz 4'te save ile yaz)"; exit 3 }
  $changed = 0
  foreach ($name in $cur.Keys) {
    $c = $cur[$name]
    if (-not $saved.ContainsKey($name)) { "YENI    $name satir=$($c.satir) (kayitta yok)"; $changed++; continue }
    $s = $saved[$name]
    if ($s.karma -eq $c.karma) { "AYNI    $name satir=$($c.satir)" }
    else {
      $why = if ($s.satir -eq $c.satir) { "satir sayisi ayni ($($c.satir)), icerik farkli" } else { "satir $($s.satir) -> $($c.satir)" }
      "DEGISTI $name $why; son kayit: $($s.tarih) $($s.talep)"; $changed++
    }
  }
  foreach ($name in $saved.Keys) { if (-not $cur.Contains($name)) { "BAKILMADI $name (kayitta var, bu cagrida verilmedi)" } }
  if ($changed) { "SONUC: $changed include degismis ya da yeni; bu include'lara ait analiz.md bulgularini gecersiz say"; exit 3 }
  "SONUC: verilen include'larin hepsi kayitla ayni"; exit 0
}

# save: verilenleri gunceller, kayittaki diger include'lari korur
$out = [ordered]@{}
foreach ($name in ($saved.Keys | Sort-Object)) { $out[$name] = $saved[$name] }
foreach ($name in $cur.Keys) {
  $out[$name] = [ordered]@{ satir = $cur[$name].satir; karma = $cur[$name].karma; tarih = (Get-Date).ToString('yyyy-MM-dd'); talep = $Jira }
}
if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
[System.IO.File]::WriteAllText($file, ($out | ConvertTo-Json -Depth 4), $utf8)
"OK $($cur.Count) include yazildi: $file"
exit 0
