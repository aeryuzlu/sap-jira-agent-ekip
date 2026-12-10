' tr_conflicts.vbs <OBJ1,OBJ2,...> [KENDI_REQUEST | -]
' Salt okuma, TSD'de calistir. Verilen objeler (program, include, yapi, tablo adi) baska bir ACIK
' request/gorevde kilitli mi? TLOCK tablosuna bakar (kilit yalnizca request acikken durur).
' Ad on ek gibi aranir: "ZMM_P_0030" verilirse ZMM_P_0030_I02 gibi include'lar da gelir.
' KENDI_REQUEST verilirse o request ve gorevlerinin kilitleri cakisma sayilmaz.
' Baska request'e ait kilit varsa "DUR:" + cikis 2: degisiklige baslamadan kullaniciya sor.
objs = Split(ARGS(0), ",")
own = ""
If ARGS.Count > 1 Then If ARGS(1) <> "-" Then own = UCase(ARGS(1))
mine = ";"
If own <> "" Then
  mine = mine & own & ";"
  Set G = Se16nQuery("E070", "STRKORR=" & own, "")
  If Not G Is Nothing Then
    For r = 0 To G.RowCount - 1 : mine = mine & G.GetCellValue(r, "TRKORR") & ";" : Next
  End If
End If
foreign = 0
For Each o In objs
  o = UCase(Trim(o))
  If o <> "" Then
    Set G = Se16nQuery("TLOCK", "LOKEY=" & o & "*", "200")
    If G Is Nothing Then
      WScript.Echo o & ": kilit yok"
    Else
      For r = 0 To G.RowCount - 1
        If r Mod 20 = 0 Then G.FirstVisibleRow = r
        trk = G.GetCellValue(r, "TRKORR")
        who = "BASKA"
        If InStr(mine, ";" & trk & ";") > 0 Then who = "kendi" Else foreign = foreign + 1
        WScript.Echo o & ": " & who & " | " & G.GetCellValue(r, "OBJECT") & " " & Trim(G.GetCellValue(r, "LOKEY")) & " | " & trk & " | " & G.GetCellValue(r, "AUTHOR")
      Next
    End If
  End If
Next
WScript.Echo "CAKISMA=" & foreign
If foreign > 0 Then WScript.Echo "DUR: " & foreign & " kilit baska bir acik request'e ait; degisiklige baslamadan kullaniciya sor" : WScript.Quit 2
