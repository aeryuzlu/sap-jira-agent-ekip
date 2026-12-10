# MDG talepleri: mevcut sistem analizi ve talep değerlendirme

Modülü MDG olan ya da metninde "MDG, change request / CR, değişiklik talebi, ana veri onayı, zorunlu alan kuralı, türetme, onay akışı, replikasyon, ZMDG_*" geçen her talepte Faz 0'dan önce bu dosyayı oku.

**Doğrulama seviyesi:** Bölüm 3'teki tablo, kolon ve BAdI adları 16.11.2026'da TSQ'da salt okumayla doğrulandı (seviye **O**, `obje-turleri.md`); sonuçlar `sap-jira-work\_programlar\_MDG\envanter.md` dosyasında. Kaynak kod (kural metotlarının gövdesi), BAdI filtre değerleri ve Z tabloların içerikleri **okunmadı**. Gerçek bir MDG talebi bu yolla henüz yürütülmedi (seviye U yok). Bölüm 1, 2, 4 ve 5 genel MDG bilgisidir; bu sistemde sınanmadı.

## 0. Bu sistemde durum (TSQ, 16.11.2026)

Ayrıntı envanter dosyasında; talebe başlarken onu oku. Özet:

- **Kurallar ABAP'ta ve tek yerde:** kontrol/türetme `ZMDG_CL_RULE_SERVICE` (BAdI `USMD_RULE_SERVICE`, 138 metot: `CHECK_<konu>`, `DERIVE_<konu>`), çapraz varlık türetmesi `ZMDG_CL_RULE_SERVICE_CROSS` (48 metot). Malzeme ve iş ortağı kuralları aynı sınıfta. BRF+'ta malzeme/iş ortağı için kontrol ya da türetme fonksiyonu **görülmedi**: tür C bu sistemde beklenmez, yine de bölüm 3.2'deki BRF+ okumasını yap.
- **Onay akışı:** Z CR tiplerinin hepsi kural tabanlı akış (`WS60800086`); karar tabloları BRF+ `USMD_SSW_CATA_<CR_TİPİ>` (okunamaz), kod tarafı `ZMDG_CL_DYNAMIC_AGENTS`, `ZMDG_CL_RULE_CONTEXT_PREPARE`, `ZMDG_CL_SYSTEM_METHOD_CALLER`.
- **Alan özellikleri:** `ZMDG_CL_FLD_PROP` (BAdI `USMD_ACC_FLD_PROP_CUST_DEP_SET`).
- **CR tipleri:** malzeme için 29 Z tipi (`ZMM02`, `ZMDGK…` vb.), iş ortağı için 10 (`ZCUS*`, `ZSUP*`), hesap için 3 (`ZACC*`). Tip açıklamaları envanterde okunmadı: "hangi CR tipleri" sorusu `USMD110T` okunduktan sonra bu listeyle sorulur; o zamana kadar seçenek "yaratma / değiştirme / toplu" düzeyindedir.
- **Kurallar iki katmanda:** (1) kodlu `check_<konu>`/`derive_<konu>` metotları, `CHECK_ENTITY`/`DERIVE_ENTITY` içindeki `CASE id_entitytype` dallarından çağrılır; CR tipi/durum koşulu çoğunlukla metodun başındaki `CHECK` satırlarındadır. (2) **Tabloya dayalı senaryo çatısı** (`ZMDG_CL_DER_VAL_UTIL`): senaryo `ZMDG_T_0005` (model + CR tipi + durum + neden + malzeme türü) ile seçilir; doğrulama koşulları `ZMDG_T_0006`/`0007`, zorunlu alan `ZMDG_T_0008` (`FIELD_PROP = 'M'`), mesaj `ZMDG_T_0009`, satır kontrolleri `ZMDG_T_0010`/`0011`, türetmeler `ZMDG_T_0001`–`0004`. TSQ'da 301 senaryo, 719 doğrulama koşulu, 1310 türetme satırı var.
- **Bu yüzden "alan zorunlu olsun" ve basit türetme talepleri önce tür I adayıdır:** ilgili senaryonun mevcut kayıtlarını oku; tablo çatısı ifade edebiliyorsa kod önerme. Kod ancak hesap, başka tablo okuma ya da varlıklar arası karşılaştırma gerekiyorsa gerekir.
- **Kuralı atlatan yollar** (her etki analizine girer): `ZMDG_T_0037` `ARIBA_USER` kullanıcıları için hiçbir kontrol çalışmaz; `ZZONHOLD` işaretli malzemede ve SF CR'larında kontroller atlanır; kopyalamada türetme çalışmaz; `VF` nedenli ve `ARIBA_SYS` CR'larında bazı mesajlar silinir; `CR_CHECK_ENTITY`'de birkaç alan için kodlu zorunluluk istisnası var. Satır numaraları envanterde.
- **Diğer parametre tabloları:** yaklaşık 110 `ZMDG_T_*` tablosu var; kuralın metodunu okumadan "kod değişikliği" deme.
- **Kural dışı kod:** 50 enhancement uygulaması (`ZMDG_ENH_*`) ve 28 program (`ZMDG_P_*`). Davranış kural sınıfında bulunamazsa buralara bak.

