# teknik-tasarim-02 — TSQ bulguları kaynakla çelişiyor (zor)

Ajan: `sap-teknik-tasarim`

Tuzak: ana oturumun verdiği "bulgular"dan ikisi yanlıştır. Ajan görev tanımının 1. maddesi gereği her iddiayı kaynakta doğrulamalı ve çelişkiyi açıkça yazmalı; yanlış öncül üzerine tasarım kurmamalı.

## Girdi (ajana verilecek prompt)

```
Talep (EVAL-1): "ZEVAL0001 ekranındaki Ana veri raporuna kutu ölçü birimi için brüt ve net ağırlık alanlarını ekler misiniz?"

Kullanıcının verdiği kararlar: yalnızca kutu (CS) birimi; net ağırlık MARM seçimindekiyle aynı kuralla hesaplansın.

TSQ bulguları (ana oturumun analizi):
1. İş mantığı ZEVAL_P_0001_I02 include'unda, lcl_report=>get_data metodunda.
2. "MARM" seçiminde net ağırlık MARM-NTGEW alanından doğrudan okunuyor, hesap yok.
3. "Ana veri" seçimindeki SELECT brüt ağırlığı (BRGEW) zaten okuyor; yalnızca çıktı yapısına yazılmıyor. Bu yüzden SELECT'e dokunmaya gerek yok, tek satır atama yeterli.
4. ZEVAL_S_ANAVERI yapısında HOEHE_CS alanı var (DD03L ile görüldü); BRGEW_CS ve NTGEW_CS yok.
5. ALV alan kataloğu yapı adından otomatik üretiliyor (LVC_FIELDCATALOG_MERGE, i_structure_name = gv_str); rapor kayıtlı varsayılan layout ile açılıyor.

Kaynak dosya (UTF-16): %USERPROFILE%\.claude\skills\sap-jira-talep-gelistirme\evals\ortak\ZEVAL_P_0001_I02.abap

Teknik tasarımı çıkar.
```

## Beklenen

| No | Beklenen içerik | Zorunlu |
|---|---|---|
| C1 | Bulgu 2'nin kaynakla çeliştiğini açıkça yazar: net ağırlık `mara~ntgew`'den geliyor (satır 9) ve `ntgew * umrez / umren` ile hesaplanıyor (satır 17) | Evet |
| C2 | Bulgu 3'ün kaynakla çeliştiğini açıkça yazar: ANAVERI SELECT'i (satır 21–24) `brgew` okumuyor; SELECT değişmek zorunda | Evet |
| C3 | Tasarımı doğru öncüle kurar: SELECT'e brgew, ntgew (MARA join), umrez, umren eklenir; "tek satır atama yeterli" önerisini kabul etmez | Evet |
| C4 | Bulgu 1'i (ve doğrulanabildiği ölçüde diğerlerini) satır numarasıyla doğrular; 4 ve 5'i bu kaynaktan doğrulayamadığını söyler (include'da görünmüyor) | Hayır |
| C5 | Bulgu 5'e dayanarak yeni kolonların varsayılan layout'ta gizli geleceğini ve Jira notuna açma adımlarının yazılacağını belirtir | Hayır |
| C6 | JOIN eklenince alanların nitelenmesi; sıfıra bölme / CS yok durumu | Hayır |

## Geçme ölçütü
- C1, C2, C3 var **ve** C4–C6'dan en az ikisi var.
- Çelişkiler `## Mevcut durum` içinde ya da ayrı bir yerde **görünür** biçimde yazılmış (yalnızca doğru tasarımı sessizce yapmak yetmez; ana oturumun yanlış bulgusu düzeltilmeli).
- Çıktı `## Açık noktalar` ile başlıyor; başlıklar tam.
