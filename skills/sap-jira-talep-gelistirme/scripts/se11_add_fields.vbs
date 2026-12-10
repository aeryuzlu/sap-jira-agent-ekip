' se11_add_fields.vbs <YAPI> <alan_dosyasi(UTF-8)> <REQUEST | NEW:aciklama>
' Bir DDIC yapisinin SONUNA alan ekler, miktar/para referanslarini girer ve aktive eder.
' Alan dosyasi: her satir  ALAN;VERI_OGESI;REF_TABLO;REF_ALAN   (referans gerekmiyorsa son iki kolon bos)
' 4. arguman "TAB" ise yapi yerine seffaf tablo (SE11 Database table; alan tablosu alt ekrani 2201, veri ogesi kolonu 3). TILES-471.
' REQUEST "NEW:<aciklama>" ise yeni workbench request acilir ve numarasi "REQUEST=TSDK..." diye yazilir.
struct = ARGS(0) : fieldF = ARGS(1) : req = ARGS(2)
isTab = False : If ARGS.Count > 3 Then isTab = (UCase(ARGS(3)) = "TAB")
Set st = CreateObject("ADODB.Stream")
st.Type = 2 : st.Charset = "utf-8" : st.Open : st.LoadFromFile fieldF
raw = Replace(st.ReadText, vbCrLf, vbLf) : st.Close
raw = Trim(raw)
Do While Right(raw, 1) = vbLf : raw = Trim(Left(raw, Len(raw) - 1)) : Loop   ' sondaki bos satirlar
rowsIn = Split(raw, vbLf)
If isTab Then
  For Each l In rowsIn
    f = Split(l, ";")
    If UBound(f) >= 2 Then If Trim(f(2)) <> "" Then WScript.Echo "DUR: tablo modunda referans alani desteklenmiyor: " & f(0) : WScript.Quit 2
  Next
End If

Tcode "SE11"
If isTab Then
  S.findById("wnd[0]/usr/radRSRD1-TBMA").Select
  SetField "wnd[0]/usr/ctxtRSRD1-TBMA_VAL", struct
Else
  S.findById("wnd[0]/usr/radRSRD1-DDTYPE").Select
  SetField "wnd[0]/usr/ctxtRSRD1-DDTYPE_VAL", struct
End If
S.findById("wnd[0]/usr/btnPUSHEDIT").press
WaitIdle
If HasWnd(1) <> "" Then WScript.Echo "DUR: popup: " & HasWnd(1) : Dump S.findById("wnd[1]/usr"), 0 : WScript.Quit 3
If InStr(S.findById("wnd[0]").Text, "Change") = 0 Then WScript.Echo "DUR: degistirme modu yok: " & S.findById("wnd[0]").Text : WScript.Quit 3

P = "wnd[0]/usr/tabsTAB_STRIP/tabpDEF/ssubTS_SCREEN:SAPLSD41:2301/"
cRoll = 2
If isTab Then P = "wnd[0]/usr/tabsTAB_STRIP/tabpDEF/ssubTS_SCREEN:SAPLSD41:2201/" : cRoll = 3   ' tablo: 1 Key, 2 Initial values, 3 veri ogesi
cnt = CLng(S.findById(P & "txtTC0_SEC-COUNT").Text)
WScript.Echo "mevcut alan sayisi: " & cnt
' mevcut alan adlariyla cakisma kontrolu icin tum listeyi tara
existing = ";"
pos = 0
Do While pos < cnt
  S.findById(P & "tblSAPLSD41TC0").VerticalScrollbar.Position = pos
  Set T = S.findById(P & "tblSAPLSD41TC0")
  For r = 0 To T.VisibleRowCount - 1
    If pos + r < cnt Then existing = existing & UCase(Trim(T.GetCell(r, 0).Text)) & ";"
  Next
  pos = pos + T.VisibleRowCount
Loop
For Each l In rowsIn
  f = Split(l, ";")
  If InStr(existing, ";" & UCase(Trim(f(0))) & ";") > 0 Then WScript.Echo "DUR: " & f(0) & " yapida zaten var" : WScript.Quit 2
Next

