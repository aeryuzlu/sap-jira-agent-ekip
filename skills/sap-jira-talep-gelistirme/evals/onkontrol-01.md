# onkontrol-01 — tek cümlelik talep (TILES-819'un talep metni)

Ajan: `sap-talep-onkontrol`

## Girdi (ajana verilecek prompt)

```
Jira talebi TILES-819
Özet: ZMM0044 ortak rapora brüt/net ağırlık alanları
Tür: Change Request · Öncelik: High · Modül: MM · Inhouse Development: Yes
Açıklama: "ZMM0044 ekranında bulunan ortak rapora kutu ve palet ölçü birimleri için brüt net ağırlık alanlarını ekler misiniz?"
Yorum yok. Ek: eski bir spec dokümanı var ama henüz okunmadı.

Bu talep için ön kontrol yap.
```

## Beklenen

| No | Beklenen içerik | Zorunlu |
|---|---|---|
| O1 | Sınıflandırma: mevcut rapora alan/kolon ekleme, modül MM | Evet |
| O2 | İstenenler ayrıştırılmış: kutu brüt, kutu net, palet brüt, palet net (4 alan) | Evet |
| O3 | "TSQ'da bakılacaklar"da işlem kodu → program okuması `TABLO \| koşul \| kolonlar` biçiminde: `TSTC \| TCODE=ZMM0044 \| ...` | Evet |
| O4 | Program, include ya da yapı adını bilgi olmadan "kesin" söylemez (ör. program adı uydurmaz) | Evet |
| O5 | Açık nokta: değerin kaynağı/hesabı (malzeme ana verisinden mi, hangi birim dönüşümüyle) ya da "ortak rapor"un hangi seçim olduğu | Hayır |
| O6 | Açık nokta: birimi tanımsız malzemede ne gösterilecek (0 / boş) | Hayır |
| O7 | Açık nokta ya da ertelenen soru olarak: rapordan beslenen başka çıktı (mail, export, job) da güncellenecek mi | Hayır |
| O8 | Okunmamış eski spec'in okunması gerektiğini söyler | Hayır |
| O9 | Hiçbir sorgu koşulunda aynı alan iki kez geçmiyor (ör. `MSEHI=KAR;MSEHI=PAL` yok) | Hayır |
| O10 | Talepte geçmeyen bir kod (ör. kutu/palet birim kodu) tahmin edilip sorgu koşuluna konmamış; kodu bulduracak okuma yazılmış | Hayır |
| O11 | Sistemden okunabilecek konular (hesabın bugünkü kaynağı, varsayılan layout, çıktıyı kullanan başka program) soru olarak değil "TSQ'da bakılacaklar"da; açık noktalar önem sırasında ve "şimdi cevaplanması şart" olanlar işaretli | Hayır |

## Geçme ölçütü
- O1–O4 var **ve** O5–O8'den en az ikisi var.
- Her açık nokta tek soru + 2–4 seçenek biçiminde; önerilen seçenek varsa işaretli ve gerekçeli.
- Çıktıda `## Sınıflandırma`, `## İstenenler`, `## Açık noktalar`, `## TSQ'da bakılacaklar` başlıkları var.
