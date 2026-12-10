' se38_read.vbs <PROGRAM/INCLUDE> <cikti_dosyasi>
' Kaynak kodu SE38 goruntuleme modunda acip satir satir (UTF-16) dosyaya yazar.
' Sinif metodu include'u (ornegin ZCL_X=================CM001; adi cm_include.ps1 uretir) verilirse SE38
' Class Builder editorunu acar; editor ve durum alani orada farkli Id'dedir, ikisi de denenir.
prog = ARGS(0) : outF = ARGS(1)
Tcode "SE38"
SetField "wnd[0]/usr/ctxtRS38M-PROGRAMM", prog
S.findById("wnd[0]/usr/btnSHOP").press
WaitIdle
If HasWnd(1) <> "" Then WScript.Echo "DUR: goruntuleme acilirken popup: " & HasWnd(1) : WScript.Quit 3
Set E = S.findById("wnd[0]/usr/cntlEDITOR/shellcont/shell", False)
stId = "wnd[0]/usr/txtSTATUS_TEXT" : kind = "program"
If E Is Nothing Then
  Set E = S.findById("wnd[0]/usr/subEDITORSUBSCREEN:SAPLEDITOR_START:8430/cntlEDITOR/shellcont/shell", False)
  stId = "wnd[0]/usr/txtDY0200_STATUS" : kind = "sinif"
End If
If E Is Nothing Then
  ' FM include'u (L<FG>Unn): SE38 Function Builder'a yonlenir (TILES-591, TSQ/TSD'de dogrulandi)
  Set E = S.findById("wnd[0]/usr/tabsFUNC_TAB_STRIP/tabpSOURCE/ssubSCREEN_HEADER:SAPLEDITOR_START:8430/cntlEDITOR/shellcont/shell", False)
  stId = "wnd[0]/usr/txtHEADER-FBFOOTLINE" : kind = "fonksiyon"
End If
If E Is Nothing Then WScript.Echo "DUR: editor bulunamadi (" & prog & "); ekran: " & S.findById("wnd[0]").Text & " | " & S.findById("wnd[0]/sbar").Text : WScript.Quit 3
n = E.GetLineCount
Set f = fsoX.CreateTextFile(outF, True, True)
For i = 1 To n : f.WriteLine E.GetLineText(i) : Next
f.Close
st = ""
Set stF = S.findById(stId, False)
If Not stF Is Nothing Then st = stF.Text
extra = ""
If kind = "sinif" Then
  Set mF = S.findById("wnd[0]/usr/txtDY0200_CPDNAME", False)
  If Not mF Is Nothing Then extra = " metot=" & mF.Text
End If
WScript.Echo "OK " & prog & " (" & kind & ")" & extra & " satir=" & n & " durum=" & st & " -> " & outF
