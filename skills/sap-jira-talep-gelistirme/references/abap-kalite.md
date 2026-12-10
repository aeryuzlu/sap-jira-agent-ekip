# ABAP kod kalitesi rehberi

Bu dosya, mevcut bir Z programına değişiklik yaparken (Faz 1 tasarım, Faz 2 edit planı) uyulacak kuralları toplar. Hedef sistem **S/4HANA, SAP_BASIS 7.56**. Kurallar, yazılan kodun ilk denemede aktive olması, kod tabanıyla tutarlı görünmesi ve bir sonraki geliştiricinin kolayca okuması için var.

Kodu yazdıktan sonra `abap-inceleme-listesi.md` ile kontrol et. Hazır kalıplar `abap-kaliplar.md`, hata belirtisinden çözüme gitmek için `abap-hatalar.md`.

## İçindekiler
1. Temel ilke: cerrahi değişiklik
2. İsimlendirme ve stil
3. 7.56'da kullanılacak / kullanılmayacak sözdizimi
4. Open SQL
5. Internal table
6. Akış kontrolü, mesajlar, hata yönetimi
7. ALV
8. Dynpro ve selection screen
9. Metin, dil ve kodlama
10. DDIC değişiklikleri
11. Performans
12. Yetki ve güvenlik
13. Aktivasyon ve transport

---

## 1. Temel ilke: cerrahi değişiklik

Talepler genelde çalışan bir rapora alan/kolon/kural eklemektir. Kodun geri kalanı canlıda kullanılıyor; dokunduğun her satır regresyon riski taşır.

- **Sadece talebin gerektirdiği satırları değiştir.** Yanındaki eski kodu "iyileştirme", yeniden biçimlendirme, Pretty Printer'dan geçirme. Diff küçük kalırsa Onay Kapısı 2'de kullanıcı ne değiştiğini gerçekten görebilir.
- **Mevcut stile uy.** Program FORM/PERFORM ile yazılmışsa yeni mantığı da FORM olarak ekle; tek bir yeni özellik için class hiyerarşisi kurma. Program OO ise mevcut sınıfa metot ekle.
- **Mevcut isimleri koru.** Değişken, tablo veya FORM adını beğenmesen de yeniden adlandırma; Where-Used zinciri bozulur.
- **Ölü kod görürsen silme, raporla.** Senin değişikliğin bir şeyi kullanılmaz hale getirdiyse (ör. eski ekran, eski FORM) onu da silme; final raporunda "artık çağrılmıyor" diye listele. Silme kararı kullanıcının.
- **Davranış değişikliğini görünür kıl.** Bir kural değişiyorsa (ör. açıklama zorunluluğu ortak alandan satıra geçti) bunu spec'e ve Jira notuna yaz; kodun içinde saklı kalmasın.

## 2. İsimlendirme ve stil

Kod tabanı klasik önekleri kullanıyor; yeni kodda da aynısını kullan (tutarlılık, Clean ABAP'ın öneksiz önerisinden önce gelir).

| Kapsam | Önek | Örnek |
|---|---|---|
| Global değişken / yapı / tablo | `gv_` `gs_` `gt_` | `gt_close_act` |
| Lokal | `lv_` `ls_` `lt_` | `lv_cnt` |
| Nesne referansı | `go_` / `lo_` | `go_close_grid` |
| Exception | `lx_` | `lx_err` |
| FORM / metot parametresi | `iv_ iv_ it_ is_` / `ev_ et_ es_` / `cv_ ct_ cs_` / `rv_` | `USING iv_idx TYPE i` |
| Selection screen | `p_` (parametre), `s_` (select-option); aynı programda birden fazla ekran varsa ekran öneki (`s4_`, `s8_`) | `s8_crnum` |
| Field-symbol | `<ls_...>` / `<fs_...>`; aynı FORM'da tekrar tanımlanamaz, benzersiz ver | `<ls_bulk>` |
| Sabit | `gc_` / `lc_`, ya da projenin sabit sınıfı (`ZCL_MM_CHG_CONST=>CO_...`) | `gc_resp_owner` |

Stil:
- Yorumlar **neden** yapıldığını anlatsın; madde numarası/Jira no ile işaretle (`" 124: bölüm adı gösterilir`). Ne yaptığını anlatan yorum yazma.
- `*` yorum yalnızca 1. kolonda geçerli. Girintili satırda `"` kullan.
- Literal'larda Türkçe karakter kullanma (bkz. bölüm 9).
- Magic number yerine sabit: statü kodları, departman kodları, fonksiyon kodları için sabit veya sabit sınıfı.
- Boolean: `abap_true` / `abap_false`, `xsdbool( ... )`. `'X'` / `space` karşılaştırması yazma.

## 3. 7.56'da kullanılacak / kullanılmayacak sözdizimi

7.56'da güvenle kullanılabilenler (bu landscape'te aktive edilmiş kodda görüldü):
- Inline bildirim: `DATA(lv_x) = ...`, `FIELD-SYMBOL(<ls_x>)`, `INTO TABLE @DATA(lt_x)`, `MATCH OFFSET DATA(lv_off)`.
- Constructor ifadeleri: `VALUE #( )`, `VALUE #( BASE lt ( ... ) )`, `CORRESPONDING #( )`, `CONV #( )`, `COND #( )`, `SWITCH #( )`, `REDUCE`, `NEW #( )`, `FOR ... IN ... WHERE`.
- Table expression: `lt[ k = v ]`, `line_exists( )`, `lines( )`, `VALUE #( lt[ ... ]-f OPTIONAL )`.
- String template `|...{ }...|`, `+=` operatörü, `xsdbool( )`.
- Open SQL: `@` host değişkeni, virgüllü alan listesi, `SELECT ... FROM ... INTO @( VALUE #( ... ) )` ile INSERT, `COUNT(*)`, `GROUP BY`, `NOT EXISTS ( SELECT ... )` alt sorgu.

