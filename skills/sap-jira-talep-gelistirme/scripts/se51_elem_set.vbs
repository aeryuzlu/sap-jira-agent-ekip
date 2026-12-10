' se51_elem_set.vbs <PROGRAM> <DYNNR> <ALT_SEKME> <KOLON_NO> <ALAN=DEGER;ALAN2=DEGER> <REQUEST>
' SE51 eleman listesinde (degistirme modu) verilen alt sekmede, adi ALAN olan satirin KOLON_NO hucresine DEGER yazar,
' ekrani aktive eder ve transport sorusuna REQUEST girer. Alan bulunamazsa ya da hucre yazilamazsa hicbir sey
' kaydetmeden DUR (cikis 2).
' Alt sekmeler (TSD, TILES-471): tabpFL General, tabpTX Texts/I/O Templates, tabpFM Special, tabpEF Display,
'   tabpMG Mod. Groups/Functions (10 Entry help, 13 Function code), tabpCM References (4 Search Help, 5 Reference field).
' Kolon 2 = Name. Ornek: ZMM_CHG_MAIN 0200 tabpCM 4 "GV_MATNR_INPUT=MAT1;GV_BILESEN_INPUT=MAT1" TSDK...
' DIKKAT: argumanlarda cift tirnak kullanma.
prog = ARGS(0) : dyn = ARGS(1) : subT = ARGS(2) : col = CInt(ARGS(3)) : pairs = Split(ARGS(4), ";") : req = ARGS(5)
Tcode "SE51"
SetField "wnd[0]/usr/ctxtRS37A-DYNPROG", prog
SetField "wnd[0]/usr/ctxtFELD-DYNNR", dyn
S.findById("wnd[0]/usr/radRS37A-FUNFL").select
S.findById("wnd[0]/usr/btnAENDERN").press
WaitIdle
If HasWnd(1) <> "" Then WScript.Echo "DUR: degistirme acilirken popup: " & HasWnd(1) : Dump S.findById("wnd[1]/usr"), 0 : WScript.Quit 3
title = S.findById("wnd[0]").Text
If InStr(title, "Change") = 0 And InStr(title, "Değiştir") = 0 Then WScript.Echo "DUR: degistirme modunda degil: " & title : WScript.Quit 3
B = "wnd[0]/usr/tabsBS_TABSTR_CONTROL/tabpFL/ssubBS_TABSTR_CONTROL_SUB:SAPLWBSCREEN:2179/tabsFL_TABSTR_CONTROL/" & subT
S.findById(B).Select
WaitIdle
Set T = Nothing : FindTc S.findById(B)
If T Is Nothing Then WScript.Echo "DUR: tablo kontrolu yok" : WScript.Quit 2
tid = T.Id
WScript.Echo "kolon: " & T.Columns(CInt(col)).Title
For Each pr In pairs
  fn = UCase(Trim(Split(pr, "=")(0))) : vl = Trim(Split(pr, "=")(1))
  found = False
  total = T.RowCount : pos = 0
  Do While pos < total And Not found
    Set T = S.findById(tid)
    T.VerticalScrollbar.Position = pos : WaitIdle
    Set T = S.findById(tid)
    For r = 0 To T.VisibleRowCount - 1
      If pos + r >= total Then Exit For
      If UCase(Trim(T.GetCell(r, 2).Text)) = fn Then
        Set c = T.GetCell(r, col)
        If Not c.Changeable Then WScript.Echo "DUR: " & fn & " hucresi yazilamaz" : WScript.Quit 2
        WScript.Echo fn & ": [" & c.Text & "] -> [" & vl & "]"
        c.Text = vl
        found = True : Exit For
      End If
    Next
    pos = pos + T.VisibleRowCount
  Loop
  If Not found Then WScript.Echo "DUR: alan bulunamadi: " & fn : WScript.Quit 2
  S.findById("wnd[0]").sendVKey 0 : WaitIdle
  If S.findById("wnd[0]/sbar").MessageType = "E" Then WScript.Echo "DUR: " & S.findById("wnd[0]/sbar").Text : WScript.Quit 2
  Set T = S.findById(tid)
Next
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

Sub FindTc(o)
  Dim k
  On Error Resume Next
  If o.Type = "GuiTableControl" Then Set T = o : Exit Sub
  If o.ContainerType Then
    For k = 0 To o.Children.Count - 1
      If T Is Nothing Then FindTc o.Children(CInt(k))
    Next
  End If
End Sub
