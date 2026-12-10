' st22_read.vbs [LIST | <satir_no>] [max_satir] [GUN]
' Salt okuma. ST22'de bugunun/dunun dump'larini okur (tum kullanicilar; kendi dump'ini UNAME kolonundan sec).
'   LIST (varsayilan) : dump listesini yazar (no | tarih | saat | kullanici | hata | exception | program)
'   <satir_no>        : listedeki o satirin uzun metnini yazar (max_satir kadar; varsayilan 400)
'   GUN               : TODAY (varsayilan) veya YESTERDAY
' Ornek: -A "LIST"      -A "0","600"      -A "2","400","YESTERDAY"
mode = "LIST" : maxL = 400 : gun = "TODAY"
If ARGS.Count > 0 Then mode = UCase(ARGS(0))
If ARGS.Count > 1 Then If ARGS(1) <> "-" Then maxL = CLng(ARGS(1))
If ARGS.Count > 2 Then gun = UCase(ARGS(2))

Tcode "ST22"
If gun = "YESTERDAY" Then
  S.findById("wnd[0]/usr/btnYESTERD").press
Else
  S.findById("wnd[0]/usr/btnTODAY").press
End If
WaitIdle
Set G = FindGrid(S.findById("wnd[0]"))
If G Is Nothing Then WScript.Echo "DUMP=0 (" & S.findById("wnd[0]/sbar").Text & ")" : WScript.Quit 0

If mode = "LIST" Then
  For r = 0 To G.RowCount - 1
    If r Mod 20 = 0 Then G.FirstVisibleRow = r
    WScript.Echo r & " | " & G.GetCellValue(r, "DATUM") & " | " & G.GetCellValue(r, "UZEIT") & " | " & G.GetCellValue(r, "UNAME") & " | " & _
                 G.GetCellValue(r, "ERRORID") & " | " & G.GetCellValue(r, "REXCEPTION") & " | " & G.GetCellValue(r, "GPROGRAM")
  Next
  WScript.Echo "DUMP=" & G.RowCount
  Tcode "ST22"
  WScript.Quit 0
End If

rowNo = CLng(mode)
If rowNo < 0 Or rowNo >= G.RowCount Then WScript.Echo "DUR: satir " & rowNo & " yok (liste " & G.RowCount & " satir)" : WScript.Quit 2
G.FirstVisibleRow = rowNo
G.currentCellRow = rowNo
G.doubleClickCurrentCell
WaitIdle : WScript.Sleep 1500
If InStr(S.findById("wnd[0]").Text, "Long Text") = 0 Then WScript.Echo "DUR: uzun metin ekrani acilmadi: " & S.findById("wnd[0]").Text : Status : WScript.Quit 3

' Klasik liste: yalnizca gorunen sayfa okunabilir -> sayfa sayfa kaydir
' Ilk satirlar (Category ... Date and Time) her sayfada sabit basliktir; tekrar yazilmaz.
Dim pageArr(), pageMax
Sub ReadPage(pos)
  ' Gorunen sayfayi pageArr'a okur; pageMax = metin iceren son satir indeksi (-1: bos)
  Dim U, k, ch, idt, p1, p2, rn
  Set U = S.findById("wnd[0]/usr")
  If U.VerticalScrollbar.Position <> pos Then
    U.VerticalScrollbar.Position = pos
    WaitIdle
    Set U = S.findById("wnd[0]/usr")
  End If
  ReDim pageArr(200) : pageMax = -1
  On Error Resume Next
  For k = 0 To U.Children.Count - 1
    Set ch = U.Children(CInt(k))
    idt = ch.Id : p1 = InStrRev(idt, ",") : p2 = InStrRev(idt, "]")
    If p1 > 0 And p2 > p1 Then
      rn = CInt(Mid(idt, p1 + 1, p2 - p1 - 1))
      If rn <= 200 And Trim(ch.Text) <> "" Then
        pageArr(rn) = pageArr(rn) & ch.Text & " "
        If rn > pageMax Then pageMax = rn
      End If
    End If
  Next
  On Error GoTo 0
End Sub

Set U0 = S.findById("wnd[0]/usr")
maxPos = U0.VerticalScrollbar.Maximum
pg = U0.VerticalScrollbar.PageSize
If pg < 1 Then pg = 20
' Sabit baslik satir sayisi: ilk sayfa ile uzak bir sayfanin bastan ayni kalan satirlari
hdr = 0
If maxPos > 0 Then
  ReadPage 0
  first = pageArr
  far = pg : If far > maxPos Then far = maxPos
  ReadPage far
  Do While hdr < 30
    If first(hdr) = "" Or first(hdr) <> pageArr(hdr) Then Exit Do
    hdr = hdr + 1
  Loop
End If
pos = 0 : outN = 0 : guard = 0
Do
  ReadPage pos
  startR = hdr : If pos = 0 Then startR = 0
  For r = startR To pageMax
    WScript.Echo RTrim(pageArr(r))
    outN = outN + 1
    If outN >= maxL Then Exit For
  Next
  adv = pageMax - hdr + 1          ' okunan govde satiri; sondaki bos satirlar bir sonraki okumada gelir
  If adv < 1 Then adv = pg - hdr
  If adv < 1 Then adv = 1
  pos = pos + adv : guard = guard + 1
Loop While pos <= maxPos And outN < maxL And guard < 2000
WScript.Echo "SATIR=" & outN & " (kaydirma konumu " & pos & " / " & maxPos & ")"
Tcode "ST22"
