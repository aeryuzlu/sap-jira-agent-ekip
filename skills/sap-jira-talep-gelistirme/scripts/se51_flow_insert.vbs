' se51_flow_insert.vbs <PROGRAM> <DYNNR> <SATIR> <BEKLENEN_ONCEKI_SATIR> <EKLENECEK_METIN> <REQUEST>
' SE51 akis mantigina tek satir ekler: EKLENECEK_METIN, SATIR numarali satirin ONUNE girer.
' Once SATIR-1 satirinin (bas/son bosluk yok sayilarak) BEKLENEN_ONCEKI_SATIR oldugunu dogrular; tutmazsa
' hicbir sey degistirmeden DUR (cikis 2). Sonra ekrani aktive eder (Ctrl+F3) ve transport sorusuna REQUEST girer.
' TILES-471'de yazildi (ekran 0350, MODULE tc_sg2_act_pbo).
' DIKKAT: argumanlarda cift tirnak kullanma (cscript'e \" olarak gecer, argumanlar kayar). Yorum gerekiyorsa ekleme.
prog = ARGS(0) : dyn = ARGS(1) : lineNo = CLng(ARGS(2)) : want = Trim(ARGS(3)) : txt = ARGS(4) : req = ARGS(5)
Tcode "SE51"
SetField "wnd[0]/usr/ctxtRS37A-DYNPROG", prog
SetField "wnd[0]/usr/ctxtFELD-DYNNR", dyn
S.findById("wnd[0]/usr/radRS37A-FUNLS").select
S.findById("wnd[0]/usr/btnAENDERN").press
WaitIdle
If HasWnd(1) <> "" Then WScript.Echo "DUR: degistirme acilirken popup: " & HasWnd(1) : Dump S.findById("wnd[1]/usr"), 0 : WScript.Quit 3
title = S.findById("wnd[0]").Text
WScript.Echo "baslik: " & title
If InStr(title, "Change") = 0 And InStr(title, "Değiştir") = 0 Then WScript.Echo "DUR: degistirme modunda degil" : WScript.Quit 3
Set E = S.findById("wnd[0]/usr/tabsBS_TABSTR_CONTROL/tabpLS/ssubBS_TABSTR_CONTROL_SUB:SAPLWBSCREEN:2161/subEDITORSUBSCREEN:SAPLEDITOR_START:8430/cntlEDITOR/shellcont/shell")
n = E.GetLineCount
If lineNo < 2 Or lineNo > n Then WScript.Echo "DUR: satir " & lineNo & " gecersiz (toplam " & n & ")" : WScript.Quit 2
If Trim(E.GetLineText(lineNo - 1)) <> want Then WScript.Echo "DUR: satir " & (lineNo - 1) & " beklenen [" & want & "] bulunan [" & Trim(E.GetLineText(lineNo - 1)) & "]" : WScript.Quit 2
If InStr(UCase(E.GetLineText(lineNo)), UCase(Trim(txt))) > 0 Then WScript.Echo "DUR: satir zaten var" : WScript.Quit 2
E.InsertText txt & vbCrLf, lineNo, 1
WScript.Echo "eklendi; yeni satir sayisi=" & E.GetLineCount
For i = lineNo - 1 To lineNo + 1 : WScript.Echo "  " & i & ": " & E.GetLineText(i) : Next
' aktivasyon
S.findById("wnd[0]").sendVKey 27
WaitIdle : WScript.Sleep 1500
For k = 1 To 4
  t = HasWnd(1)
  If t = "" Then Exit For
  WScript.Echo "POPUP: " & t
  If InStr(t, "transport") > 0 Then
    SetField "wnd[1]/usr/ctxtKO008-TRKORR", req
    WScript.Echo "REQUEST=" & S.findById("wnd[1]/usr/ctxtKO008-TRKORR").Text
    S.findById("wnd[1]/tbar[0]/btn[0]").press
  Else
    Dump S.findById("wnd[1]"), 0 : WScript.Echo "DUR: beklenmeyen popup" : WScript.Quit 3
  End If
  WaitIdle : WScript.Sleep 1500
Next
Status
If S.findById("wnd[0]/sbar").MessageType = "E" Then WScript.Echo "DUR: hata mesaji" : WScript.Quit 2
