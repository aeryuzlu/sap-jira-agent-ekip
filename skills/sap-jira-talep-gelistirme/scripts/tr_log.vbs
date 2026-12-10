' tr_log.vbs <REQUEST>
' Salt okuma. SE01'de request'in transport log ozetini yazar: export adimlari ve hedef sistemdeki
' (TSQ) import adimlari, her biri "(RC) durum" ile. Import RC 8+ oldugunda kullaniciya gosterilecek log budur.
' TSD'de de TSQ'da da calisir.
req = ARGS(0)
Tcode "SE01"
B = "wnd[0]/usr/tabsMAINTABSTRIP/tabpTSSN/ssubCOMMONSUBSCREEN:RDDM0001:0210/"
SetField B & "ctxtTRDYSE01SN-TR_TRKORR", req
S.findById(B & "btn%#AUTOTEXT032").press
WaitIdle
If HasWnd(1) <> "" Then WScript.Echo "DUR: popup: " & HasWnd(1) : Status : WScript.Quit 3
If InStr(S.findById("wnd[0]").Text, "Log") = 0 Then WScript.Echo "DUR: log ekrani acilmadi: " & S.findById("wnd[0]").Text : Status : WScript.Quit 2
rows = ListRows(150)
n = 0 : maxRc = -1
Set re = New RegExp
re.Pattern = "\((\d+)\)"
For r = 0 To 150
  If rows(r) <> "" Then
    WScript.Echo rows(r)
    n = n + 1
    If re.Test(rows(r)) Then
      v = CInt(re.Execute(rows(r))(0).SubMatches(0))
      If v > maxRc Then maxRc = v
    End If
  End If
Next
WScript.Echo "SATIR=" & n & " MAX_RC=" & maxRc
Tcode "SE01"
