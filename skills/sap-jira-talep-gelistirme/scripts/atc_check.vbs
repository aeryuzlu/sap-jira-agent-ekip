' atc_check.vbs <PROGRAM> [cikti_dosyasi]
' Salt okuma (kaynak degistirmez; ATC sonucu kullanicinin yerel ATC sonuclarina yazilir).
' SE38'de programi goruntuleme modunda acar, Program > Kontrol et > ABAP Test Cockpit (ATC) calistirir
' ve bulgulari GRUPLANMIS yazar:  adet | oncelik | kontrol | mesaj | obje
' Mevcut programlarda eski bulgular coktur: degisiklikten ONCE bir kez calistirip ciktiyi dosyaya al,
' aktivasyondan SONRA tekrar calistir ve iki dosyayi karsilastir; yalnizca yeni/artan satirlar onemlidir.
' Editorde kaydedilmemis degisiklik varken calistirma (once se38_activate).
prog = ARGS(0) : outF = ""
If ARGS.Count > 1 Then outF = ARGS(1)

Tcode "SE38"
If HasWnd(1) <> "" Then WScript.Echo "DUR: editorden cikarken popup (kaydedilmemis degisiklik?): " & HasWnd(1) : WScript.Quit 3
SetField "wnd[0]/usr/ctxtRS38M-PROGRAMM", prog
S.findById("wnd[0]/usr/btnSHOP").press
WaitIdle
If HasWnd(1) <> "" Then WScript.Echo "DUR: program acilirken popup: " & HasWnd(1) : WScript.Quit 3
' Menu metni dile gore degisir (TR/EN): Program > Kontrol et / Check altinda "ATC" gecen ilk ogeyi bul
Set chk = Nothing
Set m0 = S.findById("wnd[0]/mbar/menu[0]")
For i = 0 To m0.Children.Count - 1
  Set c1 = m0.Children(CInt(i))
  If c1.Children.Count > 0 Then
    For j = 0 To c1.Children.Count - 1
      t = c1.Children(CInt(j)).Text
      If InStr(t, "(ATC)") > 0 And InStr(t, "with") = 0 And InStr(t, "...") = 0 Then Set chk = c1.Children(CInt(j)) : Exit For
    Next
  End If
  If Not chk Is Nothing Then Exit For
Next
If chk Is Nothing Then WScript.Echo "DUR: menude ATC ogesi bulunamadi" : WScript.Quit 2
chk.select
For w = 1 To 120          ' ATC buyuk programda uzun surebilir (en cok ~2 dk bekle)
  WaitIdle
  If InStr(S.findById("wnd[0]").Text, "ATC") > 0 Or HasWnd(1) <> "" Then Exit For
  WScript.Sleep 1000
Next
If HasWnd(1) <> "" Then WScript.Echo "DUR: ATC popup: " & HasWnd(1) : Dump S.findById("wnd[1]/usr"), 0 : WScript.Quit 3
If InStr(S.findById("wnd[0]").Text, "ATC") = 0 Then
  ' Bulgu yoksa SAP sonuc ekrani acmadan durum cubugunda mesaj verir
  WScript.Echo "ATC sonuc ekrani acilmadi: " & S.findById("wnd[0]").Text
  Status
  WScript.Echo "BULGU=0 (durum cubugu mesajini kontrol et)"
  WScript.Quit 0
End If
Set G = FindGrid(S.findById("wnd[0]"))
If G Is Nothing Then WScript.Echo "DUR: ATC sonuc grid'i bulunamadi" : Status : WScript.Quit 2

Set d = CreateObject("Scripting.Dictionary")
p1 = 0 : p2 = 0 : p3 = 0
For r = 0 To G.RowCount - 1
  If r Mod 20 = 0 Then G.FirstVisibleRow = r
  pr = Trim(G.GetCellValue(r, "PRIORITY"))
  k = pr & " | " & G.GetCellValue(r, "CHECK_TITLE") & " | " & G.GetCellValue(r, "MESSAGE_TITLE") & " | " & G.GetCellValue(r, "OBJ_NAME")
  If d.Exists(k) Then d(k) = d(k) + 1 Else d.Add k, 1
  If pr = "1" Then p1 = p1 + 1
  If pr = "2" Then p2 = p2 + 1
  If pr = "3" Then p3 = p3 + 1
Next
' Siralanmis cikti: iki calistirma dosya olarak karsilastirilabilsin
keys = d.Keys
For a = 0 To UBound(keys) - 1
  For b = a + 1 To UBound(keys)
    If keys(a) > keys(b) Then tmp = keys(a) : keys(a) = keys(b) : keys(b) = tmp
  Next
Next
Set fo = Nothing
If outF <> "" Then Set fo = fsoX.CreateTextFile(outF, True, True)
For Each k In keys
  line = d(k) & " | " & k
  WScript.Echo line
  If Not fo Is Nothing Then fo.WriteLine line
Next
If Not fo Is Nothing Then fo.Close
WScript.Echo "BULGU=" & G.RowCount & " (oncelik 1: " & p1 & ", 2: " & p2 & ", 3: " & p3 & ") grup=" & d.Count
Tcode "SE38"
