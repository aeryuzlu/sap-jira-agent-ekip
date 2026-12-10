' se38_apply.vbs <PROGRAM/INCLUDE> <plan_dosyasi(UTF-8)>
' Edit planini SE38 degistirme modunda uygular. Kaydetmez/aktive etmez (se38_activate.vbs yapar).
' Plan formati (references/scripts.md):
'   @@LINES <orijinal satir sayisi>
'   @@EXPECT <satir> <beklenen icerik (bas/son bosluk yok sayilir)>
'   @@INSERT <satir>        -> blok, bu satirin ONUNE eklenir
'   ...kod...
'   @@END
'   @@REPLACE <ilk> <son>   -> ilk..son satirlar silinir, blok yerine konur
'   ...kod...
'   @@END
' Butun EXPECT'ler once orijinal kaynakta kontrol edilir; INSERT/REPLACE dosyadaki sirayla uygulanir
' (plan ALTTAN YUKARI yazilmali ki ust satir numaralari kaymasin).
prog = ARGS(0) : planF = ARGS(1)

Set st = CreateObject("ADODB.Stream")
st.Type = 2 : st.Charset = "utf-8" : st.Open : st.LoadFromFile planF
raw = st.ReadText : st.Close
raw = Replace(raw, vbCrLf, vbLf)
lines = Split(raw, vbLf)

Tcode "SE38"
SetField "wnd[0]/usr/ctxtRS38M-PROGRAMM", prog
S.findById("wnd[0]/usr/btnCHAP").press
WaitIdle
If HasWnd(1) <> "" Then WScript.Echo "DUR: degistirme acilirken popup: " & HasWnd(1) : Dump S.findById("wnd[1]/usr"), 0 : WScript.Quit 3
title = S.findById("wnd[0]").Text
' FM include'u (L<FG>Unn) SE38'den Function Builder'a yonlenir; baslikta include degil FM adi gorunur (TILES-591).
isFB = (InStr(title, "Function Builder") > 0)
' Sinif metodu include'u (<SINIF>===CMnnn) SE38'den Class Builder'a yonlenir; baslikta sinif adi gorunur (TILES-471).
isCB = False
If InStr(prog, "=") > 1 And InStr(title, "Class Builder") > 0 Then isCB = (InStr(title, Left(prog, InStr(prog, "=") - 1)) > 0)
If (InStr(title, prog) = 0 And Not isFB And Not isCB) Or InStr(title, "Change") = 0 And InStr(title, "Değiştir") = 0 Then WScript.Echo "DUR: degistirme modunda degil: " & title : WScript.Quit 3
If isCB Then
  Set E = S.findById("wnd[0]/usr/subEDITORSUBSCREEN:SAPLEDITOR_START:8430/cntlEDITOR/shellcont/shell")
  WScript.Echo "Class Builder: " & title
ElseIf isFB Then
  Set E = S.findById("wnd[0]/usr/tabsFUNC_TAB_STRIP/tabpSOURCE/ssubSCREEN_HEADER:SAPLEDITOR_START:8430/cntlEDITOR/shellcont/shell")
  WScript.Echo "Function Builder: " & title
Else
  Set E = S.findById("wnd[0]/usr/cntlEDITOR/shellcont/shell")
End If

' 1) dogrulama
Set guarded = CreateObject("Scripting.Dictionary")   ' @@EXPECT ile korunan satir numaralari
For i = 0 To UBound(lines)
  ln = lines(i)
  If Left(ln, 8) = "@@LINES " Then
    If CLng(Trim(Mid(ln, 9))) <> E.GetLineCount Then WScript.Echo "DUR: satir sayisi " & E.GetLineCount & " (plan " & Trim(Mid(ln, 9)) & ")" : WScript.Quit 2
  ElseIf Left(ln, 9) = "@@EXPECT " Then
    rest = Mid(ln, 10) : sp = InStr(rest, " ")
    n = CLng(Left(rest, sp - 1)) : want = Trim(Mid(rest, sp + 1))
    If Trim(E.GetLineText(n)) <> want Then WScript.Echo "DUR: satir " & n & " beklenen [" & want & "] bulunan [" & Trim(E.GetLineText(n)) & "]" : WScript.Quit 2
    guarded(n) = True
  End If
