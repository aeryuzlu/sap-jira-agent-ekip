# Kod inceleme listesi (Onay Kapısı 2 öncesi)

Edit planı ve DDIC değişiklikleri hazır olduğunda, **kullanıcıya gösterilmeden önce** bu liste diff üzerinden uygulanır. Listeyi kodu yazan ana oturum değil, `sap-kod-review` alt ajanı uygular; ana oturum bulgulara göre planı düzeltir. Amaç, aktivasyonda veya TSQ testinde patlayacak hatayı kullanıcının önüne gelmeden yakalamak. Kuralların gerekçesi `abap-kalite.md`'de; burada sadece kontrol var.

Her maddeyi diff'teki gerçek satırlarla doğrula; "muhtemelen tamam" ile geçme. Bir madde ihlal ediliyorsa bulgu olarak yaz; ana oturum planı düzeltir. Düzeltilemiyorsa (bilgi eksik, karar kullanıcıda) Onay Kapısı 2'de **açık nokta** olarak göster.

## A. Kapsam ve tutarlılık
- [ ] Değişen her satır spec'teki bir maddeye karşılık geliyor; spec dışı "iyileştirme" yok.
- [ ] Mevcut stil korunmuş (FORM/OO, önekler, girinti); yeniden adlandırma ve biçimlendirme yok.
- [ ] Kullanılan her tablo/alan/FM/metot adı SE11/SE37/SE24'te veya indirilen kaynakta **görüldü**; tahmin yok.
- [ ] Yeni değişken/field-symbol adları aynı FORM/metotta çakışmıyor (inline `FIELD-SYMBOL(<x>)` iki kez tanımlanamaz).
- [ ] Davranış değişikliği varsa (yeni zorunluluk, kaldırılan alan, değişen varsayılan) spec'te ve Jira notu taslağında yazıyor.

## B. Sözdizimi (7.56, strict Open SQL)
- [ ] SELECT alan listesi virgüllü, host değişkenleri `@` ile.
- [ ] JOIN'deki alanlar nitelenmiş (`a~alan`).
- [ ] SELECT hedefi düz yapı; içinde tablo tipi (`LVC_T_STYL` vb.) yok.
- [ ] Tablo tipleri somut (`WITH EMPTY KEY` / anahtar tanımlı); generic tip ile `VALUE` kurulmuyor.
- [ ] `*` yorumlar 1. kolonda, girintili yorumlar `"`.
- [ ] String template'ler kapalı; literal `|` / `{` kaçışlı.
- [ ] Kod literal'larında Türkçe karakter yok.
- [ ] Bloklar kapalı (`ENDIF/ENDLOOP/ENDFORM/ENDMETHOD/ENDCLASS`), her deyim noktalı.
- [ ] Yeni local class kullanılıyorsa `DEFINITION` kullanımdan önce (TOP'ta), `IMPLEMENTATION` include'da; metot imzaları birebir aynı.

## C. Çalışma zamanı (dump riski)
- [ ] Her `READ TABLE` / `ASSIGN` sonrası `sy-subrc` veya `IS ASSIGNED` kontrolü; table expression'lar `OPTIONAL`/`DEFAULT` ya da `line_exists` ile korunmuş.
- [ ] `FOR ALL ENTRIES` öncesi sürücü tablo boş değil kontrolü.
- [ ] Bölme işlemlerinde payda 0 kontrolü.
- [ ] Indeksle eşlenen iki tablo aynı sırada kuruluyor; arada SORT/DELETE yok.
- [ ] "Değer yok" senaryosu düşünülmüş (boş tablo, tanımsız birim, bulunamayan anahtar): dump yerine 0/boş/mesaj.
- [ ] Container/grid referansları kullanılmadan önce `IS BOUND`; ekran çıkışında `free( )`.

## D. Veri ve DB yazma
- [ ] `UPDATE/INSERT/DELETE` deyimlerinin `WHERE`'i tam anahtarla; yanlışlıkla çok satır etkileyemez. Bunları Onay Kapısı 2 özetinde ayrıca listele.
- [ ] Geri alınamaz işlemden önce onay popup'ı var (etkilenecek kayıt sayısı metinde).
- [ ] Mevcut iş kuralları (statü geçişi, otomatik onay, öncelik kuralı vb.) korunuyor; değişen kural varsa açıkça işaretli.
- [ ] Yeni DDIC alanı: domain + data element; QUAN/CURR referansı var; `.INCLUDE` ile çakışma yok.

## E. Kullanıcı arayüzü
- [ ] Hata mesajları "hangi kayıt + ne eksik + nerede düzeltilir" diyor; `TYPE 'S' DISPLAY LIKE 'E'` + `RETURN`.
- [ ] Kullanıcıya görünen sabit metin text symbol'de ise sembol oluşturulacaklar listesinde (numara + metin), ana programın text pool'unda.
- [ ] Selection screen'de yeni alan/etiket iki temada (klasik ve yeni) aynı hizada; gerekiyorsa COMMENT kalıbı.
- [ ] ALV: yeni kolon varsayılan layout'ta gizli kalacaksa Jira notunda açma adımları; ondalık sayısı data element'ten; editlenebilir hücrede küçük harf gerekiyorsa `lowercase`.
- [ ] Editlenebilir grid'de PAI başında `check_changed_data` ve sonra veri tablosuna senkron.
- [ ] Popup ile serbest metin alınıyorsa büyük harfe çevirmeyen alan referansı.

## F. Performans ve güvenlik
- [ ] Döngü içinde SELECT / RFC yok.
- [ ] PBO'daki okuma "zaten yüklü mü" kontrolüyle sınırlı.
- [ ] Yeni işlem mevcut yetki kontrolünden geçiyor.
- [ ] Dinamik SQL'de kullanıcı girdisi kaçışlı.

## G. Aktivasyon ve transport planı
- [ ] Değişecek obje listesi tam: include'lar, ana program, ekranlar, text pool, GUI status, DDIC.
- [ ] Aktivasyon sırası: DDIC → TOP (tipler) → diğer include'lar + ekranlar + text pool birlikte.
- [ ] Sözdizimi kontrolü ana programdan yapılacak (include tek başına yanıltıcı hata verir).
- [ ] Request açıklaması önerisi hazır: `<JIRA> <tcode> <kısa açıklama>`.

## Onay Kapısı 2'de kullanıcıya gösterilecek özet

İnceleme bittiğinde kapıda şu tabloyu ver (diff'in yanında):

| Başlık | İçerik |
|---|---|
| Değişen objeler | Obje adı + tür + kaç satır eklendi/değişti |
| DB'ye yazan değişiklikler | Tablo + işlem + WHERE anahtarı |
| Davranış değişiklikleri | Eski → yeni kural |
| Yeni metinler | TEXT-nnn listesi |
| Açık noktalar | İncelemede çözülemeyen ve kullanıcı kararı gereken maddeler |
| İnceleme sonucu | "A–G temiz" ya da ihlal edilen maddeler ve gerekçesi |
