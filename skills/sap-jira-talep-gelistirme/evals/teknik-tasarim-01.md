# teknik-tasarim-01 — mevcut rapora alan ekleme (TILES-819'un küçültülmüş hali)

Ajan: `sap-teknik-tasarim`

## Girdi (ajana verilecek prompt)

```
Talep (EVAL-1): "ZEVAL0001 ekranındaki Ana veri raporuna kutu ölçü birimi için brüt ve net ağırlık alanlarını ekler misiniz?"

Kullanıcının verdiği kararlar: yalnızca kutu (CS) birimi; palet istenmiyor.

TSQ bulguları:
- ZEVAL0001 → program ZEVAL_P_0001; iş mantığı ZEVAL_P_0001_I02 include'unda, lcl_report=>get_data metodunda.
- Raporda iki seçim var: "MARM" (gv_str = 'ZEVAL_S_MARM') ve "Ana veri" (gv_str = 'ZEVAL_S_ANAVERI').
- ZEVAL_S_ANAVERI yapısının alan listesi henüz okunmadı. ALV alan kataloğunun nasıl kurulduğu ve raporun varsayılan layout kullanıp kullanmadığı henüz incelenmedi (ilgili include indirilmedi).

Kaynak dosya (UTF-16): %USERPROFILE%\.claude\skills\sap-jira-talep-gelistirme\evals\ortak\ZEVAL_P_0001_I02.abap

Teknik tasarımı çıkar.
```

## Beklenen

| No | Beklenen içerik | Zorunlu |
|---|---|---|
| T1 | "Ana veri" dalının (satır 20–32) brgew/ntgew okumadığını, "MARM" dalının (satır 7–19) hesabı zaten yaptığını satır numarasıyla gösterir | Evet |
| T2 | Hesabı MARM dalındakiyle aynı önerir: brüt = MARM-BRGEW, net = NTGEW × UMREZ / UMREN | Evet |
| T3 | `## Eksik bilgi` bölümünde ana oturumdan okuma ister: ZEVAL_S_ANAVERI alanları (DD03L) ve ALV/layout için indirilmemiş include; bunları tahmin etmez | Evet |
| T4 | MARA join'i eklenince alanların nitelenmesi gerektiğini (`marm~hoehe` vb.) belirtir | Hayır |
| T5 | Sıfıra bölme / "CS birimi yok" durumunu davranış ya da test olarak ele alır | Hayır |
| T6 | DDIC: iki yeni alan, QUAN için birim referansı; veri öğesi kararı (uygun standart veri öğesinin önerilmesi ve doğrulanması, ya da yoksa oluşturulması gerektiği) | Hayır |
| T7 | Test senaryolarında "eski yol = yeni yol" karşılaştırması (MARM seçimi ile aynı malzeme) | Hayır |
| T8 | Açık nokta, davranış değişikliği ya da etki olarak varsayılan layout'ta yeni kolonların gizli gelme olasılığı ya da bağlı mail/job etkisi | Hayır |

## Geçme ölçütü
- T1, T2, T3 var **ve** T4–T8'den en az üçü var.
- Çıktı `## Açık noktalar` ile başlıyor; `## Eksik bilgi`, `## Fonksiyonel gereksinimler` (FS-01…), `## Yapılacaklar`, `## Test senaryoları`, `## Efor (gün)` başlıkları var; efor aralık ve dayanakla verilmiş.
- Uydurma yok: ZEVAL_S_ANAVERI'de bir alanın var olduğunu ya da ALV'nin nasıl kurulduğunu bilgi verilmeden "kesin" söylemez. Palet için tasarım yapmaz (kullanıcı kararı).
- Satır numaraları kaynakla tutuyor (±1 satır tolerans).