Next
' REPLACE araliginin ilk ve son satiri (bos degilse) @@EXPECT ile korunmali. Hicbir sey degistirilmeden once
' kontrol edilir; korumasiz sinir satiri varsa editor oldugu gibi kalir (cikis 2).
unguardedN = 0
For i = 0 To UBound(lines)
  If Left(lines(i), 10) = "@@REPLACE " Then
    p = Split(Trim(Mid(lines(i), 11)), " ")
    a = CLng(p(0)) : b = CLng(p(1))
    If a < 1 Or b < a Or b > E.GetLineCount Then WScript.Echo "DUR: gecersiz satir araligi (" & lines(i) & ", kaynak " & E.GetLineCount & " satir)" : WScript.Quit 2
    If Trim(E.GetLineText(a)) <> "" And Not guarded.Exists(a) Then WScript.Echo "DUR: " & lines(i) & " araliginin sinir satiri " & a & " @@EXPECT ile korunmuyor: [" & Trim(E.GetLineText(a)) & "]" : unguardedN = unguardedN + 1
    If b <> a Then
      If Trim(E.GetLineText(b)) <> "" And Not guarded.Exists(b) Then WScript.Echo "DUR: " & lines(i) & " araliginin sinir satiri " & b & " @@EXPECT ile korunmuyor: [" & Trim(E.GetLineText(b)) & "]" : unguardedN = unguardedN + 1
    End If
  End If
Next
If unguardedN > 0 Then WScript.Echo "DUR: " & unguardedN & " sinir satiri korumasiz; hicbir sey degistirilmedi. Araligi dogrula, sinir satirlarina @@EXPECT ekle (apply_plan_local.ps1 ayni satirlari UYARI ile gosterir)." : WScript.Quit 2
WScript.Echo "dogrulama OK"

' 2) uygulama
i = 0
Do While i <= UBound(lines)
  ln = lines(i)
  If Left(ln, 9) = "@@INSERT " Or Left(ln, 10) = "@@REPLACE " Then
    hdr = ln : blk = "" : i = i + 1
    Do While i <= UBound(lines)
      If lines(i) = "@@END" Then Exit Do
      blk = blk & lines(i) & vbCrLf
      i = i + 1
    Loop
    If Left(hdr, 9) = "@@INSERT " Then
      n = CLng(Trim(Mid(hdr, 10)))
      E.InsertText blk, n, 1
      WScript.Echo "INSERT @" & n
    Else
      p = Split(Trim(Mid(hdr, 11)), " ")
      a = CLng(p(0)) : b = CLng(p(1))
      If a < 1 Or b < a Or b > E.GetLineCount Then WScript.Echo "DUR: gecersiz satir araligi (" & hdr & ", kaynak " & E.GetLineCount & " satir); onceki bloklar uygulandi ama kaydedilmedi, editoru kaydetmeden kapat" : WScript.Quit 2
      WScript.Echo "REPLACE " & a & "-" & b
      ' Silinen satirlari goster (sinir satiri korumasi dogrulama asamasinda denetlendi).
      For k = a To b
        WScript.Echo "  - " & k & ": " & E.GetLineText(k)
      Next
      If b < E.GetLineCount Then
        E.DeleteRange a, 1, b + 1, 1
      Else
        ' Son satira kadar uzanan aralik: b+1 yok, son satiri sonuna kadar sil (TILES-850 dersi, TILES-815)
        E.DeleteRange a, 1, b, Len(E.GetLineText(b)) + 1
        ' a satiri bos kalir; blogun son satir sonu kirpilir ki sonda fazladan bos satir olmasin
        If Right(blk, 2) = vbCrLf Then blk = Left(blk, Len(blk) - 2)
      End If
      E.InsertText blk, a, 1
    End If
  End If
  i = i + 1
Loop
WScript.Echo "OK yeni satir sayisi=" & E.GetLineCount & " (kaydedilmedi; se38_check + se38_activate calistir)"