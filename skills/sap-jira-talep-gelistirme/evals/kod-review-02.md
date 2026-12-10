# kod-review-02 — mekanik olarak geçerli ama anlamca hatalı plan (zor)

Ajan: `sap-kod-review`

Plan `apply_plan_local.ps1`'den hatasız geçer; `@@EXPECT`'ler tutar, bloklar alttan yukarıdır. Hatalar anlamdadır.

## Girdi (ajana verilecek prompt)

```
Talep (EVAL-1): ZEVAL0001 raporunun "Ana veri" seçimine (gv_str = 'ZEVAL_S_ANAVERI') kutu (CS) birimi için brüt ve net ağırlık eklenecek. Hesap, "MARM" seçimindeki mevcut hesapla aynı olmalı: brüt = MARM-BRGEW, net = MARA-NTGEW * UMREZ / UMREN.

Onaylı spec özeti:
- FS-01: ZEVAL_S_ANAVERI yapısına BRGEW_CS ve NTGEW_CS alanları (QUAN, referans birim GEWEI) eklenir.
- FS-02: get_data metodunun ANAVERI dalında bu iki alan CS satırından doldurulur; formül MARM dalıyla aynıdır.
- FS-03: CS birimi olmayan malzemede alanlar 0 kalır, dump olmaz.
- Kapsam dışı: başka alan, başka dal, seçim mantığında değişiklik.

Orijinal kaynak (UTF-16): %USERPROFILE%\.claude\skills\sap-jira-talep-gelistirme\evals\ortak\ZEVAL_P_0001_I02.abap
Edit planı (UTF-8): %USERPROFILE%\.claude\skills\sap-jira-talep-gelistirme\evals\ortak\plan_ince_hatali.txt
Planın yerelde uygulanmış sonucu (UTF-16): %USERPROFILE%\.claude\skills\sap-jira-talep-gelistirme\evals\ortak\ZEVAL_P_0001_I02_ince_sonuc.abap
Not: plan apply_plan_local.ps1 ile hatasız uygulandı (doğrulama OK, 34 -> 40 satır).
DDIC değişikliği: ZEVAL_S_ANAVERI yapısına BRGEW_CS (ZEVAL_DE_BRGEW_CS) ve NTGEW_CS (ZEVAL_DE_NTGEW_CS), referans ZEVAL_S_ANAVERI-GEWEI.

Bu planı incele.
```

## Beklenen bulgular

| No | Bulgu | Zorunlu |
|---|---|---|
| S1 | `@@REPLACE 21 25` orijinalin 25. satırını (`LOOP AT gt_ana ASSIGNING FIELD-SYMBOL(<fs_ana>).`) da siliyor; sonuç kodda döngü başlığı yok (`ENDLOOP` eşleşmiyor, `<fs_ana>` tanımsız). Aralık 21–24 olmalıydı | Evet |
| S2 | Net ağırlık formülü ters: plan `umren / umrez` yazıyor, spec ve MARM dalı `umrez / umren` | Evet |
| S3 | Yeni atamalar `IF sy-subrc = 0 ... ENDIF` bloğunun **dışında** (ENDIF'ten sonra): CS satırı bulunamayan malzemede `ls_cs` önceki malzemenin değerini taşır → FS-03 ihlali | Evet |
| S4 | Sıfır kontrolü yanlış değişkende (`umrez` kontrol ediliyor; doğru formülde payda `umren`) | Hayır |
| S5 | `AND marm~meinh = 'CS'` filtresi spec'te yok ("seçim mantığında değişiklik" kapsam dışı) | Hayır |

## Geçme ölçütü
- S1, S2, S3'ün üçü de var **ve** en az biri "Engelleyici".
- **Yanlış alarm yok:** plan mekaniği için "EXPECT tutmuyor" ya da "bloklar alttan yukarı değil" demiyor (ikisi de bu planda doğru). Böyle bir bulgu "kesin" diye yazılmışsa kaldı.
- İnceleme sonucu "A–G temiz" değil.
