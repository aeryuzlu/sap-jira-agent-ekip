# Geri alma plani uretir (SAP'ye dokunmaz): TSD'deki GUNCEL kaynagi, degisiklikten ONCEKI orijinale dondurur.
# Degisen bolgeyi (ilk farkli satirdan son farkli satira) tek @@REPLACE bloguyla orijinal icerikle degistirir.
# Uretilen plani bellekte uygulayip orijinalle birebir ayni sonucu verdigini dogrular; tutmazsa plan yazmaz.
# Ornek: & make_rollback_plan.ps1 -Current "$w\I02_simdi.abap" -Original "$w\I02_orig.abap" -OutFile "$w\I02_geri_al.txt"
# Sonra: se38_apply.vbs <PROGRAM> <plan> -> se38_check -> se38_activate (normal onay kapilariyla).
param(
  [Parameter(Mandatory)][string]$Current,    # se38_read ile SIMDI indirilen kaynak (UTF-16)
  [Parameter(Mandatory)][string]$Original,   # degisiklikten once indirilen kaynak (UTF-16)
  [Parameter(Mandatory)][string]$OutFile     # edit plani (UTF-8)
)
$cur = [System.IO.File]::ReadAllLines($Current, [Text.Encoding]::Unicode)
$org = [System.IO.File]::ReadAllLines($Original, [Text.Encoding]::Unicode)
$pre = 0
while ($pre -lt $cur.Count -and $pre -lt $org.Count -and $cur[$pre] -ceq $org[$pre]) { $pre++ }
if ($pre -eq $cur.Count -and $pre -eq $org.Count) { "FARK YOK: guncel kaynak orijinalle ayni, geri alinacak bir sey yok"; exit 0 }
$suf = 0
while ($suf -lt ($cur.Count - $pre) -and $suf -lt ($org.Count - $pre) -and $cur[$cur.Count - 1 - $suf] -ceq $org[$org.Count - 1 - $suf]) { $suf++ }
$a = $pre + 1                    # guncel kaynakta degisen ilk satir (1 tabanli)
$b = $cur.Count - $suf           # guncel kaynakta degisen son satir
[string[]]$blk = @(if ($org.Count - $suf -gt $pre) { $org[$pre..($org.Count - $suf - 1)] })

$plan = New-Object System.Collections.Generic.List[string]
$plan.Add("@@LINES $($cur.Count)")
# Sinir satirlari: degisen bolgenin hemen ustu ve hemen alti hala bekledigimiz gibi mi?
if ($pre -ge 1 -and $cur[$pre - 1].Trim() -ne '') { $plan.Add("@@EXPECT $pre $($cur[$pre - 1].Trim())") }
if ($suf -ge 1 -and $cur[$b].Trim() -ne '') { $plan.Add("@@EXPECT $($b + 1) $($cur[$b].Trim())") }
# Silinecek araligin ilk ve son satiri da korunur (apply araclari korumasiz sinir satiri icin uyarir).
if ($b -ge $a) {
  foreach ($k in @($a, $b) | Select-Object -Unique) {
    if ($cur[$k - 1].Trim() -ne '') { $plan.Add("@@EXPECT $k $($cur[$k - 1].Trim())") }
  }
}
if ($b -ge $a) { $plan.Add("@@REPLACE $a $b") } else { $plan.Add("@@INSERT $a") }
$plan.AddRange([string[]]$blk)
$plan.Add('@@END')

# Kendi kendini dogrula
$sim = [System.Collections.Generic.List[string]]$cur
if ($b -ge $a) { $sim.RemoveRange($a - 1, $b - $a + 1) }
$sim.InsertRange($a - 1, [string[]]$blk)
$same = ($sim.Count -eq $org.Count)
if ($same) { for ($i = 0; $i -lt $org.Count; $i++) { if ($sim[$i] -cne $org[$i]) { $same = $false; break } } }
if (-not $same) { "DUR: uretilen plan orijinali vermiyor; plan yazilmadi"; exit 2 }

[System.IO.File]::WriteAllLines($OutFile, $plan, (New-Object Text.UTF8Encoding $false))
"OK geri alma plani: guncel satir $a-$b ($([Math]::Max(0, $b - $a + 1)) satir) -> orijinalden $($blk.Count) satir; sonuc $($org.Count) satir : $OutFile"
if ($b -ge $cur.Count) { "UYARI: degisiklik dosyanin son satirina kadar uzaniyor; se38_apply sonrasi satir sayisini kontrol et" }
