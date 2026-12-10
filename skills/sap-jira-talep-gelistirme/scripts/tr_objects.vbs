' tr_objects.vbs <REQUEST>
' Request'in kendi objelerini, gorevlerini (E070-STRKORR) ve gorev objelerini (E071) SE16N ile listeler.
' Request satirina "Include Objects" ile eklenen objeler (or. R3TR PROG) gorevde degil request'te durur.
req = ARGS(0)

Sub ListObjs(trk)
  Dim G2, r2
  Set G2 = Se16nQuery("E071", "TRKORR=" & trk, "")
  If G2 Is Nothing Then WScript.Echo "   (obje yok)" : Exit Sub
  For r2 = 0 To G2.RowCount - 1
    WScript.Echo "   " & G2.GetCellValue(r2, "PGMID") & " " & G2.GetCellValue(r2, "OBJECT") & " " & G2.GetCellValue(r2, "OBJ_NAME")
  Next
End Sub

WScript.Echo "request " & req & " (kendi objeleri)"
ListObjs req

Set G = Se16nQuery("E070", "STRKORR=" & req, "")
tasks = ""
If Not G Is Nothing Then
  For r = 0 To G.RowCount - 1
    tasks = tasks & G.GetCellValue(r, "TRKORR") & "=" & G.GetCellValue(r, "AS4USER") & ";"
  Next
End If
If tasks = "" Then WScript.Echo "gorev yok"
For Each tk In Split(tasks, ";")
  If tk <> "" Then
    p = Split(tk, "=")
    WScript.Echo "gorev " & p(0) & " (" & p(1) & ")"
    ListObjs p(0)
  End If
Next
