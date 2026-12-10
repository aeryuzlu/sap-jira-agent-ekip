' stms_import.vbs <REQUEST> [DRY]      (run.ps1 -Sys TSQ -NoIcon ile calistir!)
' Kuyrugu Request filtresiyle tek satira indirir, yeniler, SADECE o satiri import eder, RC'yi okur.
' Ikinci arguman DRY ise filtre + yenileme + satir bulma yapar, import etmez.
' Filtre kullanicinin STMS gorunumunde kalir: sonucta kullaniciya soyle.
' Kucultulmus pencerede modal onay islenmedigi icin -NoIcon gerekir.
req = ARGS(0)
dry = False
If ARGS.Count > 1 Then dry = (UCase(ARGS(1)) = "DRY")

Function RowLabel()
  ' Filtre basligi da ayni metni tasir (ust satirlar); kuyruk satirlari 8. satirdan baslar.
  Dim Ux, k, idn, rn
  RowLabel = ""
  Set Ux = S.findById("wnd[0]/usr")
  On Error Resume Next
  For k = 0 To Ux.Children.Count - 1
    If Ux.Children(CInt(k)).Text = req Then
      idn = Ux.Children(CInt(k)).Id
      rn = Mid(idn, InStrRev(idn, ",") + 1) : rn = CInt(Left(rn, Len(rn) - 1))
      If rn >= 8 Then RowLabel = idn
    End If
  Next
  On Error GoTo 0
End Function

Function RowRc()
  ' Kuyruk satirindaki RC ikonunun tooltip'i: "OK (Return Code = 0)". Bitmediyse ""
  Dim Ux, k, lid2, rowPart
  RowRc = ""
  lid2 = RowLabel()
  If lid2 = "" Then Exit Function
  rowPart = Mid(lid2, InStrRev(lid2, ","))
  Set Ux = S.findById("wnd[0]/usr")
  On Error Resume Next
  For k = 0 To Ux.Children.Count - 1
    If Right(Ux.Children(CInt(k)).Id, Len(rowPart)) = rowPart Then
      If InStr(Ux.Children(CInt(k)).Tooltip, "Return Code") > 0 Then RowRc = Ux.Children(CInt(k)).Tooltip
    End If
  Next
  On Error GoTo 0
End Function

Tcode "STMS_IMPORT"
WaitIdle : WScript.Sleep 800
lh = FindLabel("Request")
If lh = "" Then WScript.Echo "DUR: Request etiketi yok" : WScript.Quit 2
S.findById(lh).SetFocus
' Request filtresi varsa satirina cift tik filtreyi acar; yoksa kolon basligini secer, sonra Filters.
S.findById("wnd[0]").sendVKey 2
WaitIdle : WScript.Sleep 500
If HasWnd(1) = "" Then S.findById("wnd[0]/tbar[1]/btn[34]").press : WaitIdle : WScript.Sleep 500
If HasWnd(1) <> "Set Filter" Then WScript.Echo "DUR: filtre penceresi acilmadi: " & HasWnd(1) : Status : WScript.Quit 3
SetField "wnd[1]/usr/ctxtSO_TRKOR-LOW", req
ClearField "wnd[1]/usr/ctxtSO_TRKOR-HIGH"
S.findById("wnd[1]/tbar[0]/btn[0]").press
WaitIdle : WScript.Sleep 800
' Kuyruk eski bir goruntuyu gosterebilir: yenilemeden "request yok" sonucuna guvenme.
S.findById("wnd[0]/tbar[1]/btn[5]").press
WaitIdle : WScript.Sleep 1500
lid = RowLabel()
If lid = "" Then WScript.Echo "DUR: " & req & " kuyrukta bulunamadi (export bitti mi?)" : WScript.Quit 2
prevRc = RowRc()
WScript.Echo "satir: " & lid & " | mevcut RC: " & prevRc
WScript.Echo "NOT: STMS filtresi Request=" & req & " olarak kaldi; kullaniciya soyle."
If dry Then WScript.Echo "DRY: import yapilmadi" : WScript.Quit 0
' Satirda RC varsa request zaten import edilmis (or. otomatik import): ikinci kez import etme.
If prevRc <> "" Then WScript.Echo "DUR: " & req & " zaten import edilmis gorunuyor (" & prevRc & "); Import History'ye bak, tekrar import etme." : WScript.Quit 2
S.findById(lid).SetFocus
S.findById("wnd[0]/tbar[1]/btn[35]").press
WaitIdle : WScript.Sleep 1500
If HasWnd(1) <> "Import Transport Request" Then WScript.Echo "DUR: import penceresi acilmadi: " & HasWnd(1) : Status : WScript.Quit 3
If S.findById("wnd[1]/usr/txtWTMSU-REQUEST").Text <> req Then WScript.Echo "DUR: pencerede farkli request: " & S.findById("wnd[1]/usr/txtWTMSU-REQUEST").Text : WScript.Quit 2
S.findById("wnd[1]/usr/tabsGN_DYN220_TAB_STRIP/tabpITIM/ssubSCREEN_HEADER:SAPLTMSU:0221/radGS_DYN220-DIALOG").Select
S.findById("wnd[1]/tbar[0]/btn[0]").press
started = False
For tryN = 1 To 30
  WaitIdle
  If HasWnd(2) = "Start import" Then
    Set yesBtn = S.findById("wnd[2]/usr/btnBUTTON_1", False)
    If yesBtn Is Nothing Then Set yesBtn = S.findById("wnd[2]/usr/btnSPOP-OPTION1", False)
    If Not yesBtn Is Nothing Then
      On Error Resume Next
      yesBtn.press
      If Err.Number = 0 Then started = True
      Err.Clear
      On Error GoTo 0
      If started Then Exit For
    End If
  ElseIf HasWnd(1) = "" Then
    started = True : Exit For
  End If
  WScript.Sleep 1000
Next
If Not started Then
  WScript.Echo "DUR: 'Start import' onayi script ile verilemedi. Ekran goruntusu al; pencerede yazan request " & req & _
               " ise kullaniciya 'Evet'e tiklamasini soyle (veya onayi ile tek tik)."
  WScript.Quit 5
End If
WaitIdle : WScript.Sleep 3000
Status
' Kuyruk satirindan RC (RC 8+ ise dur, log'u kullaniciya goster)
For tryN = 1 To 20
  S.findById("wnd[0]/tbar[1]/btn[5]").press
  WaitIdle : WScript.Sleep 800
  rc = RowRc()
  If rc <> "" Then WScript.Echo "RC: " & rc : WScript.Quit 0
  WScript.Echo tryN & ": henuz RC yok"
  WScript.Sleep 15000
Next
WScript.Echo "DUR: RC okunamadi; Import History ve log'u kontrol et"
WScript.Quit 2
