# ABAP hata kataloğu

Sözdizimi kontrolü, aktivasyon veya test sırasında bir hata görünce önce burada belirtiyle ara. Satırlar bu landscape'te yaşanmış durumlardan ve sık görülen ABAP hatalarından derlendi. Çözümü uyguladıktan sonra sözdizimi kontrolünü **ana programdan** tekrarla (`se38_check.vbs <ana program>`; editörde kaydedilmemiş değişiklik varken çalışmaz, önce aktive et).

## Sözdizimi ve aktivasyon

| Belirti | Neden | Çözüm |
|---|---|---|
| Include kontrolünde "The REPORT/PROGRAM statement is missing, or the program type is INCLUDE" | Include ana program bağlamı olmadan kontrol edildi | Kontrolü ana programda yap: `se38_check.vbs <ana program>` (elle: SE38 → ana program → Ctrl+F2) |
| "... is not defined" / "Field unknown" | Alan adı tahmin edildi ya da yapıda yok | SE11'de yapıyı aç; indirilen kaynakta tanımı grep'le |
| "Field specified twice" (SE11) | Alan zaten `.INCLUDE` ile geliyor | Elle eklenen alanı kaldır |
| SELECT'te "comma" / "@" hatası | Strict Open SQL: virgülsüz liste veya `@`'siz host değişkeni | Virgül ve `@` ekle |
| JOIN sonrası "ambiguous" alan | Yeni tablo aynı adlı alan getirdi | `tablo~alan` ile nitele |
| "Generic type cannot be constructed" | `TYPES x TYPE TABLE OF y` (generic key) ile `VALUE x( )` | `STANDARD TABLE OF y WITH EMPTY KEY` |
| Inline `FIELD-SYMBOL(<x>)` "already declared" | Aynı FORM/metotta ikinci tanım | Benzersiz ad (`<fs_x_2>` değil, anlamlı ad) |
| Girintili `*` satır hata | `*` yalnız 1. kolonda yorum | `"` kullan |
| "Result type ... cannot be converted" | Hedef değişken tipi yanlış (ör. ref tipi) | Hedefi metot dönüş tipine göre tanımla |
| Metot yok (`set_importance` vb.) | Release'de mevcut değil | SE24'te imzayı kontrol et, kaldır |
| Local class "unknown" | `DEFINITION` kullanımdan sonra ya da yok | `CLASS ... DEFINITION`'ı TOP'ta, `DATA ... TYPE REF TO` satırından önce yaz |
| "Enhancement category missing" uyarısı | Z yapıda kategori tanımsız | Çoğunda zaten vardır; yeni sorun değil, kullanıcıya böyle söyle |
| Sözdizimi kontrolünde eski uyarılar (generic key, redundant conversion) | Kodda önceden var | Sadece hatalar ve yeni satır aralığındaki mesajlar önemli |
| ATC öncelik 2 "Naming Conventions: Invalid name ... for CLASS (local)" / "... for TYPES (local)" | Yerel sınıf `lcl_`, metot içi tip `lty_` öneki beklenir (ZITH0010'daki `cl_main` gibi eski adlar örnek alınmamalı) | Yerel sınıfı `lcl_<ad>`, metot içindeki `TYPES`'ı `lty_<ad>` yap; Kapı 2'den sonraysa diff'i göster, onay al (TILES-815, 17.11.2026) |
| ATC öncelik 2 "Naming Conventions: Invalid name ... for DATA/STATICS (local)" | Exception referansı `lx_` önekiyle tanımlanmış (`CATCH cx_... INTO DATA(lx_salv)`); bu landscape'te nesne referansı için `lo_` beklenir | `INTO DATA(lo_<ad>)` yap; ATC'yi tekrar çalıştırıp bulgunun kapandığını gör (TILES-857, 18.11.2026) |
| "If the addition FOR ALL ENTRIES IN itab is used, the fields X and ITAB-Y must have the same type and the same length" (ardından inline `DATA(...)` için "unknown") | FAE'de karşılaştırılan alanlar birebir aynı tip/uzunlukta olmalı; CDHDR/CDPOS-OBJECTID CHAR90, MATNR CHAR40 | Sürücü tabloya `objectid TYPE cdhdr-objectid` ekle, SELECT'te `mara~matnr AS objectid` ile doldur (C→C atama uzunluk farkına izin verir), FAE'de `@itab-objectid` kullan; sonraki "unknown" hataları ilk hatanın sonucudur (TILES-740, 22.11.2026) |
| Yeni program + include'lar etkinleştirilirken "Inactive Objects for <kullanıcı>" listesi | Aynı kullanıcının birden çok inaktif objesi var | `se38_activate.vbs <REQUEST> <ANA_PROGRAM>`: önekteki tüm objeleri seçip birlikte aktive eder; listede başka obje varsa durur (TILES-815) |
| Transport serbest bırakmada "object inactive" | Kaydedildi ama aktive edilmedi | Ctrl+F3 → inaktif objeler listesinde hepsini seç, birlikte aktive et |

## Çalışma zamanı (dump / yanlış davranış)

| Belirti | Neden | Çözüm |
|---|---|---|
| `CX_SY_ITAB_LINE_NOT_FOUND` | Table expression bulunamadı | `OPTIONAL`/`DEFAULT` veya `line_exists` |
| `CALL_FUNCTION_PARM_MISSING` | FM'in zorunlu TABLES parametresi geçilmedi | SE37'de "Optional" kolonunu kontrol et, hepsini geç |
| Değer yanlış alana düştü | Pozisyonel `INTO`, liste ile yapı uyumsuz | `INTO CORRESPONDING FIELDS OF` |
| Boş sürücü tablo ile `FOR ALL ENTRIES` tüm tabloyu getirdi | Boş tablo kontrolü yok | `IF lt_keys IS NOT INITIAL` |
| Editlenebilir ALV'de son yazılan değer işlenmedi | PAI'de `check_changed_data` yok | PAI başında çağır, sonra senkronla |
| ALV'de yeni kolon görünmüyor | Varsayılan layout gizliyor | Jira notunda açma adımları; layout'u kaydetme |
| ALV'de ondalık eksik | Data element ondalığı belirler | Uygun data element; fieldcat `decimals` yetmez |
| Popup'tan gelen metin BÜYÜK HARF | `POPUP_GET_VALUES` referans alanının domain'i küçük harfe izin vermiyor | `TLINE-TDLINE` referansı |
| Selection screen etiketleri boş | `COMMENT ... TEXT-nnn` sembolü text pool'da yok ya da aktive edilmedi | Ana programın text pool'una gir, Ctrl+F3 |
| Yeni temada etiketler sağa yaslı | Selection text "As label on left" ile üretiliyor | `BEGIN OF LINE` + `COMMENT` kalıbı (`abap-kaliplar.md` §1) |
| Normal dynpro'da etiket sağa yaslı | Etiket elemanında "As label on left" işaretli | SE51 → eleman → Display → işareti kaldır |
| `set_new_ok_code` PAI tetiklemiyor | Ekranda OK code alanı yok | Element listesine OK alanı (`GV_OKCODE`) ekle |
| Fonksiyon iki kez çalıştı | PAI'de `sy-ucomm` temizlenmedi | İşlem sonrası `CLEAR sy-ucomm` / OK alanı |
| Ekrana dönüşte eski grid / yanlış kolonlar | Container serbest bırakılmadı, mod değişti | `CALL SCREEN` dönüşünde `free( )` |
| Mail alanında sayı 20 hane | String template conversion exit uygulamaz | `WRITE ... TO` + `CONDENSE` veya `CONVERSION_EXIT_*` |
| PAI duruyor, E mesajı | Sistem kaynaklı işlemde kullanıcı yetki kontrolü | Yetki kontrolünü yalnız kullanıcı aksiyonunda yap |

## Kaynak dosya ve araçlar

| Belirti | Neden | Çözüm |
|---|---|---|
| İndirilen kaynakta Türkçe yorumlar bozuk görünüyor | Dosya cp1254 (Windows-1254) | Düzenlemeyi aynı kodlamayla yap (PowerShell `GetEncoding(1254)`); UTF-8'e çevirip geri yükleme |
| Clipboard ile yapıştırılan kod yanlış içerik | Clipboard'da eski metin kaldı | GUI yapıştırma yerine `se38_apply.vbs` edit planı ya da dosyadan yükleme |
| Uzun kod bloğu yapıştırınca satırlar kayboldu | Seçim beklenenden genişti | Yapıştırmadan önce seçimi doğrula; mümkünse script ile uygula |