Kullanma:
- `TABLES`, header line'lı tablo, `OCCURS`, `RANGES` (yerine `TYPE RANGE OF`), `MOVE ... TO`, `COMPUTE`, `CONCATENATE` ile basit birleştirme (template kullan), `CREATE OBJECT` (yeni kodda; mevcutta varsa dokunma).
- Release'de olmayan metotları tahminle çağırma; şüphedeysen SE24/SE37'den imzayı oku. Geçmişte `set_importance` gibi var olmayan metotlar hata verdi.
- `SELECT ... ENDSELECT` döngüsü (toplu `INTO TABLE` kullan).

## 4. Open SQL

- Host değişkenleri `@` ile, alan listesi virgülle. Strict mod bir eksikte bütün SELECT'i reddeder.
- **Sadece gereken alanları seç.** `SELECT *` yalnızca tablonun tamamı gerçekten kullanılıyorsa.
- **Hedef yapı:** Pozisyonel `INTO` hatalı alana değer düşürür (geçmişte `ZMANDATORY` değeri `ZDEPT`'e düştü). Liste ile yapı birebir değilse `INTO CORRESPONDING FIELDS OF`.
- **Hedef yapı düz (flat) olmalı.** İçinde internal table (ör. ALV `CELLTAB`) olan bir yapıya SELECT yapma; düz yapıya oku, sonra `CORRESPONDING` ile çıktı tablosuna kopyala (bkz. `abap-kaliplar.md` → ALV).
- **JOIN'de alanları nitele** (`a~zactno`, `marm~hoehe`). Yeni bir tablo JOIN'e girince eski niteliksiz alan adları belirsizleşebilir.
- `FOR ALL ENTRIES` öncesi sürücü tablo boş mu kontrol et; boşsa tüm tabloyu çeker. Sonuç otomatik tekil değildir.
- `SELECT SINGLE` tam anahtarla. Tam anahtar yoksa `UP TO 1 ROWS` + `ORDER BY`.
- `LOOP` içinde `SELECT` yok. Toplu oku, hafızada eşle (`lt_cnt[ ... ]-cnt OPTIONAL` kalıbı).
- Text tablolarında `spras = @sy-langu` filtresini unutma.
- DB'ye yazan komutlarda (`UPDATE`, `INSERT`, `DELETE FROM`) `WHERE` koşulunu tam anahtarla yaz ve diff'te ayrıca işaretle; kullanıcı Onay Kapısı 2'de bunları özellikle görmeli.

## 5. Internal table

- Tablo tipini somut ver: `TYPE STANDARD TABLE OF ty_x WITH EMPTY KEY` (generic key tip `VALUE ty_t( )` ile kurulamaz).
- `READ TABLE` sonrası `sy-subrc` kontrol et; table expression bulunamazsa `CX_SY_ITAB_LINE_NOT_FOUND` atar. Güvenli okuma: `VALUE #( lt[ ... ] OPTIONAL )` veya `line_exists( )` + okuma.
- `ASSIGN lt[ idx ] TO FIELD-SYMBOL(<x>)` sonrası `IF sy-subrc = 0` veya `IS ASSIGNED`.
- İki tabloyu indeksle eşlerken (ör. ALV çıktı tablosu ↔ veri tablosu) aynı sırada oluşturulduklarını garanti et; aradaki `SORT`/`DELETE` eşlemeyi bozar.
- `CORRESPONDING #( )` adı eşleşen alanları kopyalar; adı farklı alanı unutma (`MAPPING` kullan).

## 6. Akış kontrolü, mesajlar, hata yönetimi

- Kullanıcı hatası: `MESSAGE '...' TYPE 'S' DISPLAY LIKE 'E'.` ardından `RETURN.` PAI'de `TYPE 'E'` ekranı kilitler; ancak alan kontrolünde (CHAIN/FIELD) bilinçli kullan.
- Mesaj metni kullanıcıya neyi düzelteceğini söylesin: "Aksiyon 001: kapatma açıklaması zorunludur (satırdaki Açıklama alanına girin)". Hangi kayıt + ne eksik + nerede düzeltilir.
- Geri alınamaz işlemden önce `POPUP_TO_CONFIRM` (kaç kayıt etkilenecek, metinde yaz). Varsayılan buton "Hayır" (`default_button = '2'`).
- Class-based exception: spesifik `CX_*` yakala; `CATCH cx_root` ile her şeyi yutma. Yakaladığını kullanıcıya veya log'a ilet.
- BAPI sonrası `RETURN` tablosunda `E`/`A` var mı kontrol et; varsa `BAPI_TRANSACTION_ROLLBACK`, yoksa `BAPI_TRANSACTION_COMMIT`.
- `EXCEPTIONS OTHERS = 1` ile çağırdığın FM/metotta `sy-subrc`'yi kontrol et ya da kontrol etmeme gerekçeni yoruma yaz.
- Sıfıra bölme, boş tablo, bulunamayan satır için "değer yok" senaryosunu düşün; dump yerine 0 / boş / mesaj.

## 7. ALV

Programdaki mevcut ALV türünü koru; türü değiştirmek talebin parçası değilse yapma.

| Tür | Ne zaman | Dikkat |
|---|---|---|
| `REUSE_ALV_GRID_DISPLAY` (slis) | Eski raporlar, salt okuma listeler | Alan eklerken fieldcat'e `seltext_*` ve `outputlen` ver |
| `CL_SALV_TABLE` | Salt okuma, hızlı rapor | Editlenebilir değildir; düzenleme gerekiyorsa `CL_GUI_ALV_GRID` |
| `CL_GUI_ALV_GRID` (LVC) | Düzenleme, buton, satır bazlı stil, olay | Container gerekir; olay sınıfı, `check_changed_data`, refresh yönetimi |

Kurallar:
- **Varsayılan layout yeni kolonları gizler.** Rapor `is_variant` + `i_save = 'A'` ile açılıyorsa yeni alan ilk açılışta görünmez; Jira notunda nasıl açılacağını yaz, layout'u sen kaydetme.
- Ondalık sayısı data element'ten gelir; fieldcat `decimals` tek başına yetmez.
- Editlenebilir grid'de PAI'nin ilk işi `go_grid->check_changed_data( )`. Yapılmazsa kullanıcının son yazdığı hücre işlenmez.
- Satır bazında giriş izni / buton için `stylefname` + `LVC_T_STYL` (sıralı tablo, alan adına göre). Renk için `info_fname` (`'Cxyz'`).
- `refresh_table_display( is_stable = VALUE #( row = abap_true col = abap_true ) )` ile kullanıcının kaydırma konumunu koru.
- Container'ı ekran çıkışında `free( )` et. Mod (ör. C/K) değiştikçe alan kataloğu değişiyorsa grid'i yeniden kur, eskisini yenileme.
- Hücre metni küçük harf kalsın istiyorsan fieldcat `lowercase = abap_true`.

## 8. Dynpro ve selection screen

- **Ekran düzenini GUI otomasyonuyla çizmek kırılgandır.** Yeni tablo/form ihtiyacında, ekrana boş bir dynpro (yalnızca OK code alanı) + kodda `CL_GUI_DOCKING_CONTAINER` içinde ALV tercih et. Layout editörüne yalnızca mevcut bir elemanın özelliğini değiştirmek için gir.
- `cl_gui_cfw=>set_new_ok_code( )` ile olaydan PAI tetikleyeceksen ekranda OK code alanı (ör. `GV_OKCODE`) tanımlı olmalı.
- PAI'de `sy-ucomm` işledikten sonra `CLEAR` et; yoksa sonraki Enter aynı fonksiyonu tekrar çalıştırır.
- Table control'da PAI `LOOP` içinde `MODIFY ... TRANSPORTING <alanlar>` yalnızca ekranda girişe açık alanları taşısın.
- **Selection screen etiketleri yeni temalarda (Belize/Quartz/Horizon) sağa yaslanır.** `SELECT-OPTIONS`/`PARAMETERS` selection text'leri "As label on left" bayrağıyla üretilir ve SE51'de değiştirilemez. İki temada aynı görünüm isteniyorsa `SELECTION-SCREEN BEGIN OF LINE` + `COMMENT 1(30) TEXT-nnn` + `POSITION 33` kalıbını kullan (bkz. `abap-kaliplar.md`). Kullandığın her `TEXT-nnn` sembolünü oluşturup aktive et; yoksa etiket boş gelir.
- Normal dynpro'da aynı sorun etiket elemanının Display sekmesindeki **"As label on left"** işaretinden gelir; işaret kaldırılınca etiket sola döner.

## 9. Metin, dil ve kodlama

- Kod literal'larında Türkçe karakter kullanma (`'Acik'`, `'Onaylandi'`). Kaynak dosya cp1254 kaydediliyor; indirip yüklerken ya da clipboard'la taşırken bozulur.
- Kullanıcıya görünen sabit metinler için text symbol (`TEXT-nnn`) veya mesaj sınıfı. Text symbol **ana programın** text pool'una girilir (include'a değil) ve ayrıca aktive edilir. Giriş dili dışındaki kullanıcılar için çeviri gerekir.
- HTML mail gövdesinde Türkçe karakter gerekirse HTML entity.
- `POPUP_GET_VALUES` alanın domain'ine göre metni büyük harfe çevirir. Serbest metin alıyorsan küçük harfe izin veren bir referans alan kullan (`TLINE-TDLINE`, 132 karakter).
- String template dönüşüm rutini (conversion exit) uygulamaz; `ALPHA`/`MATN1` gibi dış format gerekiyorsa `WRITE ... TO` veya `CONVERSION_EXIT_*` kullan.