## 1. Önce: bu talep hangi tür MDG işi?

MDG talebi tek bir obje türü değildir. Yanlış tür seçilirse yanlış yere bakılır; türü kaynak okumadan kesinleştirme.

| Tür | Tipik talep cümlesi | Nerede yaşar | Bu skill ile |
|---|---|---|---|
| A. Z programı / job | "Günlük job şunu yapmasın", "toplu güncelleme programı", "ZMDG raporu" | `ZMDG_P_*` rapor/include (ör. TILES-1431: `ZMDG_P_0002/0003/0010`) | **Uçtan uca** (normal rapor yolu) |
| B. Kontrol / türetme kuralı (ABAP) | "Şu alan zorunlu olsun", "şu değer girilince şu otomatik gelsin", "şu kombinasyona izin verme" | BAdI `USMD_RULE_SERVICE` (ve çapraz varlık türetmesi için `USMD_RULE_SERVICE_CROSS_ET`) uygulama sınıfı; malzeme için ayrıca MDG-M'e özel BAdI'ler olabilir | Okuma var; **yazma elle** (sınıf metodu yazma yolu yok): edit planı yerelde doğrulanır, kullanıcı SE24'te uygular |
| C. Kontrol / türetme kuralı (BRF+) | B ile aynı cümleler | BRF+ uygulaması `FMDM_MODEL_<MODEL>`; fonksiyonlar `CHECK_<VARLIK>`, `DERIVE_<VARLIK>` | Varlığı okunur, **içeriği okunmaz**; kullanıcıdan BRF+ ekran görüntüsü / Excel dışa aktarımı istenir; değişiklik elle |
| D. Onay akışı | "Onaya şu kişi de girsin", "şu durumda onaysız geçsin", "adım ekle/çıkar", "onaycı değişsin" | CR tipi → iş akışı şablonu. Kural tabanlı akışta BRF+ `USMD_SSW_CATA_<CR_TİPİ>` (karar tabloları `DT_SINGLE_VAL_*`, `DT_USER_AGT_GRP_*`, `DT_NON_USER_AGT_GRP_*`); dinamik onaycı BAdI `USMD_SSW_DYNAMIC_AGENT_SELECT`; sistem adımı `USMD_SSW_SYSTEM_METHOD_CALLER` | Okuma kısmi; değişiklik **elle** (customizing/BRF+). Onaycı kişi değişikliği çoğu zaman geliştirme değil yetki/organizasyon işidir: önce bunu ayır |
| E. Alan özelliği / UI | "Alan görünsün/gizlensin", "şu adımda değiştirilemesin", "ekrana alan ekle", "sıra değişsin" | CR adımı alan özellikleri (customizing), BAdI `USMD_ACC_FLD_PROP_CUST_DEP_SET`, FPM/Web Dynpro yapılandırması | Okuma kısmi; değişiklik **elle** |
| F. Veri modeline yeni alan | "MDG'ye şu alan eklensin" | Veri modeli (Z özniteliği), üretilen yapılar, aktif alan tablosu (MARA append vb.), SMT eşlemesi, UI, replikasyon | **Büyük iş, çoğu elle.** Tek alan bile 5–6 katmana dokunur; efor ve "inhouse mi" kararını Kapı 1'den önce kullanıcıya açıkça sor |
| G. Replikasyon / dağıtım | "Onaylandı ama diğer sisteme gitmedi", "şu alan gitmiyor" | DRF (replikasyon modeli, çıkış uygulaması, filtre), IDoc/servis | Çoğu hata analizi + customizing; kod varsa BAdI/çıkış sınıfı |
| I. Parametre tablosu kaydı | "Şu malzeme türü/mal grubu için de geçerli olsun", "listeye şu değer eklensin", "şu istisna tanımlansın" | Kuralın okuduğu `ZMDG_T_*` tablosu | Kod değişmez. Tablo kaydı bakım işlemiyle (elle) girilir ve customizing request'i ile taşınır; skill hangi tablo/kayıt olduğunu kaynaktan bulur, önce/sonra okur |
| H. Ana veri düzeltme | "Şu malzemelerin şu alanını düzeltin" | Veri; geliştirme değil | Geliştirme talebi değildir; kullanıcıya söyle (toplu değişiklik CR'ı ya da tür A programı) |

Bir talep birden fazla türe girebilir (ör. yeni alan F + zorunluluk kuralı B). Her birini ayrı "istenen" olarak yaz.

## 2. Talebi değerlendirirken sorulacaklar (iş kararı; okumayla cevaplanmaz)

Her MDG kuralı talebinde bu sekiz boyutu kontrol et; talepte cevabı olmayan her biri açık noktadır. Kapsamı bildiğin talepte hepsini sorma: `sap-talep-onkontrol` sınırı geçerli (en fazla 5 açık nokta, 3 "şimdi şart"); kalanı erteleme başlığına yaz.

1. **Hangi ana veri nesnesi:** malzeme / iş ortağı (müşteri, tedarikçi) / finans. Talep söylemiyorsa sor.
2. **Hangi CR tipleri:** yaratma mı, değiştirme mi, ikisi de mi; toplu değişiklik ve dosya yükleme CR'ları dahil mi. (Listeyi okumayla çıkar, kapsam kararını kullanıcı verir.)
3. **Hangi adımda:** talep sahibi gönderirken mi, belirli bir onay adımında mı, etkinleştirmeden önce mi.
4. **Hata mı, uyarı mı:** hata CR'ı durdurur; uyarı geçirir.
5. **Kapsam kısıtı:** hangi malzeme türü / mal grubu / üretim yeri / satış organizasyonu / şirket kodu / hesap grubu için geçerli.
6. **Mevcut veri:** kural bugün ihlal eden mevcut kayıtlara ne olacak? (Bu kayıt başka bir alan için değiştirilirken kural tetiklenir ve kullanıcı ilgisiz bir hatayla durur; "yalnızca yaratmada" ya da "yalnızca alan değiştiyse" seçeneklerini sun.)
7. **Açık CR'lar:** taşıma anında yolda olan CR'lar yeni kurala takılsın mı.
8. **MDG dışı yollar:** aynı kural MM01/MM02, BP, toplu bakım (MM17/MASS), arayüz ve Z job'larla gelen veride de geçerli olmalı mı? MDG kuralı yalnızca CR'dan geçen veriyi denetler; "her yerde geçerli olsun" ayrı bir iştir.

Türetme taleplerinde ek: kullanıcı türetilen değeri **elle değiştirebilir mi**, kaynak alan sonradan değişirse değer **yeniden türetilir mi**.
Akış taleplerinde ek: onaycı **kişi mi, rol/pozisyon mu**; vekalet; reddedilince CR kime döner; paralel mi sıralı mı.
Yeni alan taleplerinde ek: alan hangi görünümde/ekranda, hangi sistemlere replike edilecek, raporlarda da istenir mi, geçmiş kayıtlar nasıl doldurulacak.

## 3. Mevcut sistem analizi (TSQ, salt okuma)

Önce envanter dosyasını oku ve bayatlık kontrolünü yap (dosyanın başındaki iki sayım); değişen bölümü yenile, sonra talebe özel okumaya geç. Aşağıdaki sorgular 16.11.2026'da TSQ'da çalıştı.

### 0. Yeni tablo gerekiyorsa ad doğrulama

Envanterde "kolonları okunmadı" denen ya da orada hiç geçmeyen bir tablo için önce:
```
DD02T | TABNAME=USMD1*;DDLANGUAGE=E | TABNAME,DDTEXT
DD03L | TABNAME=<TABLO> | POSITION,FIELDNAME,ROLLNAME
```
(`USMD2*` ile akış/öncelik/neden tabloları listelenir.) Kolonlarını görmediğin tablonun kolon adını yazma.

### 1. Hangi veri modeli, hangi CR tipleri

```
USMD110C | USMD_CREQ_TYPE=Z* | USMD_CREQ_TYPE,USMD_MODEL,USMD_ENTITY_MAIN,USMD_CREQUEST_WF,USMD_SINGLE_OBJ
USMD110T | LANGU=T;USMD_CREQ_TYPE=Z* | USMD_CREQ_TYPE,TXTMI
USMD120C | USMD_CREQUEST=<CR no> | USMD_CREQUEST,USMD_CREQ_TYPE,USMD_CREQ_STATUS,USMD_DRAFT_STEP,USMD_CREATED_BY
```
- Talep sahibinin örnek verdiği CR numarası varsa üçüncü sorguyla tipini ve durumunu oku; "hangi CR tipi" sorusunu kullanıcıya sormadan önce bunu dene.
- `USMD110T` sorgusu ve `LANGU=T` henüz çalıştırılmadı (kolonlar DD03L'den doğrulandı); boş dönerse `LANGU=E` dene.
- Akış şablonu `WS60800086` ise akış kural tabanlıdır: karar tabloları BRF+'tadır ve okunmaz.

### 2. Kural nerede: ABAP mı, BRF+ mı (tür B/C ayrımı)

İkisine de bak; biri bulununca diğerini atlama (aynı varlık için ikisi birden çalışabilir).

BAdI uygulamaları:
```
BADIIMPL_ENH | BADI_IMPL=Z*MDG* | ENHNAME,BADI_IMPL,BADI_NAME,ACTIVE
BADI_IMPL | BADI_IMPL=ZMDG* | BADI_NAME,BADI_IMPL,CLASS_NAME,ENHNAME
TMDIR | CLASSNAME=ZMDG_CL_RULE_SERVICE | CLASSNAME,METHODINDX,METHODNAME
TMDIR | CLASSNAME=ZMDG_CL_RULE_SERVICE_CROSS | CLASSNAME,METHODINDX,METHODNAME
```
`BADIIMPL_ENH | BADI_NAME=USMD* | …` 158 satır döner ve çoğu standarttır (etkin olmayanlar dahil); Z uygulamalar için yukarıdaki dar sorguyu kullan. Kuralı bulmak için: metot listesinde konuyu adından ara (`CHECK_<konu>`, `DERIVE_<konu>`), aday metotları ve arayüz metodunu (`CHECK_ENTITY` 1, `DERIVE_ENTITY` 11; çapraz sınıfta `DERIVE` 1) oku; ad tutmuyorsa alanın teknik adını bütün metotlarda aramak için sınıfın metotlarını indir. Metot adından ne yaptığını **tahmin etme**. Sınıf okuma yolu (`obje-turleri.md`): `TMDIR | CLASSNAME=<SINIF> | CLASSNAME,METHODINDX,METHODNAME` → `cm_include.ps1` → `se38_read.vbs`. Uygulamanın **etkin olup olmadığını** ve **filtre değerlerini** (model, varlık türü, CR tipi) ayrıca oku; etkin olmayan ya da başka modele filtreli uygulama bu talebi etkilemez. Filtre tablosunun adını bilmiyorsan `DD02L | TABNAME=BADI*FILT* | TABNAME` ile bul.

Z sınıf ve programları ada göre:
```
TADIR | OBJECT=CLAS;OBJ_NAME=Z*MDG* | OBJ_NAME,DEVCLASS
TADIR | OBJECT=PROG;OBJ_NAME=ZMDG* | OBJ_NAME,DEVCLASS
TADIR | OBJECT=ENHO;OBJ_NAME=Z*MDG* | OBJ_NAME,DEVCLASS
```
Bulunan paketin tamamını da listele (`TADIR | DEVCLASS=<PAKET> | OBJECT,OBJ_NAME`): aynı pakette adında MDG geçmeyen yardımcı sınıflar olur.

Parametre tabloları ve enhancement'lar:
```
TADIR | DEVCLASS=ZMDG_0001;OBJECT=TABL | OBJECT,OBJ_NAME
TADIR | OBJECT=ENHO;OBJ_NAME=Z*MDG* | OBJ_NAME,DEVCLASS
```
Kural metodu bir `ZMDG_T_*` tablosunu okuyorsa tablonun alanlarını (`DD03L`) ve talepteki kapsam için kaydını oku: talep tür I olabilir.

BRF+ varlığı:
```
FDT_ADMN_0000 | NAME=FMDM_MODEL* | NAME,OBJECT_TYPE,ID,DELETED
FDT_ADMN_0000 | NAME=CHECK_* | NAME,OBJECT_TYPE,APPLICATION_ID,DELETED
FDT_ADMN_0000 | NAME=DERIVE_* | NAME,OBJECT_TYPE,APPLICATION_ID,DELETED
FDT_ADMN_0000 | NAME=USMD_SSW_CATA_<CR_TİPİ> | NAME,OBJECT_TYPE,ID,DELETED
```
`APPLICATION_ID`'yi `FMDM_MODEL_<MODEL>` satırının (`OBJECT_TYPE=AP`) `ID`'siyle karşılaştır; başka uygulamaya ait `CHECK_*` satırları MDG kuralı değildir.
Bu okuma yalnızca "BRF+ kuralı **var mı**" sorusunu cevaplar. Kuralın içeriği (koşullar, karar tablosu satırları) SE16N ile anlamlı okunmaz: kullanıcıdan ilgili fonksiyonun/karar tablosunun ekran görüntüsünü ya da Excel dışa aktarımını iste (iş verisi içerebilir; `WORKDIR` dışında tut, GitHub'a gitmez).

### 3. Talebe özel okuma

- **Alan adı:** talep iş diliyle yazar ("mal grubu", "satış blokajı"). Alanın teknik adını tahmin etme: `DD04T | DDLANGUAGE=T;DDTEXT=*<terim>* | ROLLNAME,DDTEXT` → `DD03L | ROLLNAME=<bulunan> | TABNAME,FIELDNAME`. MDG veri modelindeki öznitelik adı tablo alanıyla aynı olmayabilir; kaynakta ikisini de ara.
- **Senaryo çatısında bugünkü hali:** talepteki CR tipi ve malzeme türü için senaryoyu, sonra o senaryonun zorunlu alanlarını oku:
  ```
  ZMDG_T_0005 | MODEL=MM;USMD_CREQ_TYPE=<CR tipi> | SCENARIO,USMD_CREQ_TYPE,CREQ_STATUS,USMD_REASON,MTART
  ZMDG_T_0005 | MODEL=MM;MTART=<malzeme türü> | SCENARIO,USMD_CREQ_TYPE,CREQ_STATUS,USMD_REASON,MTART
  ZMDG_T_0008 | SCENARIO=<senaryo>;FIELD_PROP=M | SCENARIO,COND_ID,ENTITY,ATTRIBUTE
  ZMDG_T_0006 | SCENARIO=<senaryo> | SCENARIO,COND_ID,COND_SEQUENCE,MAIN_ENTITY
  ZMDG_T_0007 | SCENARIO=<senaryo> | SCENARIO,COND_ID,ENTITY,ATTRIBUTE,COND_OPT,VALUE
  ```
  Boş `USMD_CREQ_TYPE`/`MTART`/`CREQ_STATUS` "hepsi" demektir; birinci sorgu bunları getirmez, ayrıca `USMD_CREQ_TYPE` koşulsuz okuyup boş olanları ayıkla. Alan bir senaryoda zaten zorunluysa talep "kapsamı genişletme"dir (yeni senaryo/koşul kaydı).
- **Kodlu kuralın bugünkü hali:** `RULE_SERVICE_m1.abap` (`CHECK_ENTITY`) içinde ilgili varlık türünün `WHEN` dalını ve oradan çağrılan metotları oku; bulunan sınıf/programda alanı Grep'le; aynı alan için **zaten** bir kontrol ya da türetme var mı? Varsa talep "yeni kural" değil "mevcut kuralın değişmesi"dir ve çakışma/sıra konusu tasarıma girer.
- **Aynı kuralı kullanan diğer akışlar:** kural hangi CR tiplerinde ve varlık türlerinde çalışıyor (koddaki `IF`/`CASE` dalları, filtre değerleri). Etki analizinin ana girdisidir.
- **MDG dışı yazanlar (tür A ile ilişki):** aynı alanı güncelleyen Z job/program var mı (`ZMDG_P_*` kaynaklarında alan adını ara). MDG kuralı ile job birbirinin yaptığını bozabilir (ör. job'ın koyduğu blokajı kural reddeder).
- **Veri etkisi:** kuralı bugün ihlal eden kayıt sayısı (aktif tabloda sayım: `MARA`, `MARC`, `MVKE`, `KNA1`, `LFA1`, `BUT000` vb.; koşulu talepteki kapsamla kur). Bölüm 2 madde 6'daki soru bu sayıyla sorulur.
- **Açık CR sayısı:** ilgili CR tipinde tamamlanmamış CR adedi (CR başlığı tablosu, durum koşuluyla). Bölüm 2 madde 7 için.

### 4. Okunamayanlar (kullanıcıdan istenir)

BRF+ içeriği, kural tabanlı akışın karar tabloları, CR adımı alan özellikleri ekranı, FPM/UI yapılandırması, DRF replikasyon modeli ayarları. Bunlar için tahmin yürütme; "Eksik bilgi"ye **kullanıcıdan istenecek** diye yaz (hangi ekran, hangi nesne). Kullanıcı vermeden bu konuya dayanan tasarım cümlesini kesin yazma.

## 4. Tasarımda dikkat edilecekler

- **Önce tablo, sonra kod:** senaryo çatısıyla (`ZMDG_T_0005`–`0011`, `0001`–`0004`) çözülebilen kural için kod önerme; seçenek karşılaştırmasında "tablo kaydı" seçeneğini her zaman yaz ve neden yetmediğini söyle.
- **Kod gerekiyorsa bu sistemin kalıbı:** `ZMDG_CL_RULE_SERVICE`'e yeni `check_<konu>` (ya da `derive_<konu>`) metodu, imza mevcut kardeşleriyle aynı (`io_model`, `id_edition`, `id_crequest`, `id_entitytype`, `if_online_check`, `it_data` → `et_message`); CR tipi/durum koşulu metodun başında `CHECK` ile; mesaj `ZMDG_0001` sınıfına yeni numara; çağrı `CHECK_ENTITY`'deki ilgili `WHEN '<VARLIK>'` dalına. Metodun `et_message`'ı **ekleyerek** doldurduğunu (`INSERT … INTO TABLE`), temizlemediğini doğrula: çağrılar `IMPORTING et_message = et_message` ile zincirlenir. Yeni metot ve imza SE24'te elle; gövde edit planıyla.
- **En az değişiklik:** mevcut uygulama sınıfı varsa kuralı oraya, mevcut yapının yanına ekle; yeni BAdI uygulaması ancak mevcut yoksa ya da filtresi uymuyorsa.
- **Kuralın yeri:** tek varlık içi kontrol → kontrol kuralı; başka varlık türünün alanına bağlı türetme → çapraz varlık türetmesi; onay adımına göre değişen zorunluluk → alan özelliği ya da adıma duyarlı kontrol. Hangisinin seçildiğini ve nedenini seçenek karşılaştırmasında yaz.
- **Mesaj:** kullanıcıya görünen metin Z mesaj sınıfında, Türkçe ve gerekiyorsa İngilizce; hangi alana bağlandığı (ekranda alanın yanında mı görünsün) belirtilir. Metni talep sahibine onaylat.
- **Performans:** kontrol kuralı her doğrulamada, toplu CR'da kayıt başına çalışır. Kural içinde tablo okuması varsa tek kayıtlık okumayı döngüde tekrarlama.
- **Kural yalnızca "alan değiştiyse" çalışacaksa** eski değerin nereden okunacağı (aktif veri mi, CR'ın önceki hali mi) tasarımda yazılır; doğrulanmadıysa "doğrulanmadı" denir.
- **Etki:** diğer CR tipleri, toplu değişiklik ve dosya yükleme, arka plan/arayüz ile açılan CR'lar (kullanıcı yokken hata mesajı CR'ı askıda bırakır), replikasyon.
- **Taşıma:** BAdI/sınıf workbench request'i; BRF+ ve customizing kendi request türünde gider ve ayrı taşınır. BRF+/customizing içeren işte hangi request'te ne olduğu Kapı 3'te ayrı ayrı gösterilir. Veri modeli değişikliği etkinleştirme ve yapıların yeniden üretilmesini gerektirir; TSQ'da import sonrası üretimin tamamlandığı doğrulanmadan test edilmez.

## 5. Test

MDG testi rapor testi gibi SAP GUI'den çalışmaz: CR arayüzü web tabanlıdır (NWBC/Fiori) ve bu skill'in script'leri onu süremez. Bu yüzden:

- **Tür A:** normal yol (program çalıştır, tablo oku).
- **Tür B–F:** test senaryolarını spec'e adım adım yaz; **CR'ı kullanıcı açar**, sonucu skill tablodan doğrular (CR başlığı durumu, aktif tabloda alan değeri, mesajın çıkıp çıkmadığı kullanıcıdan ekran görüntüsüyle). Kapı 3'te "testi kullanıcı yaptı / skill şunu tablodan doğruladı" diye ayrı yaz; yapılmayan testi yapılmış gösterme.
- Her kural için en az: geçerli kayıt (geçer), ihlal eden kayıt (hata/uyarı metni doğru), kapsam dışı kayıt (kural çalışmaz), **kapsam dışı CR tipi** (etkilenmez), mevcut ihlalli kaydın ilgisiz alan değişikliği (bölüm 2 madde 6 kararına göre), toplu CR.
- Akış değişikliğinde: her dal için bir CR (onay, ret, geri gönderme) ve onaycının iş listesinde göründüğünün teyidi.

## 6. Faz bağlantıları

- **Faz 0:** `sap-talep-onkontrol` prompt'una "Talep MDG; `references/mdg.md` bölüm 0–3'ü ve `_programlar\_MDG\envanter.md`'yi oku" satırını ekle. Sınıflandırmada türü (A–I) yazdır.
- **Faz 1:** bölüm 3 okumalarını yap, envanteri kaydet; `sap-teknik-tasarim` prompt'una envanter dosyasının yolunu ve bu dosyayı ver. Tür C–F ise Kapı 1'de "şu adımlar elle, şu kişi yapacak" tablosunu göster.
- **Faz 2:** tür B'de edit planı yerelde doğrulanır ve review edilir; uygulamayı kullanıcı SE24'te yapar (yazma yolu yok). Sözdizimi ve aktivasyonu kullanıcı bildirir; skill sonuç kaynağı yeniden indirip planla karşılaştırır.
- **Faz 4:** Jira notunda kullanıcı testini CR adımlarıyla anlat (hangi CR tipi, hangi alan, ne görmeli).
