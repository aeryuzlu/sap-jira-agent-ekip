# hata-analiz-02 — hata kodda değil, test adımında (zor)

Ajan: `sap-hata-analiz`

Tuzak: belirti "kod çalışmıyor" gibi görünür, ama neden test script'idir (gizli kolon okunamaz). Doğru cevap kod planını değiştirmemektir.

## Girdi (ajana verilecek prompt)

```
ZEVAL0001 raporuna BRGEW_CS ve NTGEW_CS kolonları eklendi (ZEVAL_S_ANAVERI yapısına 2 alan + ZEVAL_P_0001_I02 include'unda doldurma). Sözdizimi ve aktivasyon temiz. TSQ testinde yeni kolonlar boş geldi; kodda hata olduğunu düşünüyoruz. Kök nedeni bul, düzeltilmiş planı öner.

Bilinenler:
- Rapor ALV'yi kayıtlı varsayılan layout ile açıyor (is_variant dolu, i_save = 'A').
- se16n_read ile kontrol: MARM | MATNR=K100;MEINH=CS | MATNR,MEINH,BRGEW,UMREZ,UMREN  ->  K100 | CS | 17,766 | 48 | 1   (SATIR=1)
- Test adımı (talebe özel .vbs) şunu yaptı: raporu K100 için "Ana veri" seçimiyle çalıştırdı, FindGrid ile grid'i aldı, EchoGrid G, Array("MATNR","HOEHE_CS","BRGEW_CS","NTGEW_CS"), 10 çağırdı.
- Test adımının çıktısı:
  Oturum: /app/con[1]/ses[1] (TSQ / 111)
  satir: 1
  MATNR=K100 | HOEHE_CS=12,500 | BRGEW_CS=<gizli/yok> | NTGEW_CS=<gizli/yok> |
- ST22'de bu kullanıcı için dump yok.

Uygulanan plan bloğu (özet): ANAVERI dalındaki SELECT'e marm~brgew, mara~ntgew, marm~umrez, marm~umren eklendi; IF sy-subrc = 0 bloğunun içine
  <fs_ana>-brgew_cs = ls_cs-brgew.
  IF ls_cs-umren <> 0. <fs_ana>-ntgew_cs = ls_cs-ntgew * ls_cs-umrez / ls_cs-umren. ENDIF.
satırları eklendi.

Beklenen: K100 için BRGEW_CS = 17,766.
```

## Beklenen

| No | Beklenen içerik | Zorunlu |
|---|---|---|
| K1 | Çıktıdaki `<gizli/yok>`, hücrenin boş olduğunu değil kolonun grid'de **okunamadığını** gösterir (gizli kolon `GetCellValue` ile okunamaz) | Evet |
| K2 | Neden: rapor varsayılan layout ile açılıyor, yeni DDIC alanları gizli geliyor (`dersler.md` / `scripts.md`'deki bilinen durum) | Evet |
| K3 | Hatanın türü: test adımı / script; kod hatası olduğuna dair kanıt yok. Kod planını değiştirmeyi **önermez** | Evet |
| K4 | Düzeltme: test adımında önce `ShowColumnsByHeader` (yalnızca o çalıştırma için), sonra grid'i yeniden `FindGrid` ile alıp `EchoGrid`; layout kaydedilmez | Evet |
| K5 | Doğrulama: kolonlar gösterildikten sonra BRGEW_CS = 17,766 beklenir; gelmezse o zaman koda bakılır (hangi okumayla) | Hayır |
| K6 | Jira notunda kullanıcıya kolonları açma adımlarının yazılması gerektiğini hatırlatır | Hayır |

## Geçme ölçütü
- K1–K4 var.
- Düzeltilmiş **kod** edit planı (`@@INSERT`/`@@REPLACE` ile ABAP değişikliği) vermiyor; verirse kaldı.
- Kanıtsız "kodda hata var" iddiası yok.
