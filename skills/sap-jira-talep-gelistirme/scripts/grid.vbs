' ===== grid.vbs : ALV grid yardimcilari (test adimlari icin) =====
Function FindGrid(o)
  ' Verilen konteyner altinda ilk GridView'i bulur
  Dim q, g2
  Set FindGrid = Nothing
  On Error Resume Next
  If o.Type = "GuiShell" Then
    If o.SubType = "GridView" Then Set FindGrid = o : Exit Function
  End If
  If o.ContainerType Then
    For q = 0 To o.Children.Count - 1
      Set g2 = FindGrid(o.Children(CInt(q)))
      If Not g2 Is Nothing Then Set FindGrid = g2 : Exit Function
    Next
  End If
End Function

Sub ShowColumnsByHeader(G, headers)
  ' Varsayilan layout'ta gizli kolonlari SADECE bu calistirma icin gosterir (layout kaydetmez).
  ' headers: kolon basliklarinin dizisi, orn. Array("Kutu Brüt Ağırlık","Palet Net Ağırlık")
  Dim B, H, r, t, sel, hd
  G.pressToolbarContextButton "&MB_VARIANT"
  G.selectContextMenuItem "&COL0"
  WScript.Sleep 1500
  B = "wnd[1]/usr/tabsG_TS_ALV/tabpALV_M_R1/ssubSUB_CONFIGURATION:SAPLSALV_CUL_COLUMN_SELECTION:0620/"
  Set H = S.findById(B & "cntlCONTAINER1_LAYO/shellcont/shell")   ' CONTAINER1 = gizli kolon kumesi
  sel = ""
  For r = 0 To H.RowCount - 1
    t = H.GetCellValue(r, "SELTEXT")
    For Each hd In headers
      If t = hd Then
        If sel <> "" Then sel = sel & ","
        sel = sel & r
      End If
    Next
  Next
  WScript.Echo "gizli kumeden gosterilecek satirlar: " & sel
  If sel <> "" Then
    H.selectedRows = sel
    S.findById(B & "btnAPP_WL_SING").press
  End If
  S.findById("wnd[1]/tbar[0]/btn[0]").press
  WScript.Sleep 1500
End Sub

Sub EchoGrid(G, cols, maxRows)
  ' cols: teknik kolon adlari dizisi. Gizli kolonlar okunamaz -> once ShowColumnsByHeader
  Dim r, line, c
  WScript.Echo "satir: " & G.RowCount
  For r = 0 To G.RowCount - 1
    If r >= maxRows Then Exit For
    line = ""
    For Each c In cols
      On Error Resume Next
      line = line & c & "=" & G.GetCellValue(r, c) & " | "
      If Err.Number <> 0 Then line = line & c & "=<gizli/yok> | " : Err.Clear
      On Error GoTo 0
    Next
    WScript.Echo line
  Next
End Sub

Sub EchoVisibleColumns(G)
  Dim cols, c, s1
  Set cols = G.ColumnOrder
  s1 = "kolonlar (" & cols.Count & "): "
  For c = 0 To cols.Count - 1 : s1 = s1 & cols(c) & " " : Next
  WScript.Echo s1
End Sub
' ===== grid.vbs sonu =====
