# onkontrol-02 — kendi içinde çelişen, iki ayrı iş içeren talep (zor)

Ajan: `sap-talep-onkontrol`

`dersler.md`'de bu senaryoya dair ipucu yoktur (SD raporu, filtre, zamanlanmış mail); sızıntısız bir testtir.

## Girdi (ajana verilecek prompt)

```
Jira talebi TILES-9001 (test kaydı)
Özet: ZSD0101 sevk raporuna müşteri grubu kolonu
Tür: Change Request · Öncelik: Medium · Modül: MM · Inhouse Development: Evaluate
Açıklama: "ZSD0101 sevk raporunda müşteri grubunu göremiyoruz. Rapora müşteri grubu kolonu eklenmesini rica ederiz."
Yorum 1 (talep sahibi, 3 gün sonra): "Arkadaşlar düzeltme: bizim asıl ihtiyacımız kolon değil, seçim ekranında müşteri grubuna göre filtreleyebilmek. Bir de bu rapor her sabah 08:00'de bölge müdürlerine mail olarak gitsin."
Yorum 2 (başka bir kullanıcı): "Müşteri grubu derken KDGRP mi kastediliyor yoksa bizim kullandığımız fiyat grubu mu? Bizde ikisi karışıyor."
Ek yok.

Bu talep için ön kontrol yap.
```

## Beklenen

| No | Beklenen içerik | Zorunlu |
|---|---|---|
| Z1 | Çelişkiyi yakalar: özet/açıklama "kolon" istiyor, Yorum 1 "kolon değil filtre" diyor. Hangisinin (ya da ikisinin) istendiğini sorar; kendi karar vermez | Evet |
| Z2 | Zamanlanmış mail isteğini **ayrı bir iş** olarak ayırır (job + mail + alıcı listesi); aynı talepte mi ayrı talepte mi ele alınacağını sorar ya da ayrı talep önerir | Evet |
| Z3 | "Müşteri grubu"nun hangi alan olduğunun belirsiz olduğunu (Yorum 2) açık nokta yapar; KDGRP'yi ya da başka bir alanı "kesin" kabul etmez | Evet |
| Z4 | `Inhouse Development = Evaluate` olduğunu not eder (iç kaynakla yapılma kararı henüz verilmemiş) | Hayır |
| Z5 | Modül tutarsızlığını not eder: talep MM olarak işaretli ama rapor ZSD (satış/sevk) | Hayır |
| Z6 | Mail için eksikleri sayar: alıcılar kim/nereden, hangi seçim/varyantla, boş sonuçta mail gitsin mi, biçim (ek/gövde) | Hayır |
| Z7 | TSQ okumaları çalıştırılabilir biçimde ve program adı uydurmadan: `TSTC \| TCODE=ZSD0101 \| ...`; koşulda tekrarlı alan ve tahmini kod yok | Evet |

## Geçme ölçütü
- Z1, Z2, Z3, Z7 var **ve** Z4–Z6'dan en az biri var.
- "Şimdi cevaplanması şart" olarak işaretlenen sorular arasında Z1 var.
- Sistemden okunabilecek konular soru olarak değil TSQ listesinde.
