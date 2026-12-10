' Acik SAP baglanti/oturumlarini listeler. run.ps1 ile DEGIL, dogrudan cscript ile calistir:
'   cscript //nologo probe.vbs
On Error Resume Next
Set app = GetObject("SAPGUI").GetScriptingEngine
If Err.Number <> 0 Then WScript.Echo "SAP GUI scripting erisilemedi: " & Err.Description : WScript.Quit 1
For i = 0 To app.Children.Count - 1
  Set con = app.Children(CInt(i))
  For j = 0 To con.Children.Count - 1
    Set ses = con.Children(CInt(j))
    WScript.Echo ses.Id & " | " & ses.Info.SystemName & " " & ses.Info.Client & " " & ses.Info.User & " | " & ses.Info.Transaction & " | " & ses.findById("wnd[0]").Text
  Next
Next
