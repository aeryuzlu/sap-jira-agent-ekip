# Sinif metodu include adini uretir (SAP'ye dokunmaz): <SINIF, 30 karaktere '=' ile doldurulur> + CM + <3 haneli 36'lik sira>.
# Sira no TMDIR-METHODINDX'ten gelir:  se16n_read: TMDIR | CLASSNAME=<SINIF> | CLASSNAME,METHODINDX,METHODNAME
# Ornek: cm_include.ps1 -Class ZCL_MM_HUMANIST -Index 1   ->  ZCL_MM_HUMANIST===============CM001
# Cikan ad se38_read.vbs'e verilir. Diger sinif include'lari: -Part CU (public bolum), CO (protected), CI (private), CCDEF/CCIMP/CCMAC (yerel tanimlar)
param(
  [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9_/]{1,30}$')][string]$Class,
  [ValidateRange(1, 46655)][int]$Index = 0,
  [ValidateSet('', 'CU', 'CO', 'CI', 'CCDEF', 'CCIMP', 'CCMAC', 'CP')][string]$Part = ''
)
$base = $Class.ToUpperInvariant().PadRight(30, '=')
if ($Part) { "$base$Part"; exit 0 }
if ($Index -lt 1) { "DUR: -Index (TMDIR-METHODINDX) ya da -Part ver"; exit 2 }
$d = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ'; $n = $Index; $s = ''
do { $s = $d[$n % 36] + $s; $n = [Math]::Floor($n / 36) } while ($n -gt 0)
"$base" + 'CM' + $s.PadLeft(3, '0')
