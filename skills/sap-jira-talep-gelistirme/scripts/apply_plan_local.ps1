# Edit planini SAP'ye dokunmadan, se38_read.vbs ile indirilen kaynagin YEREL kopyasina uygular.
# Kurallar se38_apply.vbs ile aynidir (once tum @@LINES/@@EXPECT, sonra dosya sirasiyla INSERT/REPLACE).
# Amac: sap-kod-review'a sonuc kodu vermek ve Onay Kapisi 2'de gercek diff'i gostermek.
# Ornek: & apply_plan_local.ps1 -Source "$env:TEMP\I02_tsd.abap" -Plan "$env:TEMP\plan.txt" -OutFile "$env:TEMP\I02_yeni.abap"
param(
  [Parameter(Mandatory)][string]$Source,   # se38_read ciktisi (UTF-16)
  [Parameter(Mandatory)][string]$Plan,     # edit plani (UTF-8)
  [Parameter(Mandatory)][string]$OutFile   # sonuc (UTF-16, kaynakla ayni kodlama)
)
$src = [System.Collections.Generic.List[string]]([System.IO.File]::ReadAllLines($Source, [Text.Encoding]::Unicode))
$pl = [System.IO.File]::ReadAllText($Plan, [Text.Encoding]::UTF8) -replace "`r`n", "`n" -split "`n"
$orig = $src.Count
$origLines = $src.ToArray()                                   # silinen satirlari gostermek icin degismeyen kopya
$guarded = New-Object System.Collections.Generic.HashSet[int] # @@EXPECT ile korunan satir numaralari
$warn = 0

# 1) dogrulama (orijinal kaynakta)
foreach ($ln in $pl) {
  if ($ln.StartsWith('@@LINES ')) {
    $want = [int]$ln.Substring(8).Trim()
    if ($want -ne $orig) { "DUR: satir sayisi $orig (plan $want)"; exit 2 }
  } elseif ($ln.StartsWith('@@EXPECT ')) {
    $rest = $ln.Substring(9); $sp = $rest.IndexOf(' ')
    $n = [int]$rest.Substring(0, $sp); $exp = $rest.Substring($sp + 1).Trim()
    if ($n -lt 1 -or $n -gt $orig) { "DUR: satir $n kaynakta yok (toplam $orig)"; exit 2 }
    if ($src[$n - 1].Trim() -ne $exp) { "DUR: satir $n beklenen [$exp] bulunan [$($src[$n - 1].Trim())]"; exit 2 }
    [void]$guarded.Add($n)
  }
}
"dogrulama OK"

# 2) uygulama (dosya sirasiyla; plan alttan yukari yazilmis olmali)
$i = 0; $lastPos = [int]::MaxValue
while ($i -lt $pl.Count) {
  $ln = $pl[$i]
  if ($ln.StartsWith('@@INSERT ') -or $ln.StartsWith('@@REPLACE ')) {
    $hdr = $ln; $blk = New-Object System.Collections.Generic.List[string]; $i++
    while ($i -lt $pl.Count -and $pl[$i] -ne '@@END') { $blk.Add($pl[$i]); $i++ }
    if ($i -ge $pl.Count) { "DUR: @@END eksik: $hdr"; exit 2 }
    if ($hdr.StartsWith('@@INSERT ')) {
      $a = [int]$hdr.Substring(9).Trim(); $b = $a - 1
    } else {
      $p = $hdr.Substring(10).Trim() -split '\s+'; $a = [int]$p[0]; $b = [int]$p[1]
    }
    if ($b -ge $lastPos) { "DUR: bloklar alttan yukari degil ($hdr, onceki blok satir $lastPos)"; exit 2 }
    $lastPos = $a
    if ($a -lt 1 -or $b -gt $orig -or $b -lt $a - 1) { "DUR: gecersiz satir araligi ($hdr, kaynak $orig satir)"; exit 2 }
    "$hdr -> $($blk.Count) satir"
    if ($b -ge $a) {
      # Silinen satirlari goster: REPLACE'in neyi kaldirdigi diff'e bakmadan da gorulsun.
      for ($k = $a; $k -le $b; $k++) { "  - ${k}: $($origLines[$k - 1])" }
      # Araligin ilk ve son satiri EXPECT ile korunmuyorsa uyar (bos satir EXPECT ile yazilamaz, atlanir).
      foreach ($k in @($a, $b) | Select-Object -Unique) {
        if ($origLines[$k - 1].Trim() -ne '' -and -not $guarded.Contains($k)) {
          "UYARI: $hdr araliginin sinir satiri $k @@EXPECT ile korunmuyor: [$($origLines[$k - 1].Trim())]"; $warn++
        }
      }
      $src.RemoveRange($a - 1, $b - $a + 1)
    }
    $src.InsertRange($a - 1, $blk)
  }
  $i++
}
[System.IO.File]::WriteAllLines($OutFile, $src, [Text.Encoding]::Unicode)
"OK $orig -> $($src.Count) satir : $OutFile"
if ($warn -gt 0) { "UYARI: $warn sinir satiri korumasiz. Yukaridaki silinen satirlari kontrol et; aralik dogruysa o satirlara @@EXPECT ekle." }
