' close_session.vbs  - Claude'a ait ek oturumu kapatir (/i)
id = S.Id
S.findById("wnd[0]/tbar[0]/okcd").Text = "/i"
S.findById("wnd[0]").sendVKey 0
If fsoX.FileExists(idFile) Then fsoX.DeleteFile idFile
WScript.Echo "kapatildi: " & id
