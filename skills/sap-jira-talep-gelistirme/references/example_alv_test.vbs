' example_alv_test.vbs  - ORNEK test adimi (TILES-819 / ZMM0044). Yeni talepte kopyala ve uyarla.
' Ayni malzeme araliginda "eski yol" (MARM-OB) ile "yeni yol" (Ortak rapor) degerlerini karsilastirir.
lo = ARGS(0) : hi = "" : If ARGS.Count > 1 Then hi = ARGS(1)
Sub RunRep(rad)
  Tcode "ZMM0044"
  S.findById("wnd[0]/usr/ctxtS_MATNR-LOW").Text = lo
  S.findById("wnd[0]/usr/ctxtS_MATNR-HIGH").Text = hi
  S.findById("wnd[0]/usr/" & rad).Select
  S.findById("wnd[0]/tbar[1]/btn[8]").press
  WaitIdle
  WScript.Echo "== " & rad & " | " & S.findById("wnd[0]").Text & " | " & S.findById("wnd[0]/sbar").Text & " | popup " & HasWnd(1)
End Sub
cols = Array("MATNR", "BRGEW_CS", "NTGEW_CS", "BRGEW_PAL", "NTGEW_PAL")
heads = Array("Kutu Brüt Ağırlık", "Kutu Net Ağırlık", "Palet Brüt Ağırlık", "Palet Net Ağırlık")
For Each rad In Array("radPRADMARM", "radPRADANAV")
  RunRep rad
  Set G = FindGrid(S.findById("wnd[0]"))
  If G Is Nothing Then
    WScript.Echo "  grid yok (veri yok veya dump? ST22'ye bak)"
  Else
    ShowColumnsByHeader G, heads
    Set G = FindGrid(S.findById("wnd[0]"))
    EchoGrid G, cols, 50
  End If
Next
