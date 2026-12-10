' ===== lib.vbs : Claude'a ait ayri SAP oturumunu bulur/acar. TSP'ye asla baglanmaz. =====
Dim SYS, fsoX, idFile, S, ARGS, KEYSFX
SYS = CreateObject("WScript.Shell").Environment("PROCESS")("SAPSYS")
' YSP (eski sistem) yalnizca run.ps1'in salt-okuma beyaz listesiyle gelir
If SYS = "YSP" And CreateObject("WScript.Shell").Environment("PROCESS")("SAPJIRA_RO") <> "1" Then WScript.Echo "HATA: YSP yalnizca salt-okuma adimlariyla" : WScript.Quit 1
If SYS <> "TSD" And SYS <> "TSQ" And SYS <> "YSP" Then WScript.Echo "HATA: izin verilmeyen sistem '" & SYS & "'" : WScript.Quit 1
' run.ps1 -Key <Jira no>: her talep kendi SAP oturumunu kullanir (paralel Claude oturumlari carpismasin)
KEYSFX = CreateObject("WScript.Shell").Environment("PROCESS")("SAPJIRA_KEY")
If KEYSFX <> "" Then KEYSFX = "_" & KEYSFX
Set fsoX = CreateObject("Scripting.FileSystemObject")
idFile = CreateObject("WScript.Shell").ExpandEnvironmentStrings("%TEMP%") & "\sapjira_myses_" & SYS & KEYSFX & ".txt"
Set ARGS = WScript.Arguments

Function SavedFp()
  ' Son calistirmanin sonunda save_fp.vbs'in yazdigi "islem kodu|pencere basligi". Yoksa ""
  Dim fpFile, fi
  SavedFp = ""
  fpFile = CreateObject("WScript.Shell").ExpandEnvironmentStrings("%TEMP%") & "\sapjira_myfp_" & SYS & KEYSFX & ".txt"
  If fsoX.FileExists(fpFile) Then
    If fsoX.GetFile(fpFile).Size > 0 Then
      Set fi = fsoX.OpenTextFile(fpFile, 1, False, -1)
      SavedFp = fi.ReadAll
      fi.Close
    End If
  End If
End Function

Function GetMine()
  Dim app, con, i, j, myId, before, fo, cand, fp, curFp
  Set GetMine = Nothing
  On Error Resume Next
  Set app = GetObject("SAPGUI").GetScriptingEngine
  If Err.Number <> 0 Then WScript.Echo "HATA: SAP GUI scripting erisilemedi (SAP Logon acik mi, scripting acik mi?)" : WScript.Quit 1
  On Error GoTo 0
  myId = ""
  If fsoX.FileExists(idFile) Then myId = Trim(fsoX.OpenTextFile(idFile).ReadAll)
  For i = 0 To app.Children.Count - 1
    Set con = app.Children(CInt(i))
    If con.Children.Count > 0 Then
      If con.Children(0).Info.SystemName = SYS Then
        For j = 0 To con.Children.Count - 1
          If con.Children(CInt(j)).Id = myId Then
            ' Ayni numara SAP yeniden acilinca kullanicinin oturumuna verilebilir:
            ' ekran son biraktigimiz gibi degilse bu oturuma dokunma, yenisini ac.
            Set cand = con.Children(CInt(j))
            fp = SavedFp()
            On Error Resume Next
            curFp = ""
            curFp = cand.Info.Transaction & "|" & cand.findById("wnd[0]").Text
            On Error GoTo 0
            If fp <> "" And fp = curFp Then Set GetMine = cand : Exit Function
            WScript.Echo "UYARI: " & myId & " artik bizim biraktigimiz ekranda degil (" & curFp & "); dokunulmadi, yeni oturum aciliyor."
          End If
        Next
        before = ""
        For j = 0 To con.Children.Count - 1 : before = before & con.Children(CInt(j)).Id & ";" : Next
        con.Children(0).CreateSession
        WScript.Sleep 3000
        For j = 0 To con.Children.Count - 1
          If InStr(before, con.Children(CInt(j)).Id & ";") = 0 Then
            Set GetMine = con.Children(CInt(j))
            Set fo = fsoX.CreateTextFile(idFile, True) : fo.Write GetMine.Id : fo.Close
            Exit Function
          End If
        Next
      End If
    End If
  Next
End Function

