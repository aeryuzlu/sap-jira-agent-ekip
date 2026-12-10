' se16n_read.vbs <TABLO> [kosullar] [kolonlar] [max_satir]
' SE16N ile okur, satirlari "|" ile ayrilmis yazar. Bos birakilacak arguman icin "-" ver
' (PowerShell 5.1 bos string argumani dusurur).
'   kosullar : "ALAN=deger;ALAN2=deger2"  (* joker calisir)
'   kolonlar : "MATNR,BRGEW"  (verilmezse sonuc grid'indeki tum kolonlar)
' Ornek: -A "TSTC","TCODE=ZMM0044","TCODE,PGMNA"
'        -A "DD03L","TABNAME=ZMM_S_ANAVERI_CHGF","FIELDNAME,ROLLNAME,POSITION","500"
tab = ARGS(0) : conds = "" : cols = "" : mx = ""
If ARGS.Count > 1 Then conds = ARGS(1)
If ARGS.Count > 2 Then cols = ARGS(2)
If ARGS.Count > 3 Then mx = ARGS(3)
If conds = "-" Then conds = ""
If cols = "-" Then cols = ""
If mx = "-" Then mx = ""

Set G = Se16nQuery(tab, conds, mx)
If G Is Nothing Then WScript.Echo "SATIR=0" : WScript.Quit 0

If cols = "" Then
  Set co = G.ColumnOrder
  For c = 0 To co.Count - 1
    If cols <> "" Then cols = cols & ","
    cols = cols & co(c)
  Next
End If
colArr = Split(cols, ",")
WScript.Echo Join(colArr, " | ")
For r = 0 To G.RowCount - 1
  ' Buyuk listelerde satirlar gorundukce yuklenir: okumadan once kaydir
  If r Mod 20 = 0 Then G.FirstVisibleRow = r
  line = ""
  For Each cn In colArr
    v = ""
    On Error Resume Next
    v = G.GetCellValue(r, Trim(cn))
    If Err.Number <> 0 Then v = "<kolon yok>" : Err.Clear
    On Error GoTo 0
    If line <> "" Then line = line & " | "
    line = line & v
  Next
  WScript.Echo line
Next
WScript.Echo "SATIR=" & G.RowCount
