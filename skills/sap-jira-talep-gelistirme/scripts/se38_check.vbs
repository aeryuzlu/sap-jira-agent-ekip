' se38_check.vbs [PROGRAM] [satir_araligi_bas] [satir_araligi_son]
' PROGRAM yoksa: acik editorde sozdizimi kontrolu (Ctrl+F2) yapar (se38_apply'den hemen sonra).
' PROGRAM varsa: o programi SE38'de goruntuleme modunda acip kontrol eder (aktivasyondan sonra
'   ana programi kontrol etmek icin). Editorde kaydedilmemis degisiklik varsa popup cikar ve durur.
' Aralik verilirse o araliktaki mesajlari "YENI" diye isaretler (eski uyarilardan ayirmak icin).
lo = 0 : hi = 0 : prog = "" : o = 0
If ARGS.Count = 1 Or ARGS.Count = 3 Then prog = ARGS(0) : o = 1
If ARGS.Count >= 2 + o Then lo = CLng(ARGS(o)) : hi = CLng(ARGS(o + 1))
If prog <> "" Then
  Tcode "SE38"
  If HasWnd(1) <> "" Then WScript.Echo "DUR: editorden cikarken popup (kaydedilmemis degisiklik?): " & HasWnd(1) & "; once se38_activate calistir" : WScript.Quit 3
  SetField "wnd[0]/usr/ctxtRS38M-PROGRAMM", prog
  S.findById("wnd[0]/usr/btnSHOP").press
  WaitIdle
End If
S.findById("wnd[0]/tbar[1]/btn[26]").press
WaitIdle
WScript.Sleep 1500
Status
On Error Resume Next
Set G = Nothing
Set G = S.findById("wnd[0]/shellcont/shell/shellcont[1]/shell")
If G Is Nothing Then WScript.Echo "Sonuc listesi yok -> sozdizimi hatasi yok" : WScript.Quit 0
On Error GoTo 0
errs = 0 : warns = 0 : cur = ""
For r = 0 To G.RowCount - 1
  t = G.GetCellValue(r, "MSGTYPE")
  If t <> "" Then
    cur = t : lineNo = G.GetCellValue(r, "LINE")
    If InStr(t, "Error") > 0 Or InStr(t, "Hata") > 0 Then errs = errs + 1 Else warns = warns + 1
  Else
    tag = ""
    If lo > 0 And IsNumeric(lineNo) Then
      If CLng(lineNo) >= lo And CLng(lineNo) <= hi Then tag = " <<YENI"
    End If
    If InStr(cur, "Error") > 0 Or InStr(cur, "Hata") > 0 Or tag <> "" Then WScript.Echo cur & " satir " & lineNo & ": " & G.GetCellValue(r, "TEXT") & tag
  End If
Next
WScript.Echo "OZET: hata=" & errs & " uyari=" & warns
If errs > 0 Then WScript.Quit 4
