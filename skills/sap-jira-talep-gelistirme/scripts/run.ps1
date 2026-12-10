# SAP GUI Scripting adimini calistirir: lib.vbs + grid.vbs + adim dosyasi birlestirilir.
# Ornek: & run.ps1 -Sys TSQ -Step se38_read.vbs -A "ZMM_P_0030_I02","C:\temp\x.abap"
# Adim dosyalari UTF-8 okunur, cscript icin ANSI (cp1254) yazilir -> Turkce baslik metinleri korunur.
param(
  [Parameter(Mandatory)][ValidateSet('TSD','TSQ','YSP')][string]$Sys,   # YSP: eski sistem, yalnizca okuma adimlari
  [Parameter(Mandatory)][string]$Step,
  [string[]]$A = @(),
  [switch]$NoIcon,  # pencereyi kucultme (STMS import gibi modal onay gerektiren adimlar icin)
  [ValidatePattern('^[A-Za-z0-9-]*$')][string]$Key = ''   # Jira no (or. TILES-1500): paralel Claude oturumlari ayri SAP oturumu kullanir
)
$d = Split-Path $MyInvocation.MyCommand.Path
$sfx = if ($Key) { "_$Key" } else { '' }
$stepPath = if (Test-Path $Step) { $Step } else { Join-Path $d $Step }
# YSP eski sistemdir: yalnizca skill klasorundeki salt-okuma adimlari calisir (TILES-740).
if ($Sys -eq 'YSP' -and ((Split-Path $stepPath -Leaf) -notin @('se38_read.vbs','se16n_read.vbs','close_session.vbs') -or (Split-Path (Resolve-Path $stepPath)) -ne $d)) {
  "DUR: YSP'de yalnizca se38_read / se16n_read / close_session calistirilabilir ($Step reddedildi)"; exit 1
}
$code = (Get-Content -Raw -Encoding UTF8 "$d\lib.vbs") + "`r`n" + (Get-Content -Raw -Encoding UTF8 "$d\grid.vbs") + "`r`n" + (Get-Content -Raw -Encoding UTF8 $stepPath)
$tmp = Join-Path $env:TEMP "sapjira_run_$Sys$sfx.vbs"
Set-Content -Path $tmp -Value $code -Encoding Default
$env:SAPSYS = $Sys
$env:SAPJIRA_KEY = $Key
$env:SAPJIRA_RO = if ($Sys -eq 'YSP') { '1' } else { '' }
$env:NOICON = if ($NoIcon) { '1' } else { '' }
# cscript yonlendirilmis ciktiyi OEM kod sayfasiyla (cp857) yazar; ayni kodlamayla okunur ki
# Turkce karakterler bozulmasin. (//U bu cagri biciminde cikti vermiyor.)
$oem = [Text.Encoding]::GetEncoding([cultureinfo]::CurrentCulture.TextInfo.OEMCodePage)
$psi = New-Object System.Diagnostics.ProcessStartInfo 'cscript.exe'
$psi.Arguments = (@('//nologo', $tmp) + $A | ForEach-Object { '"' + ($_ -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1') + '"' }) -join ' '
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.StandardOutputEncoding = $oem
$psi.StandardErrorEncoding = $oem
$p = [System.Diagnostics.Process]::Start($psi)
$errTask = $p.StandardError.ReadToEndAsync()
while ($null -ne ($l = $p.StandardOutput.ReadLine())) { $l }
$p.WaitForExit()
if ($errTask.Result) { $errTask.Result.TrimEnd() }
$rc = $p.ExitCode
# cscript, VBScript calisma zamani hatasinda (or. "The control could not be found by id") hata metnini
# stderr'e yazar ama cikis kodunu 0 birakir. Adim yarida kalmistir; basari sayilmasin.
if ($rc -eq 0 -and $errTask.Result -and $errTask.Result.Trim()) { "DUR: adim calisma zamani hatasiyla yarida kaldi (cikis kodu 1 yapildi)"; $rc = 1 }
& cscript //nologo "$d\save_fp.vbs" $Sys $Key
exit $rc
