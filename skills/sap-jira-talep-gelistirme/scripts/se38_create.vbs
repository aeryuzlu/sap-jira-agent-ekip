' se38_create.vbs <PROGRAM> <BASLIK> <PAKET> <REQUEST | NEW:aciklama> [TIP]
' SE38'de yeni program yaratir: ozellikler -> paket -> transport. TIP: 1 (varsayilan, yurutulebilir) veya I (include; TILES-815).
' Program zaten varsa hicbir sey yapmadan DUR (cikis 2). Kaynak yazmaz; sonra se38_apply kullanilir.
' Beklenmeyen popup'ta ekran agacini yazar, DUR (cikis 3). Basarida REQUEST=<no> yazar.
prog = UCase(ARGS(0)) : title = ARGS(1) : pkg = UCase(ARGS(2)) : reqArg = ARGS(3)
progTyp = "1"
If ARGS.Count >= 5 Then progTyp = UCase(Trim(ARGS(4)))
If progTyp <> "1" And progTyp <> "I" Then WScript.Echo "DUR: program tipi 1 veya I olmali: " & progTyp : WScript.Quit 2

' Ayni programin yarim kalmis yaratma popup'lari aciksa kaldigi yerden devam et
devamMi = (InStr(HasWnd(1), "Attributes " & prog) > 0)
If Not devamMi And HasWnd(1) <> "" Then WScript.Echo "DUR: acik popup var: " & HasWnd(1) : WScript.Quit 3
If devamMi Then
  WScript.Echo "DEVAM: yarim kalan yaratma popup'lari"
  ' en ustteki popup'tan donguye gir
Else
Tcode "SE38"
SetField "wnd[0]/usr/ctxtRS38M-PROGRAMM", prog
S.findById("wnd[0]/usr/btnNEW").press
WaitIdle : WScript.Sleep 1000
t = HasWnd(1)
If InStr(t, "Attributes") = 0 And InStr(t, "zellik") = 0 Then
  Status
  WScript.Echo "DUR: ozellik popup'i acilmadi (program zaten var olabilir): " & t
  WScript.Quit 2
End If
If S.findById("wnd[1]/usr/txtRSAHD-FULLSTATUS").Text <> "New(Revised)" And InStr(S.findById("wnd[1]/usr/txtRSAHD-FULLSTATUS").Text, "New") = 0 And InStr(S.findById("wnd[1]/usr/txtRSAHD-FULLSTATUS").Text, "Yeni") = 0 Then
  WScript.Echo "DUR: program yeni degil: " & S.findById("wnd[1]/usr/txtRSAHD-FULLSTATUS").Text
  S.findById("wnd[1]/tbar[0]/btn[12]").press
  WScript.Quit 2
End If
End If
If HasWnd(2) = "" Then
SetField "wnd[1]/usr/txtRS38M-REPTI", title
S.findById("wnd[1]/usr/cmbTRDIR-SUBC").Key = progTyp
If S.findById("wnd[1]/usr/cmbTRDIR-SUBC").Key <> progTyp Then WScript.Echo "DUR: program tipi " & progTyp & " secilemedi" : WScript.Quit 2
S.findById("wnd[1]/tbar[0]/btn[0]").press
WaitIdle : WScript.Sleep 1500
End If

req = "" : created = False
For k = 1 To 8
  ' Popup'lar ust uste acilir (ozellik -> paket -> transport -> request); en ustteki islenir
  w = 0
  For n = 3 To 1 Step -1
    If HasWnd(n) <> "" Then w = n : Exit For
  Next
  If w = 0 Then Exit For
  W_ = "wnd[" & w & "]"
  t = HasWnd(w)
  WScript.Echo "POPUP " & w & ": " & t
  If InStr(t, "Exit Attribute Editing") > 0 Then
    ' Yarim kalan iptalin onayi: cikma (Hayir), ozelliklere don ve devam et
    S.findById(W_ & "/usr/btnBUTTON_2").press
  ElseIf InStr(t, "Object Directory") > 0 Then
    SetField W_ & "/usr/ctxtKO007-L_DEVCLASS", pkg
    S.findById(W_ & "/tbar[0]/btn[0]").press
  ElseIf InStr(LCase(t), "create request") > 0 Then
    SetField W_ & "/usr/txtKO013-AS4TEXT", Mid(reqArg, 5)
    S.findById(W_ & "/tbar[0]/btn[0]").press
  ElseIf InStr(LCase(t), "transport") > 0 Then
    If Left(reqArg, 4) = "NEW:" And Not created Then
      ' Onerilen (alakasiz olabilir) request'i kullanma: yeni request ac
      created = True
      S.findById(W_ & "/tbar[0]/btn[8]").press
    Else
      If Left(reqArg, 4) <> "NEW:" Then SetField W_ & "/usr/ctxtKO008-TRKORR", reqArg
      req = S.findById(W_ & "/usr/ctxtKO008-TRKORR").Text
      If req = "" Then WScript.Echo "DUR: request alani bos" : WScript.Quit 2
      S.findById(W_ & "/tbar[0]/btn[0]").press
    End If
  ElseIf InStr(t, "Attributes") > 0 And w = 1 Then
    ' Ust popup kapandi ama ozellikler acik kaldi: tekrar kaydet
    S.findById(W_ & "/tbar[0]/btn[0]").press
  Else
    Dump S.findById(W_), 0 : WScript.Echo "DUR: beklenmeyen popup" : WScript.Quit 3
  End If
  WaitIdle : WScript.Sleep 1500
Next
If HasWnd(1) <> "" Then Dump S.findById("wnd[1]"), 0 : WScript.Echo "DUR: popup hala acik" : WScript.Quit 3
Status
If S.findById("wnd[0]/sbar").MessageType = "E" Then WScript.Echo "DUR: hata mesaji" : WScript.Quit 2
WScript.Echo "EKRAN: " & S.findById("wnd[0]").Text
WScript.Echo "REQUEST=" & req