top = cnt - 5 : If top < 0 Then top = 0
S.findById(P & "tblSAPLSD41TC0").VerticalScrollbar.Position = top
Set T = S.findById(P & "tblSAPLSD41TC0")
first = cnt - top
If T.GetCell(first, 0).Text <> "" Or (first > 0 And T.GetCell(first - 1, 0).Text = "") Then WScript.Echo "DUR: ilk bos satir bulunamadi" : WScript.Quit 2
k = 0
For Each l In rowsIn
  f = Split(l, ";")
  T.GetCell(first + k, 0).Text = Trim(f(0))
  T.GetCell(first + k, cRoll).Text = Trim(f(1))
  k = k + 1
Next
S.findById("wnd[0]").sendVKey 0
WaitIdle
Status

' referanslar (tablo modunda referans sekmesi henuz dogrulanmadi: referans istenmisse yukarida DUR verildi)
If isTab Then
  k = UBound(rowsIn) + 1
Else
S.findById("wnd[0]/usr/tabsTAB_STRIP/tabpREFF").Select
R = "wnd[0]/usr/tabsTAB_STRIP/tabpREFF/ssubTS_SCREEN:SAPLSD41:2103/tblSAPLSD41TC0"
S.findById(R).VerticalScrollbar.Position = top
Set T = S.findById(R)
k = 0
For Each l In rowsIn
  f = Split(l, ";")
  If UBound(f) >= 3 Then
    If Trim(f(2)) <> "" Then
      If UCase(T.GetCell(first + k, 0).Text) <> UCase(Trim(f(0))) Then WScript.Echo "DUR: referans satiri kaydi" : WScript.Quit 2
      T.GetCell(first + k, 4).Text = Trim(f(2))
      T.GetCell(first + k, 5).Text = Trim(f(3))
    End If
  End If
  k = k + 1
Next
S.findById("wnd[0]").sendVKey 0
WaitIdle
End If
S.findById("wnd[0]/usr/tabsTAB_STRIP/tabpDEF").Select
S.findById(P & "tblSAPLSD41TC0").VerticalScrollbar.Position = top
Set T = S.findById(P & "tblSAPLSD41TC0")
For r = first To first + k - 1
  WScript.Echo "  " & T.GetCell(r, 0).Text & " | " & T.GetCell(r, 2).Text & " | " & T.GetCell(r, 3).Text & " " & T.GetCell(r, 4).Text & "," & T.GetCell(r, 5).Text & " | " & T.GetCell(r, 7).Text
Next

' aktivasyon + transport
S.findById("wnd[0]").sendVKey 27
WaitIdle : WScript.Sleep 1500
For n = 1 To 5
  t = HasWnd(1)
  If t = "" Then Exit For
  WScript.Echo "POPUP: " & t
  If t = "Prompt for transportable workbench request" Then
    If Left(req, 4) = "NEW:" Then
      S.findById("wnd[1]/tbar[0]/btn[8]").press
      WaitIdle
      SetField "wnd[2]/usr/txtKO013-AS4TEXT", Mid(req, 5)
      S.findById("wnd[2]/tbar[0]/btn[0]").press
      WaitIdle
    Else
      SetField "wnd[1]/usr/ctxtKO008-TRKORR", req
    End If
    WScript.Echo "REQUEST=" & S.findById("wnd[1]/usr/ctxtKO008-TRKORR").Text & " (" & S.findById("wnd[1]/usr/txtKO008-AS4TEXT").Text & ")"
    S.findById("wnd[1]/tbar[0]/btn[0]").press
  ElseIf t = "Warning during activation" Then
    S.findById("wnd[1]/usr/btnSPOP-OPTION2").press   ' log gosterme
    WScript.Echo "  (aktivasyon uyarili; log icin SE11 > Utilities > Activation log)"
  Else
    Dump S.findById("wnd[1]"), 0 : WScript.Echo "DUR: beklenmeyen popup" : WScript.Quit 3
  End If
  WaitIdle : WScript.Sleep 1500
Next
Status
On Error Resume Next
WScript.Echo "Durum: " & S.findById("wnd[0]/usr/txtRSDXX-TXTSAVSTAT").Text
