' se01_release.vbs <REQUEST>
' Request'in acik gorevlerini, sonra request'i serbest birakir ve export sonucunu bekler.
req = ARGS(0)
Sub OpenReq()
  Tcode "SE01"
  B = "wnd[0]/usr/tabsMAINTABSTRIP/tabpTSSN/ssubCOMMONSUBSCREEN:RDDM0001:0210/"
  SetField B & "ctxtTRDYSE01SN-TR_TRKORR", req
  S.findById(B & "btn%_AUTOTEXT028").press
  WaitIdle
End Sub
OpenReq
rows = ListRows(80)
For r = 0 To 80
  If rows(r) <> "" Then WScript.Echo r & ": " & rows(r)
Next
' gorevler: request satirindan sonraki "TSDK..." etiketleri (Modifiable olanlar)
Set U = S.findById("wnd[0]/usr")
tasks = ""
On Error Resume Next
For k = 0 To U.Children.Count - 1
  tx = U.Children(CInt(k)).Text
  If Left(tx, 4) = Left(req, 4) And Len(tx) = 10 And tx <> req Then tasks = tasks & U.Children(CInt(k)).Id & "=" & tx & ";"
Next
On Error GoTo 0
For Each tk In Split(tasks, ";")
  If tk <> "" Then
    p = Split(tk, "=")
    OpenReq
    lid = FindLabel(p(1))
    If lid <> "" Then
      S.findById(lid).SetFocus
      S.findById("wnd[0]").sendVKey 9
      WaitIdle : WScript.Sleep 2000
      If HasWnd(1) <> "" Then WScript.Echo "POPUP (gorev): " & HasWnd(1) : Dump S.findById("wnd[1]/usr"), 0 : WScript.Quit 3
      WScript.Echo "gorev " & p(1) & ": " & S.findById("wnd[0]/sbar").Text
    End If
  End If
Next
OpenReq
lid = FindLabel(req)
If lid = "" Then WScript.Echo "DUR: request satiri yok" : WScript.Quit 2
S.findById(lid).SetFocus
S.findById("wnd[0]").sendVKey 9
WaitIdle : WScript.Sleep 3000
If HasWnd(1) <> "" Then WScript.Echo "POPUP (request): " & HasWnd(1) : Dump S.findById("wnd[1]/usr"), 0 : WScript.Quit 3
' export sonucunu bekle
For tryN = 1 To 12
  Tcode "SE01"
  B = "wnd[0]/usr/tabsMAINTABSTRIP/tabpTSSN/ssubCOMMONSUBSCREEN:RDDM0001:0210/"
  SetField B & "ctxtTRDYSE01SN-TR_TRKORR", req
  S.findById(B & "btn%#AUTOTEXT032").press
  WaitIdle
  rows = ListRows(60) : expLine = ""
  For r = 0 To 60
    If InStr(rows(r), "Export |") = 1 Then expLine = rows(r)
  Next
  WScript.Echo tryN & ": " & expLine
  If expLine <> "" And InStr(expLine, "In process") = 0 Then Exit For
  WScript.Sleep 10000
Next
' Export RC: "(0)" beklenir; 4 kabul, 8+ veya okunamazsa dur (import'a gecilmesin)
If expLine = "" Or InStr(expLine, "In process") > 0 Then WScript.Echo "DUR: export bitmedi veya satir okunamadi: [" & expLine & "]" : WScript.Quit 2
Set re = New RegExp
re.Pattern = "\((\d+)\)"
If Not re.Test(expLine) Then WScript.Echo "DUR: export RC okunamadi: [" & expLine & "]; SE01 log'unu kontrol et" : WScript.Quit 2
expRc = CInt(re.Execute(expLine)(0).SubMatches(0))
WScript.Echo "EXPORT_RC=" & expRc
If expRc >= 8 Then WScript.Echo "DUR: export RC " & expRc & "; log'u kullaniciya goster" : WScript.Quit 2
