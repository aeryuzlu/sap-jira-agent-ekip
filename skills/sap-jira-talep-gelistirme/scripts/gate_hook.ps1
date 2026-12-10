# PreToolUse hook (PowerShell / Bash araclari): SAP'ye YAZAN adim script'lerini onay kapisi olmadan engeller.
# Girdi: stdin'de hook JSON'u. Cikti: engellenecekse permissionDecision=deny JSON'u; aksi halde sessiz cikis 0.
#   se11_add_fields / se38_create / se38_textpool / se38_apply / se38_activate / se93_create -> Kapi 1 VE Kapi 2 onayi gerekir
#   se01_release / stms_import (DRY haric)       -> Kapi 3 onayi gerekir
# Kapi kaydi: state.ps1 -Key <JIRA> -Gate <n> (yalnizca kullanici o kapiyi onayladiktan sonra yazilir).
# Kapsam disi: talebe ozel gecici adim dosyalari ve Jira'ya yazan MCP cagrilari; onlar SKILL.md kurallarina baglidir.
$ErrorActionPreference = 'Stop'
function Deny([string]$why) {
  @{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; permissionDecision = 'deny'; permissionDecisionReason = $why } } |
    ConvertTo-Json -Depth 4 -Compress
  exit 0
}
try {
  $in = [Console]::In.ReadToEnd() | ConvertFrom-Json
  $cmd = [string]$in.tool_input.command
} catch { exit 0 }                      # okunamayan girdi: bu hook'un konusu degil
if ($cmd -notmatch 'run\.ps1') { exit 0 }

$need = @()
if ($cmd -match '(?i)\b(se11_add_fields|se38_create|se38_textpool|se38_apply|se38_activate|se93_create)\.vbs') { $need += 1, 2 }
if ($cmd -match '(?i)\bse01_release\.vbs') { $need += 3 }
if ($cmd -match '(?i)\bstms_import\.vbs' -and $cmd -notmatch '(?i)\bDRY\b') { $need += 3 }
if ($need.Count -eq 0) { exit 0 }       # okuma adimi
$need = $need | Sort-Object -Unique

if ($cmd -notmatch '(?i)-Key\s+[''"]?([A-Za-z0-9-]+)') {
  Deny "sap-jira kapi kontrolu: SAP'ye yazan adim -Key <Jira no> olmadan calistirilamaz; hangi talebin onayina bakilacagi belli degil."
}
$key = $Matches[1]
$state = Join-Path $env:USERPROFILE ".claude\sap-jira-work\$key\state.json"
if (-not (Test-Path $state)) {
  Deny "sap-jira kapi kontrolu: $key icin state.json yok. Once state.ps1 -Key $key ile talebi baslat; yazan adimlar Onay Kapisi $($need -join ', ') onayindan sonra calisir."
}
try { $st = Get-Content -Raw -Encoding UTF8 $state | ConvertFrom-Json } catch {
  Deny "sap-jira kapi kontrolu: $state okunamadi; elle kontrol et."
}
$missing = @($need | Where-Object { -not $st.gates."$_" })
if ($missing.Count -gt 0) {
  Deny "sap-jira kapi kontrolu: $key icin Onay Kapisi $($missing -join ', ') kayitli degil. Kullanicidan bu kapi(lar) icin acik onay al, sonra state.ps1 -Key $key -Gate <n> ile kaydet. Onay almadan -Gate yazma."
}
exit 0