## 10. DDIC değişiklikleri

- Yeni alan için domain + data element; doğrudan predefined type verme.
- QUAN/CURR alanının referans birim/para birimi alanı olmalı.
- Yapıda `.INCLUDE` ile gelen alanı tekrar ekleme ("Field specified twice").
- Bakım görünümü (SM30) yeniden üretilirse ekran sıralaması ve alan uzunlukları sıfırlanabilir, event'ler kaybolabilir; yeniden üretmeden önce mevcut özelleştirmeleri not et.
- Tablo yapısını değiştiren her şey için Where-Used'a bak; aynı yapıyı kullanan başka program/ekran etkilenir.

## 11. Performans

- DB erişimi toplu; döngüde DB veya RFC çağrısı yok.
- Büyük tablolarda indeksli alanla filtrele; filtreyi ABAP'ta değil `WHERE`'de uygula.
- `SORT` + `READ ... BINARY SEARCH` ya da sorted/hashed tablo, büyük eşlemelerde lineer arama yerine.
- PBO her turda çalışır. PBO'da DB okuması yapıyorsan "zaten yüklü mü" kontrolüyle sınırla (`IF gt_x IS INITIAL`).

## 12. Yetki ve güvenlik

- Mevcut programın yetki kontrolü kalıbını kullan (ör. `check_auth_and_call_sm30`, kullanıcı-bölüm tablosu). Yeni bir işlem ekliyorsan aynı kontrolden geçir.
- Dinamik WHERE/FROM'da kullanıcı girdisini `cl_abap_dyn_prg=>quote/escape` ile koru.
- Kullanıcı adı, e-posta, kişisel veri log'a/mesaja gereksiz yazılmaz.
- Mail gönderen sabit: `JOBUSER@vitra.com.tr`.

## 13. Aktivasyon ve transport

- Değişen tüm objeleri **aynı request'te** ve birlikte aktive et (include'lar + ana program + ekran + text pool). Bir include'u tek başına sözdizimi kontrolü yapmak "REPORT/PROGRAM statement is missing" hatası verir; kontrolü ana programdan yap.
- Sözdizimi kontrolünde sadece **hatalar ve senin satır aralığındaki yeni uyarılar** önemli; eski uyarıları (generic key, redundant conversion) kullanıcıya "önceden de vardı" diye ayır.
- Serbest bırakmadan önce request'te tüm objelerin aktif olduğunu ve beklenmeyen obje olmadığını doğrula (`tr_objects.vbs`).
- Text symbol ve selection text değişiklikleri `LIMU REPT` olarak request'e girer; text pool'u unutma.
