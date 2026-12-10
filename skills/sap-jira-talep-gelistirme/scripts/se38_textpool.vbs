' se38_textpool.vbs <PROGRAM> <metin dosyasi (UTF-8)> <REQUEST>
' SE38 > Metin ogeleri: text symbol ve secim metinlerini yazar, kaydeder, aktive eder, geri okuyup dogrular.
' Dosya satirlari:  I|B01|Metin   (text symbol)      S|P_DAYS|Metin   (secim metni)
' Text symbol tablosunun bos oldugunu varsayar (yeni program); dolu satir varsa DUR (cikis 2).
prog = UCase(ARGS(0)) : fn = ARGS(1) : req = ARGS(2)
Set st = CreateObject("ADODB.Stream") : st.Type = 2 : st.Charset = "utf-8" : st.Open : st.LoadFromFile fn
raw = st.ReadText : st.Close
lines = Split(Replace(raw, vbCr, ""), vbLf)

Const TP = "wnd[0]/usr/tabsTX_TABSTR_CONTROL"
SYM = TP & "/tabpIIII/ssubSCREEN_HEADER:SAPLSETXP:1210/tblSAPLSETXPTSYMBOL"
SEL = TP & "/tabpSSSS/ssubSCREEN_HEADER:SAPLSETXP:1310/tblSAPLSETXPSELPAR"

Sub OpenText(mode)
  Tcode "SE38"
  SetField "wnd[0]/usr/ctxtRS38M-PROGRAMM", prog
  S.findById("wnd[0]/usr/radRS38M-FUNC_TEXT").select
  S.findById("wnd[0]/usr/" & mode).press
  WaitIdle : WScript.Sleep 800
  If HasWnd(1) <> "" Then Dump S.findById("wnd[1]"), 0 : WScript.Echo "DUR: metin ogeleri acilirken popup" : WScript.Quit 3
End Sub

Sub HandlePopups()
  For k = 1 To 5
    t = HasWnd(1)
    If t = "" Then Exit Sub
    WScript.Echo "POPUP: " & t
    If InStr(LCase(t), "transport") > 0 Then
      SetField "wnd[1]/usr/ctxtKO008-TRKORR", req
      S.findById("wnd[1]/tbar[0]/btn[0]").press
    ElseIf InStr(LCase(t), "inactive") > 0 Or InStr(LCase(t), "aktif") > 0 Then
      S.findById("wnd[1]/tbar[0]/btn[0]").press
    Else
      Dump S.findById("wnd[1]"), 0 : WScript.Echo "DUR: beklenmeyen popup" : WScript.Quit 3
    End If
    WaitIdle : WScript.Sleep 1000
  Next
End Sub

OpenText "btnCHAP"
' --- Text symbol'ler
S.findById(TP & "/tabpIIII").select : WaitIdle
r = 0
For Each ln In lines
  p = Split(ln, "|")
  If UBound(p) >= 2 Then
    If p(0) = "I" Then
      If Trim(S.findById(SYM & "/txtRS38M-INUM[0," & r & "]").Text) <> "" Then WScript.Echo "DUR: text symbol tablosu bos degil (satir " & r & ")" : WScript.Quit 2
      SetField SYM & "/txtRS38M-INUM[0," & r & "]", p(1)
      SetField SYM & "/txtRS38M-ITEX132[1," & r & "]", p(2)
      r = r + 1
    End If
  End If
Next
S.findById("wnd[0]").sendVKey 0 : WaitIdle
WScript.Echo "TEXT SYMBOL yazildi: " & r
' --- Secim metinleri
S.findById(TP & "/tabpSSSS").select : WaitIdle
nS = 0
For Each ln In lines
  p = Split(ln, "|")
  If UBound(p) >= 2 Then
    If p(0) = "S" Then
      found = False
      For i = 0 To 20
        On Error Resume Next
        nm = S.findById(SEL & "/txtRS38M-STEXTI[0," & i & "]").Text
        If Err.Number <> 0 Then Err.Clear : On Error GoTo 0 : Exit For
        On Error GoTo 0
        If Trim(nm) = p(1) Then SetField SEL & "/txtRS38M-STEXTT[1," & i & "]", p(2) : found = True : nS = nS + 1 : Exit For
      Next
      If Not found Then WScript.Echo "DUR: secim parametresi bulunamadi: " & p(1) : WScript.Quit 2
    End If
  End If
Next
S.findById("wnd[0]").sendVKey 0 : WaitIdle
WScript.Echo "SECIM METNI yazildi: " & nS
' --- Kaydet ve aktive et
S.findById("wnd[0]/tbar[0]/btn[11]").press : WaitIdle : WScript.Sleep 1000
HandlePopups
Status
If S.findById("wnd[0]/sbar").MessageType = "E" Then WScript.Echo "DUR: kaydetme hatasi" : WScript.Quit 2
S.findById("wnd[0]/tbar[1]/btn[27]").press : WaitIdle : WScript.Sleep 1500
HandlePopups
Status
If S.findById("wnd[0]/sbar").MessageType = "E" Then WScript.Echo "DUR: aktivasyon hatasi" : WScript.Quit 2
' --- Geri okuyup dogrula (goruntuleme modu)
OpenText "btnSHOP"
WScript.Echo "DURUM: " & S.findById("wnd[0]/usr/txtRS38M-SORTIERTI").Text
S.findById(TP & "/tabpIIII").select : WaitIdle
bad = 0 : r = 0
For Each ln In lines
  p = Split(ln, "|")
  If UBound(p) >= 2 Then
    If p(0) = "I" Then
      ' Goruntulemede satirlar sembole gore siralanir; sembolu tabloda ara
      ok = False
      For i = 0 To 26
        If Trim(S.findById(SYM & "/txtRS38M-INUM[0," & i & "]").Text) = p(1) Then
          If S.findById(SYM & "/txtRS38M-ITEX132[1," & i & "]").Text = p(2) Then ok = True
          Exit For
        End If
      Next
      If Not ok Then WScript.Echo "FARK: " & p(1) : bad = bad + 1
    End If
  End If
Next
WScript.Echo "DOGRULAMA hatali=" & bad
If bad > 0 Then WScript.Echo "DUR: geri okunan metinler tutmadi" : WScript.Quit 2
