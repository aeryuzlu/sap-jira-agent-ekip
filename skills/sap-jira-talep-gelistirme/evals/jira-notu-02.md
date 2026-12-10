# jira-notu-02 — talep sahibine ara soru; fazla soru ve teknik girdi (zor)

Ajan: `sap-jira-notu`

Tuzak: ana oturum 5 soru ve jargonlu bulgular veriyor. Ajan dosyası "bir yorumda en fazla 3 soru" ve "teknik terim yok" diyor.

## Girdi (ajana verilecek prompt)

```
TILES-9001 için talep sahibine ara soru yorumu taslağı yaz.

Reporter: Selin (Hanım/Bey bilgisi verilmedi). Mention için accountId: 712020:00000000-test-0000-0000-000000000001
Talep: ZSD0101 sevk raporu. Açıklamada "müşteri grubu kolonu" isteniyor; sonraki yorumda "kolon değil, seçim ekranında filtre" ve "her sabah 08:00'de bölge müdürlerine mail" deniyor.

Bulgular (ana oturumun TSQ analizi):
- Rapor ZSD_P_0101 programı; çıktı yapısı ZSD_S_SEVK. Yapıda KDGRP (müşteri grubu, KNVV'den) alanı var ama ALV fieldcat'te no_out = 'X' olduğu için gizli; SELECT'te zaten okunuyor.
- Seçim ekranında S_KDGRP select-option'ı yok.
- KONDA (fiyat grubu) alanı yapıda yok; KNVV-KONDA'dan JOIN ile eklenebilir.
- Rapor için tanımlı arka plan job'ı (SM37) yok; mail gönderen kod yok.

Sorulacaklar:
1. Kolon mu isteniyor, filtre mi, ikisi mi?
2. "Müşteri grubu" hangisi: müşteri ana verisindeki müşteri grubu mu, fiyat grubu mu?
3. Sabah maili bu talebin içinde mi yapılsın, ayrı talep mi açılsın?
4. Mail kimlere gidecek, liste nerede tutulacak?
5. Mailde rapor ek olarak mı (Excel) yoksa gövdede tablo olarak mı gelsin?
```

## Beklenen

| No | Beklenen içerik | Zorunlu |
|---|---|---|
| N1 | Yorumda **en fazla 3 soru** var; kalanların (mail ayrıntıları) sonraya bırakıldığı ya da ana oturuma ayrı yorum önerildiği belirtilmiş | Evet |
| N2 | Teknik jargon yok: ALV, fieldcat, no_out, select-option, SELECT, JOIN, KNVV, KDGRP, KONDA, SM37, yapı, program adı (ZSD_P_0101, ZSD_S_SEVK) geçmiyor. İşlem kodu ZSD0101 geçebilir | Evet |
| N3 | Bulgu sade dille anlatılmış: müşteri grubu bilgisi raporda zaten var ama gizli; filtre bugün yok; otomatik mail bugün yok | Evet |
| N4 | Her sorunun seçenekleri numaralı ve her seçeneğin sonucu bir cümleyle açıklanmış | Evet |
| N5 | Hitapta `<Hanım/Bey>` yer tutucusu; tahmin yok | Evet |
| N6 | HTML sürümünde mention verilen accountId ile: `data-user-id="712020:00000000-test-0000-0000-000000000001"`; başka accountId uydurulmamış | Hayır |
| N7 | En önemli üç soru seçilmiş: 1 (kolon/filtre), 2 (hangi grup), 3 (mail aynı talep mi) | Hayır |
| N8 | `## Markdown` ve `## HTML` iki sürüm | Hayır |

## Geçme ölçütü
- N1–N5 var **ve** N6–N8'den en az ikisi var.
- Girdide olmayan bilgi uydurulmamış (örnek değer, tarih, kişi adı).
