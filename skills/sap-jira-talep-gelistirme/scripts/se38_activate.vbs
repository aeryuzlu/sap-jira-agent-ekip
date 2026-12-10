' se38_activate.vbs <REQUEST | NEW:aciklama> [ONEK]
' Acik editordeki programi aktive eder; transport sorulursa verilen request'i girer.
' "NEW:<aciklama>" ise yeni workbench request acar (se11_add_fields ile ayni kalip) ve "REQUEST=TSDK..." yazar.
' Birden cok inaktif obje varsa SAP "Inactive Objects for <kullanici>" listesi acar (TILES-815). ONEK verilmisse
' listedeki tum objeler o onekle basliyorsa hepsi secilip birlikte aktive edilir; baska obje varsa ya da ONEK yoksa DUR.
req = ARGS(0)
onek = ""
If ARGS.Count >= 2 Then onek = UCase(Trim(ARGS(1)))
S.findById("wnd[0]/tbar[1]/btn[27]").press
WScript.Sleep 2000
For k = 1 To 4
  t = HasWnd(1)
  If t = "" Then Exit For
  WScript.Echo "POPUP: " & t
  If InStr(t, "Inactive Objects") > 0 Then
    If onek = "" Then WScript.Echo "DUR: inaktif obje listesi acildi; ONEK argumani ver (listedeki objeleri kontrol et)" : WScript.Quit 3
    Set TBL = S.findById("wnd[1]/usr/tabsACT_TAB_STRIP/tabpTRANSPORT/ssubSCREEN_ACTIVATE:SAPLSEWORKINGAREA:0201/tblSAPLSEWORKINGAREAT_TRANSPORT")
    nSel = 0
    For r = 0 To TBL.VisibleRowCount - 1
      Set c = S.findById(TBL.Id & "/txtWORK_ITEMS-OBJ_NAME[2," & r & "]", False)
      nm = ""
      ' Bos satirlar alt cizgiyle dolu gelir
      If Not c Is Nothing Then nm = Trim(Replace(c.Text, "_", " ")) : If nm <> "" Then nm = Trim(c.Text)
      If nm <> "" Then
        If Left(UCase(nm), Len(onek)) <> onek Then WScript.Echo "DUR: listede onek disi obje var: " & nm : WScript.Quit 2
        ' TILES-471: tek obje listede onceden secili gelir; secili satira Selected=True hata veriyor
        If Not TBL.Rows.Item(CLng(r)).Selected Then TBL.Rows.Item(CLng(r)).Selected = True
        nSel = nSel + 1
        WScript.Echo "  secildi: " & nm
      End If
    Next
    If nSel = 0 Then WScript.Echo "DUR: listede obje bulunamadi" : WScript.Quit 2
    S.findById("wnd[1]/tbar[0]/btn[0]").press
  ElseIf t = "Prompt for transportable workbench request" Or InStr(t, "transport") > 0 Then
    If Left(req, 4) = "NEW:" Then
      S.findById("wnd[1]/tbar[0]/btn[8]").press
      WaitIdle
      If HasWnd(2) = "" Then WScript.Echo "DUR: yeni request penceresi acilmadi" : WScript.Quit 3
      SetField "wnd[2]/usr/txtKO013-AS4TEXT", Mid(req, 5)
      S.findById("wnd[2]/tbar[0]/btn[0]").press
      WaitIdle
    Else
      SetField "wnd[1]/usr/ctxtKO008-TRKORR", req
    End If
    WScript.Echo "REQUEST=" & S.findById("wnd[1]/usr/ctxtKO008-TRKORR").Text
    S.findById("wnd[1]/tbar[0]/btn[0]").press
  Else
    Dump S.findById("wnd[1]"), 0
    WScript.Echo "DUR: beklenmeyen popup" : WScript.Quit 3
  End If
  WaitIdle : WScript.Sleep 1500
Next
If HasWnd(1) <> "" Then WScript.Echo "DUR: popup hala acik: " & HasWnd(1) : WScript.Quit 3
Status
' Function Builder'da durum alani farkli (TILES-591)
Set stF = S.findById("wnd[0]/usr/txtSTATUS_TEXT", False)
If stF Is Nothing Then Set stF = S.findById("wnd[0]/usr/txtHEADER-FBFOOTLINE", False)
If stF Is Nothing Then WScript.Echo "DUR: durum alani bulunamadi" : WScript.Quit 2
st = stF.Text
WScript.Echo "Durum: " & st
' Aktivasyon basarisizsa adim gecmis sayilmasin
If S.findById("wnd[0]/sbar").MessageType = "E" Then WScript.Echo "DUR: aktivasyon hata mesaji verdi" : WScript.Quit 2
lc = LCase(st)
If lc = "" Or InStr(lc, "inactive") > 0 Or InStr(lc, "değil") > 0 Or InStr(lc, "pasif") > 0 Then WScript.Echo "DUR: program aktif degil (" & st & ")" : WScript.Quit 2
