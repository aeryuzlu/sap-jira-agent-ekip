' save_fp.vbs <SYS>  - run.ps1 her adimdan sonra cagirir, elle calistirilmaz.
' Claude'in oturumunun son halini (islem kodu|pencere basligi) yazar. lib.vbs bir sonraki
' calistirmada bunu karsilastirir; tutmazsa oturum artik bizim sayilmaz.
Dim sh, fso, tmp, sysName, idFile, fpFile, myId, app, i, j, con, ses, f
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
sysName = WScript.Arguments(0)
sfx = ""
If WScript.Arguments.Count > 1 Then
  If WScript.Arguments(1) <> "" Then sfx = "_" & WScript.Arguments(1)
End If
tmp = sh.ExpandEnvironmentStrings("%TEMP%")
idFile = tmp & "\sapjira_myses_" & sysName & sfx & ".txt"
fpFile = tmp & "\sapjira_myfp_" & sysName & sfx & ".txt"
If fso.FileExists(fpFile) Then fso.DeleteFile fpFile
If Not fso.FileExists(idFile) Then WScript.Quit 0   ' oturum kapatildi
myId = Trim(fso.OpenTextFile(idFile).ReadAll)
On Error Resume Next
Set app = GetObject("SAPGUI").GetScriptingEngine
If Err.Number <> 0 Then WScript.Quit 0
For i = 0 To app.Children.Count - 1
  Set con = app.Children(CInt(i))
  For j = 0 To con.Children.Count - 1
    Set ses = con.Children(CInt(j))
    If ses.Id = myId And ses.Info.SystemName = sysName Then
      Err.Clear
      txt = ses.Info.Transaction & "|" & ses.findById("wnd[0]").Text
      If Err.Number = 0 Then
        Set f = fso.CreateTextFile(fpFile, True, True)
        f.Write txt
        f.Close
      End If
      WScript.Quit 0
    End If
  Next
Next
