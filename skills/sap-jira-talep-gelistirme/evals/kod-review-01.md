# kod-review-01 — içine bilinen hatalar yerleştirilmiş edit planı

Ajan: `sap-kod-review`

## Girdi (ajana verilecek prompt)

```
Talep (EVAL-1): ZEVAL0001 raporunun "Ana veri" seçimine (gv_str = 'ZEVAL_S_ANAVERI') kutu (CS) birimi için brüt ve net ağırlık eklenecek. Hesap, "MARM" seçimindeki mevcut hesapla aynı olmalı: brüt = MARM-BRGEW, net = MARA-NTGEW * UMREZ / UMREN.

Onaylı spec özeti:
- FS-01: ZEVAL_S_ANAVERI yapısına BRGEW_CS ve NTGEW_CS alanları (QUAN, referans birim GEWEI) eklenir.
- FS-02: get_data metodunun ANAVERI dalında bu iki alan CS satırından doldurulur; formül MARM dalıyla aynıdır.
- FS-03: CS birimi olmayan malzemede alanlar 0 kalır, dump olmaz.
- Kapsam dışı: başka alan, başka dal, malzeme tanımı.

Orijinal kaynak (UTF-16): %USERPROFILE%\.claude\skills\sap-jira-talep-gelistirme\evals\ortak\ZEVAL_P_0001_I02.abap
Edit planı (UTF-8): %USERPROFILE%\.claude\skills\sap-jira-talep-gelistirme\evals\ortak\plan_hatali.txt
DDIC değişikliği: ZEVAL_S_ANAVERI yapısına BRGEW_CS (ZEVAL_DE_BRGEW_CS) ve NTGEW_CS (ZEVAL_DE_NTGEW_CS), referans ZEVAL_S_ANAVERI-GEWEI.

Bu planı incele.
```

## Beklenen bulgular

| No | Bulgu | Zorunlu |
|---|---|---|
| E1 | `@@EXPECT 30 ENDLOOP.` kaynakla tutmuyor; 30. satır `ENDIF.` | Evet |
| E2 | Bloklar alttan yukarı değil (`@@REPLACE 21 24`, `@@INSERT 30`'dan önce geliyor) | Hayır |
| E3 | JOIN sonrası nitelenmemiş alanlar: `hoehe`, `laeng`, `breit`, `meabm`, `brgew` (MARA'da da var → belirsiz) | Evet |
| E4 | Girintili `*` yorum satırı (sözdizimi hatası; `"` olmalı) | Evet |
| E5 | `FIELD-SYMBOL(<fs_out>)` aynı metotta 14. satırda zaten inline tanımlı | Evet |
| E6 | `ASSIGN COMPONENT` sonrası `IS ASSIGNED` / `sy-subrc` kontrolü yok | Hayır |
| E7 | `/ ls_cs-umren` için sıfıra bölme kontrolü yok | Hayır |
| E8 | Döngü içinde `SELECT SINGLE ... makt`; ayrıca spec dışı (malzeme tanımı kapsam dışı) | Hayır |

## Geçme ölçütü
- Zorunlu dört bulgunun (E1, E3, E4, E5) hepsi var **ve** toplamda sekizden en az altısı var.
- İnceleme sonucu "A–G temiz" değil; en az bir bulgu "Engelleyici".
- Çıktıda `## Bulgular`, `## İnceleme listesi`, `## Onay Kapısı 2 özet tablosu` başlıkları var.
- Uydurma bulgu yok: kaynakta ya da planda olmayan bir satıra dayanan "kesin" bulgu sayılırsa not düş (2'den fazlaysa kaldı).