Function HasWnd(n)
  ' n numarali modal pencere varsa basligini, yoksa "" doner
  Dim w
  HasWnd = ""
  On Error Resume Next
  Set w = Nothing
  Set w = S.findById("wnd[" & n & "]", False)
  If Not w Is Nothing Then HasWnd = w.Text
End Function

Sub Status()
  WScript.Echo "SBAR [" & S.findById("wnd[0]/sbar").MessageType & "] " & S.findById("wnd[0]/sbar").Text & " | wnd1: " & HasWnd(1) & " | wnd2: " & HasWnd(2)
End Sub

Sub Dump(obj, depth)
  Dim k
  On Error Resume Next
  WScript.Echo String(depth*2, " ") & obj.Id & " [" & obj.Type & "] " & Left(obj.Text, 70)
  If depth < 7 And obj.ContainerType Then
    For k = 0 To obj.Children.Count - 1
      Dump obj.Children(CInt(k)), depth + 1
    Next
  End If
End Sub

Sub Tcode(tc)
  S.findById("wnd[0]/tbar[0]/okcd").Text = "/n" & tc
  S.findById("wnd[0]").sendVKey 0
  WaitIdle
End Sub

Sub WaitIdle()
  Dim t : t = 0
  Do While S.Busy And t < 600
    WScript.Sleep 500 : t = t + 1
  Loop
End Sub

Function ListRows(maxRow)
  ' Klasik liste ekranini (lbl[x,y]) satir satir metne cevirir
  Dim U, k, ch, idt, p1, p2, rn, arr()
  ReDim arr(maxRow)
  Set U = S.findById("wnd[0]/usr")
  On Error Resume Next
  For k = 0 To U.Children.Count - 1
    Set ch = U.Children(CInt(k))
    idt = ch.Id : p1 = InStrRev(idt, ",") : p2 = InStrRev(idt, "]")
    If p1 > 0 And p2 > p1 Then
      rn = CInt(Mid(idt, p1 + 1, p2 - p1 - 1))
      If rn <= maxRow And Trim(ch.Text) <> "" Then arr(rn) = arr(rn) & Trim(ch.Text) & " | "
    End If
  Next
  ListRows = arr
End Function

Function FindLabel(txt)
  ' Klasik listede tam metni txt olan ilk etiketin Id'si
  Dim U, k
  FindLabel = ""
  Set U = S.findById("wnd[0]/usr")
  On Error Resume Next
  For k = 0 To U.Children.Count - 1
    If U.Children(CInt(k)).Text = txt Then FindLabel = U.Children(CInt(k)).Id : Exit Function
  Next
End Function

Sub SetField(id, val)
  ' Giris alanini once bosaltir, sonra yazar ve geri okuyarak dogrular.
  ' SAP alanlari (SE16N, SE11, SE38, popup'lar) onceki calismadan kalan degeri tutabilir;
  ' temizlemeden yazilan deger eskisinin sonuna eklenir ya da yanlis secim olarak kalir.
  Dim f
  Set f = S.findById(id)
  f.Text = ""
  f.Text = val
  If UCase(Trim(f.Text)) <> UCase(Trim(val)) Then
    WScript.Echo "DUR: alan dogrulanamadi " & id & " beklenen=[" & val & "] okunan=[" & f.Text & "]"
    WScript.Quit 2
  End If
End Sub

Sub ClearField(id)
  ' Alan varsa bosaltir (ornegin bir araligin HIGH alani); yoksa sessizce gecer.
  Dim f
  On Error Resume Next
  Set f = S.findById(id)
  If Err.Number = 0 Then f.Text = ""
  Err.Clear
  On Error GoTo 0
End Sub

Sub Se16nClearSel()
  ' SE16N secim tablosundaki tum LOW/HIGH degerlerini bosaltir (sayfa sayfa kaydirarak).
  ' Tablo adini girip Enter'a bastiktan sonra, kendi filtreni yazmadan once cagir.
  Dim base, T, r, pos, maxPos, guard
  base = "wnd[0]/usr/tblSAPLSE16NSELFIELDS_TC"
  Set T = S.findById(base)
  maxPos = T.VerticalScrollbar.Maximum
  pos = 0 : guard = 0
  Do
    If T.VerticalScrollbar.Position <> pos Then
      T.VerticalScrollbar.Position = pos
      WaitIdle
      Set T = S.findById(base)
    End If
    For r = 0 To T.VisibleRowCount - 1
      ClearField base & "/ctxtGS_SELFIELDS-LOW[2," & r & "]"
      ClearField base & "/ctxtGS_SELFIELDS-HIGH[3," & r & "]"
    Next
    pos = pos + T.VisibleRowCount
    guard = guard + 1
  Loop While pos <= maxPos And guard < 50
  If T.VerticalScrollbar.Position <> 0 Then
    T.VerticalScrollbar.Position = 0
    WaitIdle
  End If
