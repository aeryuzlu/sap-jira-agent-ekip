' se93_create.vbs <TCODE> <KISA_METIN> <PROGRAM> <PAKET> <REQUEST>
' SE93'te rapor islem kodu (program + secim ekrani 1000, SAP GUI for Windows) yaratir ve kaydeder (TILES-815).
' Islem kodu zaten varsa DUR (cikis 2). Kisa metinde Turkce karakter gerekiyorsa VBScript ChrW ile degil, arguman
' olarak ASCII ver; SE93'te sonradan elle duzeltilebilir. Basarida TCODE=<kod> yazar.
tc = UCase(ARGS(0)) : txt = ARGS(1) : prog = UCase(ARGS(2)) : pkg = UCase(ARGS(3)) : req = UCase(ARGS(4))
Tcode "SE93"
SetField "wnd[0]/usr/ctxtTSTC-TCODE", tc
S.findById("wnd[0]/usr/btn%#AUTOTEXT003").press
WaitIdle : WScript.Sleep 1000
If HasWnd(1) <> "Create Transaction" Then
  Status
  WScript.Echo "DUR: 'Create Transaction' penceresi acilmadi (islem kodu var olabilir): " & HasWnd(1)
  WScript.Quit 2
End If
SetField "wnd[1]/usr/txtTSTCT-TTEXT", txt
S.findById("wnd[1]/usr/subTTYPE:SAPLSEUK:0302/radRSSTCD-S_REPORT").select
S.findById("wnd[1]/tbar[0]/btn[0]").press
WaitIdle : WScript.Sleep 1000
If InStr(S.findById("wnd[0]").Text, "Create Report Transaction") = 0 Then WScript.Echo "DUR: ekran beklenen degil: " & S.findById("wnd[0]").Text : WScript.Quit 3
If S.findById("wnd[0]/usr/txtTSTC-TCODE").Text <> tc Then WScript.Echo "DUR: islem kodu farkli" : WScript.Quit 2
SetField "wnd[0]/usr/ctxtTSTC-PGMNA", prog
SetField "wnd[0]/usr/txtTSTC-DYPNO", "1000"
S.findById("wnd[0]/usr/subCLASSIFICATION:SAPLSEUK:0370/chkTSTCC-S_WIN32").Selected = True
S.findById("wnd[0]/tbar[0]/btn[11]").press
WaitIdle : WScript.Sleep 1500
For k = 1 To 6
  w = 0
  For n = 3 To 1 Step -1
    If HasWnd(n) <> "" Then w = n : Exit For
  Next
  If w = 0 Then Exit For
  W_ = "wnd[" & w & "]" : t = HasWnd(w)
  WScript.Echo "POPUP " & w & ": " & t
  If InStr(t, "Object Directory") > 0 Then
    SetField W_ & "/usr/ctxtKO007-L_DEVCLASS", pkg
    S.findById(W_ & "/tbar[0]/btn[0]").press
  ElseIf InStr(LCase(t), "transport") > 0 Then
    SetField W_ & "/usr/ctxtKO008-TRKORR", req
    S.findById(W_ & "/tbar[0]/btn[0]").press
  Else
    Dump S.findById(W_), 0 : WScript.Echo "DUR: beklenmeyen popup" : WScript.Quit 3
  End If
  WaitIdle : WScript.Sleep 1500
Next
Status
If S.findById("wnd[0]/sbar").MessageType = "E" Then WScript.Echo "DUR: hata mesaji" : WScript.Quit 2
If InStr(S.findById("wnd[0]/sbar").Text, tc) = 0 Then WScript.Echo "DUR: kayit mesaji gorulmedi" : WScript.Quit 2
WScript.Echo "TCODE=" & tc
