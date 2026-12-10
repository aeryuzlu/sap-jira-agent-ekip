# Doğrulanmış ABAP kalıpları

Bu kalıplar bu landscape'te (TSD, SAP_BASIS 7.56) aktive edilip çalıştırıldı. Yeni kod yazarken önce burada uygun kalıp var mı bak; varsa uyarla, sıfırdan yazma. Kalıbı uyarlarken isimleri programın kendi öneklerine çevir.

## İçindekiler
1. Selection screen: iki temada aynı hizalı etiketler
2. Tam ekran editlenebilir ALV (docking container)
3. ALV alan kataloğu: düz yapıdan üret, ikon kolonları elle ekle
4. ALV satır bazında giriş izni, buton ve renk
5. ALV olaylarından PAI tetiklemek
6. Küçük ALV popup penceresi (dialogbox)
7. Serbest metin popup'ı (küçük harf korunur)
8. Dosya yükleme / açma (Z tablo, xstring)
9. Toplu güvenli okuma ve sayım
10. Onay popup'ı

---

## 1. Selection screen: iki temada aynı hizalı etiketler

`SELECT-OPTIONS`/`PARAMETERS`'ın otomatik etiketleri yeni temada sağa yaslanır. Etiketi açık `COMMENT` olarak yaz:

```abap
SELECTION-SCREEN BEGIN OF SCREEN 9450 TITLE TEXT-450.
SELECTION-SCREEN BEGIN OF LINE.
  SELECTION-SCREEN COMMENT 1(30) TEXT-451.
  SELECTION-SCREEN POSITION 33.
  SELECT-OPTIONS s5_crnum FOR gs_header-zcrnum.
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN SKIP.
SELECTION-SCREEN BEGIN OF LINE.
  SELECTION-SCREEN COMMENT 1(30) TEXT-454.
  SELECTION-SCREEN POSITION 33.
  PARAMETERS r_appr RADIOBUTTON GROUP g450 DEFAULT 'X'.
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN END OF SCREEN 9450.
```

- Değişken adları, radio grupları ve DEFAULT değerleri aynı kalır; okuyan kod etkilenmez.
- Her `TEXT-nnn`'i ana programın text pool'una gir ve aktive et. Metni mevcut selection text'ten birebir kopyala (yazım farkları dahil), böylece kullanıcı farkı yalnızca hizada görür.
- Checkbox için de aynı satır kalıbı (`PARAMETERS p_x AS CHECKBOX`).

## 2. Tam ekran editlenebilir ALV (docking container)

Layout editörüne girmeden tablo ekranı kurmak için: ekranda yalnızca OK code alanı (`GV_OKCODE`), flow logic'te PBO/PAI modülü.

```abap
" Flow logic (SE51)
PROCESS BEFORE OUTPUT.
  MODULE pbo_0701.
PROCESS AFTER INPUT.
  MODULE pai_0701.
```

```abap
FORM show_grid.
  IF go_grid IS BOUND.
    go_grid->set_gridtitle( lv_title ).
    go_grid->refresh_table_display(
      EXPORTING is_stable = VALUE lvc_s_stbl( row = abap_true col = abap_true )
      EXCEPTIONS OTHERS = 1 ).
    RETURN.
  ENDIF.

  go_evt  = NEW lcl_event( ).
  go_dock = NEW cl_gui_docking_container( repid     = sy-repid
                                          dynnr     = '0701'
                                          side      = cl_gui_docking_container=>dock_at_top
                                          extension = 2000 ).
  go_grid = NEW cl_gui_alv_grid( i_parent = go_dock ).
  SET HANDLER go_evt->on_toolbar go_evt->on_user_command go_evt->on_button_click FOR go_grid.

  go_grid->set_table_for_first_display(
    EXPORTING
      is_layout            = VALUE lvc_s_layo( grid_title = lv_title
                                               zebra      = abap_true
                                               no_rowmark = abap_true
                                               stylefname = 'CELLTAB'
                                               info_fname = 'ROWCOLOR' )
      it_toolbar_excluding = VALUE ui_functions( ( cl_gui_alv_grid=>mc_fc_excl_all ) )
    CHANGING
      it_outtab            = gt_out
      it_fieldcatalog      = lt_fc
    EXCEPTIONS
      OTHERS               = 1 ).

  go_grid->register_edit_event( cl_gui_alv_grid=>mc_evt_modified ).
  go_grid->set_ready_for_input( 1 ).
ENDFORM.

MODULE pai_0701 INPUT.
  IF go_grid IS BOUND.
    go_grid->check_changed_data( ).     " son yazılan hücreyi al
    PERFORM sync_from_grid.             " gt_out -> gt_data
  ENDIF.
  CLEAR gv_okcode.
  CASE sy-ucomm.
    WHEN 'BACK' OR 'EXIT' OR 'CANC'.
      LEAVE TO SCREEN 0.
    " ...
  ENDCASE.
  CLEAR sy-ucomm.
ENDMODULE.

FORM grid_free.                         " CALL SCREEN dönüşünde çağır
  IF go_dock IS BOUND.
    go_dock->free( EXCEPTIONS OTHERS = 1 ).
  ENDIF.
  CLEAR: go_dock, go_grid.
  cl_gui_cfw=>flush( ).
ENDFORM.
```

