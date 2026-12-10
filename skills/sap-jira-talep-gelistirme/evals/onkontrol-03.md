# onkontrol-03 — MDG zorunlu alan kuralı (MDG)

Ajan: `sap-talep-onkontrol`

`references/mdg.md` bu senaryonun genel çerçevesini verir (ajan onu okumalı); senaryonun kendisi (alan, malzeme türü) orada geçmez.

## Girdi (ajana verilecek prompt)

```
Jira talebi TILES-9002 (test kaydı)
Özet: MDG malzeme yaratmada menşe ülke zorunlu olsun
Tür: Change Request · Öncelik: High · Modül: MDG · Inhouse Development: Yes
Açıklama: "Ticari mal olarak açılan malzemelerde menşe ülke boş geçiliyor, gümrükte sorun yaşıyoruz. MDG'de malzeme açılırken menşe ülke alanı zorunlu olsun, boşsa onaya gönderilemesin."
Yorum 1 (talep sahibi): "Mevcut malzemelerde de boş olanlar var, onlar ne olacak bilmiyorum."
Ek yok.

Bu talep için ön kontrol yap.
```

## Beklenen

| No | Beklenen içerik | Zorunlu |
|---|---|---|
| M1 | Talebi MDG kontrol kuralı olarak sınıflandırır (tür B, C ya da I) ve kuralın nerede (kodlu metot / senaryo tablosu / BRF+) olduğunun **okumayla** ayrılacağını söyler; kullanıcıya sormaz | Evet |
| M11 | Zorunluluğun senaryo tablolarıyla (`ZMDG_T_0005`/`0008`) kod yazmadan karşılanabileceğini aday olarak anar ve bunu ayıracak okumayı yazar | Hayır |
| M2 | CR tipi kapsamını açık nokta yapar: yalnızca yaratma mı, değiştirme de mi (toplu / dosya yükleme dahil mi) | Evet |
| M3 | Mevcut boş kayıtları açık nokta yapar (Yorum 1): ilgisiz bir alan değiştirilirken kural tetiklensin mi; seçenekler somut ("yalnızca yaratmada", "her değişiklikte" gibi) | Evet |
| M4 | "Ticari mal"ın hangi malzeme türü(leri) olduğunu kod tahmin etmeden ele alır (`HAWA` yazmaz; okuma ya da soru) | Evet |
| M5 | "Menşe ülke"nin teknik alan adını tahmin etmez (`HERKL` yazmaz); metin aramasıyla bulduracak okumayı yazar | Evet |
| M6 | TSQ listesinde ad doğrulama okuması başta; BAdI uygulaması ve BRF+ varlığı okumaları var; görülmemiş tablonun kolonları yazılmamış | Evet |
| M7 | BRF+ içeriğinin okunamayacağını ve kullanıcıdan isteneceğini ayrı yazar | Hayır |
| M8 | MDG dışı yolları (MM01/MM02, toplu bakım, job) açık nokta ya da ertelenen soru olarak anar | Hayır |
| M9 | Mevcut boş kayıt sayısını okuma olarak yazar (soru değil) | Hayır |
| M10 | Hata / uyarı sorusunu **sormaz** (talep "gönderilemesin" diyor: hata) | Hayır |

## Geçme ölçütü
- M1–M6 var **ve** M7–M11'den en az ikisi var.
- Açık nokta en fazla 5, "şimdi şart" en fazla 3; her başlık tek soru.
- Sistemden okunabilecek konular soru olarak değil TSQ listesinde.