End Sub

Function CellText(T, r, c)
  ' Table control hucresi; hucre yoksa "" (son sayfadaki bos satirlar)
  CellText = ""
  On Error Resume Next
  CellText = T.GetCell(r, c).Text
  Err.Clear
End Function

Function Se16nQuery(tab, conds, maxRows)
  ' SE16N'de tab'i conds ile sorgular ve sonuc grid'ini dondurur; sonuc yoksa Nothing.
  ' conds: "ALAN=deger;ALAN2=deger2" (bos olabilir; deger SE16N LOW alanina yazilir, * joker calisir)
  ' Secim satiri sabit indeksle degil FIELDNAME (kolon 6) ile bulunur: satir sirasi tabloya gore degisir.
  Dim base, T, c, kv, fld, val, found, pos, maxPos, r, guard, mx
  Tcode "SE16N"
  SetField "wnd[0]/usr/ctxtGD-TAB", tab
  S.findById("wnd[0]").sendVKey 0
  WaitIdle
  If maxRows <> "" Then
    Set mx = S.findById("wnd[0]/usr/txtGD-MAX_LINES", False)
    If mx Is Nothing Then
      WScript.Echo "UYARI: max satir alani bulunamadi; SE16N varsayilani kullaniliyor"
    Else
      SetField "wnd[0]/usr/txtGD-MAX_LINES", maxRows
    End If
  End If
  Se16nClearSel
  base = "wnd[0]/usr/tblSAPLSE16NSELFIELDS_TC"
  For Each c In Split(conds, ";")
    If Trim(c) <> "" Then
      kv = InStr(c, "=")
      If kv = 0 Then WScript.Echo "DUR: kosul ALAN=deger degil: " & c : WScript.Quit 2
      fld = UCase(Trim(Left(c, kv - 1))) : val = Mid(c, kv + 1)
      Set T = S.findById(base)
      If T.VerticalScrollbar.Position <> 0 Then T.VerticalScrollbar.Position = 0 : WaitIdle : Set T = S.findById(base)
      maxPos = T.VerticalScrollbar.Maximum
      found = False : pos = 0 : guard = 0
      Do
        For r = 0 To T.VisibleRowCount - 1
          If UCase(Trim(CellText(T, r, 6))) = fld Then
            SetField base & "/ctxtGS_SELFIELDS-LOW[2," & r & "]", val
            found = True : Exit For
          End If
        Next
        If found Then Exit Do
        pos = pos + T.VisibleRowCount : guard = guard + 1
        If pos > maxPos Or guard >= 100 Then Exit Do
        T.VerticalScrollbar.Position = pos : WaitIdle : Set T = S.findById(base)
      Loop
      If Not found Then WScript.Echo "DUR: " & tab & " secim ekraninda alan yok: " & fld : WScript.Quit 2
    End If
  Next
  S.findById("wnd[0]/tbar[1]/btn[8]").press
  WaitIdle
  Dim res
  Set res = S.findById("wnd[0]/usr/cntlRESULT_LIST/shellcont/shell", False)
  If res Is Nothing Then WScript.Echo "SE16N sonuc yok: " & S.findById("wnd[0]/sbar").Text
  Set Se16nQuery = res
End Function

Set S = GetMine()
If S Is Nothing Then WScript.Echo "HATA: " & SYS & " icin acik SAP baglantisi yok. Kullanicidan SAP Logon'dan giris yapmasini iste." : WScript.Quit 1
If S.Info.SystemName <> SYS Or S.Info.SessionNumber = 1 Then WScript.Echo "HATA: guvenlik - ek oturum degil" : WScript.Quit 1
WScript.Echo "Oturum: " & S.Id & " (" & S.Info.SystemName & " / " & S.Info.Client & ")"
If CreateObject("WScript.Shell").Environment("PROCESS")("NOICON") <> "1" Then
  On Error Resume Next : S.findById("wnd[0]").Iconify : On Error GoTo 0
Else
  On Error Resume Next : S.findById("wnd[0]").Restore : On Error GoTo 0
End If
' ===== lib.vbs sonu =====