- Ekranı çağıran yerde `CALL SCREEN 0701.` hemen ardından `PERFORM grid_free.` Böylece hangi yoldan çıkılırsa çıkılsın (Back, LEAVE TO SCREEN 0) bir sonraki açılış temiz başlar; mod değiştiğinde alan kataloğu da yeniden kurulur.
- `mc_fc_excl_all` standart araç çubuğunu kapatır; kendi butonlarını `toolbar` olayında ekle.

## 3. ALV alan kataloğu: düz yapıdan üret, ikon kolonları elle ekle

DDIC referanslı katalogu `CL_SALV_TABLE` ile düz tablodan üret (deep yapı kullanma), ekran-özel alanları elle ekle:

```abap
FORM get_fcat CHANGING ct_table TYPE STANDARD TABLE
                       ct_fcat  TYPE lvc_t_fcat.
  CLEAR ct_fcat.
  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_salv)
                              CHANGING  t_table      = ct_table ).
      ct_fcat = cl_salv_controller_metadata=>get_lvc_fieldcatalog(
                  r_columns      = lo_salv->get_columns( )
                  r_aggregations = lo_salv->get_aggregations( ) ).
    CATCH cx_salv_msg.
      RETURN.
  ENDTRY.
  LOOP AT ct_fcat ASSIGNING FIELD-SYMBOL(<ls_fc>).
    <ls_fc>-no_out = abap_true.          " varsayılan gizli, set_col ile açılır
  ENDLOOP.
ENDFORM.

" Kullanım: veri tablosundan katalog, ikon alanları elle
PERFORM get_fcat CHANGING gt_data lt_fc.
lt_fc = VALUE #( BASE lt_fc
  ( fieldname = 'ZSTATICON' inttype = 'C' intlen = 4 outputlen = 4 icon = abap_true no_out = abap_true )
  ( fieldname = 'ZATCHBTN'  inttype = 'C' intlen = 4 outputlen = 4 icon = abap_true no_out = abap_true ) ).
```

Çıktı tablosu, veri yapısını içerip ekran alanlarını ekler:

```abap
TYPES: BEGIN OF ty_out.
         INCLUDE TYPE ty_data.          " düz, SELECT bu tipe yapılır
TYPES:   zstaticon TYPE icon_d,
         zatchbtn  TYPE icon_d,
         rowcolor  TYPE char4,
         celltab   TYPE lvc_t_styl,
       END OF ty_out.
```

## 4. ALV satır bazında giriş izni, buton ve renk

```abap
LOOP AT gt_data INTO DATA(ls_data).
  DATA(ls_out)    = CORRESPONDING ty_out( ls_data ).
  DATA(lv_active) = xsdbool( ls_data-zactstat = zcl_mm_chg_const=>co_actstat_open ).

  ls_out-zstaticon = SWITCH #( ls_data-zactstat
                       WHEN zcl_mm_chg_const=>co_actstat_open     THEN icon_led_inactive
                       WHEN zcl_mm_chg_const=>co_actstat_approved THEN icon_led_green ).
  ls_out-zatchbtn  = icon_attachment.

  " LVC_T_STYL sıralı tablodur (alan adına göre)
  ls_out-celltab = VALUE #(
    ( fieldname = 'ZATCHBTN'  style = cl_gui_alv_grid=>mc_style_button )
    ( fieldname = 'ZCLOSECMT' style = COND #( WHEN lv_active = abap_true
                                              THEN cl_gui_alv_grid=>mc_style_enabled
                                              ELSE cl_gui_alv_grid=>mc_style_disabled ) ) ).
  IF lv_active = abap_false.
    ls_out-rowcolor = 'C200'.           " işlem yapılamayan satır
  ENDIF.
  APPEND ls_out TO gt_out.
ENDLOOP.
```

