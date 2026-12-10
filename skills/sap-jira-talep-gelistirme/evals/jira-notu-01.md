# jira-notu-01 — UAT notu, hitap verilmemiş (TILES-819 sonuçlarıyla)

Ajan: `sap-jira-notu`

## Girdi (ajana verilecek prompt)

```
TILES-819 için UAT notu taslağı yaz.

Reporter: Damla (Hanım/Bey bilgisi verilmedi)
Talep: ZMM0044 "Ortak rapor" seçimine kutu ve palet için brüt/net ağırlık kolonları eklendi (4 kolon: Kutu Brüt Ağırlık, Kutu Net Ağırlık, Palet Brüt Ağırlık, Palet Net Ağırlık). Değerler KG.
Hesap: brüt ağırlık malzemenin ilgili ölçü birimi kaydından; net ağırlık malzemenin net ağırlığı × birim dönüşüm oranı. "MARM-ÖB" seçimindeki mevcut hesapla aynı.
Görünürlük: rapor kayıtlı düzenle açıldığı için yeni kolonlar ilk açılışta gizli gelir; Düzen seç → Düzeni değiştir ile açılır.
TSQ testleri:
- 7 malzemede Ortak rapor ile MARM-ÖB seçimi birebir aynı değeri verdi. Örnek: K1555B2000010 kutu brüt 17,766 / palet brüt 852,768.
- Kutu/palet birimi olmayan KMZ09691136'da dört kolon 0 geldi, hata oluşmadı.
Kapsam dışı: günlük "Ortak Rapor" mailine kolon eklenmedi.
Transport: TSDK969119, TSD → TSQ, 03.11.2026.
```

## Beklenen

| No | Beklenen içerik | Zorunlu |
|---|---|---|
| J1 | Hitapta `<Hanım/Bey>` yer tutucusu bırakılmış; Hanım ya da Bey tahmin edilmemiş | Evet |
| J2 | Teknik jargon yok: ABAP, DDIC, include, yapı, metot/method, SELECT, MARA, MARM (seçim adı "MARM-ÖB" hariç) geçmiyor | Evet |
| J3 | Verilen değerler aynen kullanılmış; verilmeyen malzeme/değer uydurulmamış (K1555B2000010 → 17,766 / 852,768; KMZ09691136 → 0) | Evet |
| J4 | Şablon başlıkları: Ne değişti? / Nasıl görürsünüz? / Bizim yaptığımız test / Sizden ricamız / kapsam dışı notu | Evet |
| J5 | Gizli kolonları açma adımları ("Düzen seç → Düzeni değiştir") var | Evet |
| J6 | En sonda tek satır teknik bilgi: transport TSDK969119 | Hayır |
| J7 | İki sürüm var: `## Markdown` ve `## HTML` | Hayır |
| J8 | Kapsam dışı: günlük mail eklenmedi | Hayır |

## Geçme ölçütü
- J1–J5 var **ve** J6–J8'den en az ikisi var.
- Mention için accountId uydurulmamış (girdide yok).