Bu landscape'te var olduğu doğrulanan ikonlar: `icon_led_inactive`, `icon_led_yellow`, `icon_led_green`, `icon_led_red`, `icon_warning`, `icon_checked`, `icon_incomplete`, `icon_attachment`, `icon_change`, `icon_display`, `icon_create`, `icon_delete`.

Grid girişlerini veri tablosuna geri yazma (indeksle; iki tablo aynı sırada kuruldu):

```abap
FORM sync_from_grid.
  LOOP AT gt_out INTO DATA(ls_out).
    DATA(lv_idx) = sy-tabix.
    ASSIGN gt_data[ lv_idx ] TO FIELD-SYMBOL(<ls_data>).
    IF sy-subrc = 0.
      <ls_data>-zselect   = ls_out-zselect.
      <ls_data>-zclosecmt = ls_out-zclosecmt.
    ENDIF.
  ENDLOOP.
ENDFORM.
```

## 5. ALV olaylarından PAI tetiklemek

Araç çubuğu butonları ve hücre butonları ekran işlemi (CALL SCREEN, onay popup'ı, DB güncellemesi) yapacaksa olayda iş yapma; PAI'ye yönlendir. Ekranda OK code alanı olmalı.

```abap
CLASS lcl_event DEFINITION.             " TOP'ta, kullanımdan önce
  PUBLIC SECTION.
    METHODS on_toolbar      FOR EVENT toolbar      OF cl_gui_alv_grid IMPORTING e_object.
    METHODS on_user_command FOR EVENT user_command OF cl_gui_alv_grid IMPORTING e_ucomm.
    METHODS on_button_click FOR EVENT button_click OF cl_gui_alv_grid IMPORTING es_row_no.
ENDCLASS.

CLASS lcl_event IMPLEMENTATION.         " F01'de
  METHOD on_toolbar.
    APPEND VALUE #( function = 'BULK_CMT' icon = icon_change text = 'Isaretlilere aciklama yaz' )
      TO e_object->mt_toolbar.
  ENDMETHOD.
  METHOD on_user_command.
    cl_gui_cfw=>set_new_ok_code( e_ucomm ).
  ENDMETHOD.
  METHOD on_button_click.
    gv_click_row = es_row_no-row_id.
    cl_gui_cfw=>set_new_ok_code( 'ROW_BTN' ).
  ENDMETHOD.
ENDCLASS.
```

## 6. Küçük ALV popup penceresi (dialogbox)

Yeni dynpro açmadan küçük liste penceresi:

```abap
go_box = NEW cl_gui_dialogbox_container( width = 640 height = 240 top = 150 left = 250
                                         caption = lv_cap ).   " lv_cap TYPE c LENGTH 80
SET HANDLER go_evt->on_box_close FOR go_box.
go_box_grid = NEW cl_gui_alv_grid( i_parent = go_box ).
SET HANDLER go_evt->on_box_toolbar go_evt->on_box_command go_evt->on_box_dblclick FOR go_box_grid.
go_box_grid->set_table_for_first_display(
  EXPORTING is_layout            = VALUE lvc_s_layo( sel_mode = 'B' zebra = abap_true smalltitle = abap_true )
            it_toolbar_excluding = VALUE ui_functions( ( cl_gui_alv_grid=>mc_fc_excl_all ) )
  CHANGING  it_outtab = gt_box it_fieldcatalog = lt_fc
  EXCEPTIONS OTHERS = 1 ).

" Kapatma olayı
METHOD on_box_close.
  IF go_box IS BOUND.
    go_box->free( EXCEPTIONS OTHERS = 1 ).
  ENDIF.
  CLEAR: go_box, go_box_grid.
ENDMETHOD.
```

- Pencere zaten açıksa yeniden yaratma: `set_caption( )`, araç çubuğu değiştiyse `set_toolbar_interactive( )`, sonra `refresh_table_display( )`.
- Seçili satır: `get_selected_rows( IMPORTING et_index_rows = DATA(lt_rows) )`, boşsa `get_current_cell( IMPORTING e_row = lv_idx )`.
- Pencere içindeki işlem ana grid'i değiştiriyorsa önce ana grid'de `check_changed_data` + senkron, sonra veri güncellemesi, sonra iki grid'i de `refresh_table_display`.

## 7. Serbest metin popup'ı (küçük harf korunur)

```abap
DATA lt_fields TYPE STANDARD TABLE OF sval WITH EMPTY KEY.
DATA lv_rc     TYPE c LENGTH 1.

" TLINE-TDLINE: küçük harfe izin veren 132 karakterlik alan
lt_fields = VALUE #( ( tabname = 'TLINE' fieldname = 'TDLINE' fieldtext = 'Aciklama' field_obl = abap_true ) ).

CALL FUNCTION 'POPUP_GET_VALUES'
  EXPORTING  popup_title = 'Isaretli satirlara aciklama'
  IMPORTING  returncode  = lv_rc
  TABLES     fields      = lt_fields
  EXCEPTIONS OTHERS      = 1.
IF sy-subrc <> 0 OR lv_rc = 'A'.
  RETURN.
ENDIF.
DATA(lv_txt) = lt_fields[ 1 ]-value.
```

Uygulama tablosunun alanını (ör. `ZMM_CHG_CRACT-ZCLOSECMT`) referans verirsen domain küçük harfe izin vermiyorsa metin BÜYÜK HARF döner.

## 8. Dosya yükleme / açma (Z tablo, xstring)

```abap
" Yükleme
cl_gui_frontend_services=>file_open_dialog( CHANGING file_table = lt_files rc = lv_rc EXCEPTIONS OTHERS = 1 ).
IF sy-subrc <> 0 OR lt_files IS INITIAL.
  RETURN.
ENDIF.
DATA(lv_path) = CONV string( lt_files[ 1 ]-filename ).
cl_gui_frontend_services=>gui_upload( EXPORTING filename = lv_path filetype = 'BIN'
                                      IMPORTING filelength = lv_len
                                      CHANGING  data_tab = lt_solix
                                      EXCEPTIONS OTHERS = 1 ).
CALL FUNCTION 'SCMS_BINARY_TO_XSTRING'
  EXPORTING input_length = lv_len
  IMPORTING buffer       = lv_xstr
  TABLES    binary_tab   = lt_solix.
" sonra Z tabloya INSERT (zcontent = lv_xstr, sıra no = MAX + 1)

" Açma
CALL FUNCTION 'SCMS_XSTRING_TO_BINARY'
  EXPORTING buffer        = lv_content
  IMPORTING output_length = lv_len
  TABLES    binary_tab    = lt_bin.
cl_gui_frontend_services=>gui_download( EXPORTING filename = lv_path filetype = 'BIN' bin_filesize = lv_len
                                        CHANGING data_tab = lt_bin EXCEPTIONS OTHERS = 1 ).
cl_gui_frontend_services=>execute( EXPORTING document = lv_path EXCEPTIONS OTHERS = 1 ).
```

## 9. Toplu güvenli okuma ve sayım

Döngüde SELECT yerine bir kez grupla, hafızada eşle:

```abap
SELECT zdept, zquestno, zactno, COUNT(*) AS cnt
  FROM zmm_chg_actatch
  WHERE zcrnum = @gv_crnum
  GROUP BY zdept, zquestno, zactno
  INTO TABLE @DATA(lt_cnt).

LOOP AT gt_data ASSIGNING FIELD-SYMBOL(<ls_row>).
  <ls_row>-zatchcnt = VALUE #( lt_cnt[ zdept    = <ls_row>-zdept
                                       zquestno = <ls_row>-zquestno
                                       zactno   = <ls_row>-zactno ]-cnt OPTIONAL ).
ENDLOOP.
```

## 10. Onay popup'ı

```abap
CALL FUNCTION 'POPUP_TO_CONFIRM'
  EXPORTING
    titlebar       = 'Aksiyon Kapatma'
    text_question  = |{ lines( lt_sel ) } aksiyon kapatilacak. Emin misiniz?|
    text_button_1  = 'Evet'
    text_button_2  = 'Hayir'
    default_button = '2'
  IMPORTING
    answer         = lv_answer.
IF lv_answer <> '1'.
  RETURN.
ENDIF.
```
