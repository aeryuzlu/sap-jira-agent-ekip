# Öğrenilmiş dersler (TILES-819, 03.11.2026; TILES-1414, 06.11.2026)

SAP adımına başlamadan önce oku. Her madde gerçek bir takılmadan çıktı.

## TILES-740'tan (22.11.2026)
- **`se38_create` sonrası editör 7 satır** (6 satırlık şablon + sonda boş satır). Yeni program planı `@@LINES 7` + `@@REPLACE 1 6` olmalı; `@@LINES 6` `DUR: satir sayisi 7` verir (hiçbir şey değişmez). Aktivasyon sonrası geri okumada sondaki boş satır kaybolur; bu fark beklenir.
- **Hatalı `se38_check`'ten sonra kaydedilmemiş kaynak kayboldu**: sonraki adımda editör şablona (7 satır) dönmüştü. Düzeltme planını kayıp kaynağa göre değil, şablona göre **tam kaynak** olarak yeniden uygula; uygulamadan önce `se38_apply`'ın satır sayısı kontrolüne güven.
- **`se01_release` ilk denemede görev satırında "Position the cursor on a request or task" verip export beklerken `DUR:` ile çıkabiliyor** (hiçbir şey serbest bırakılmaz; E070 TRSTATUS hâlâ D). E070'ten durumu doğrula, sonra script'i bir kez daha çalıştır (ikinci denemede görev + request serbest, export RC 0).
- **YSP (eski sistem) salt okuma için kullanılabilir:** `run.ps1 -Sys YSP` yalnız `se38_read`, `se16n_read`, `close_session` kabul eder (YSP/111'de doğrulandı). YSP ile TSP arasında org yapısı, ürün hiyerarşisi kodları, malzeme no yapısı ve bazı MARA Z alan adları farklı (ör. `ZZ_KARO_MADEINTURKEY` → `ZZKARO_MADEINTURKEY`); eski koddaki sabit değerleri TSQ'da doğrulamadan "aynen taşı" deme.

## TILES-1342'den (20.11.2026)
- **SM30 customizing girişi script'le yapılabilir** (TSD'de doğrulandı, `_programlar\URUN_HIYERARSISI\testler\sm30_giris.vbs`, `sm30_ceviri.vbs`). Bakım butonu `btnUPDATE_PUSH` (`btnUPD_PUSH` değil), yeni girişler `tbar[1]/btn[5]`. V_T179'da `STUFE` yeni girişte yazılamaz (`Changeable=False`), SAP PRODH'tan türetir; Enter'dan sonra geri oku. Üst düğüm DB'de yoksa Enter "Önce işlem düğümlerini yaratın" (E) verir: hiyerarşiyi **seviye seviye kaydet**. DRY için `/n` ile çıkış kaydetmez (önce/sonra SE16N ile doğrulandı).
- **Diğer dillerdeki metinler:** genel bakışta satırları seç → Git → Çeviri (`mbar/menu[2]/menu[6]`) → dil penceresi (`chk[1,y]`, ad `lbl[7,y]`) → `tblSAPLSVIMVIM_TEXTTABLE_TCTRL` (anahtar yalnız grubun ilk satırında; `KEY1..n`, `SPTXT`, `TEXT1`). Kaydırma çubuğu `Maximum`'u aşan konumu kırpar: hedefi `Maximum` ile sınırla, işlenmiş satırları atla. Kaydetmede "Prompt for customizing request" penceresi her seferinde çıkar.
- **Yeni customizing request:** "Prompt for customizing request" penceresinde `btn[8]` → "Create Request" (`txtKO013-AS4TEXT`) → `btn[0]`; numara `wnd[1]/usr/ctxtKO008-TRKORR`'a gelir (`tr_sec.vbs`). Request açıklamasını ASCII ver (adım dosyası cp1254 yazılır).
- **VBScript'te dizi elemanını doğrudan `SetField`'e verme:** `recs(i)(j)` gibi bir eleman COM `.Text`'e "The method got an invalid argument" verdi; önce `cv = CStr(recs(i)(j))` ile kopyala.
- **PowerShell'de `R` Invoke-History'nin kısaltmasıdır** (`rd` gibi); yardımcı fonksiyona bu adı verme, hata vermeden yanlış komut çalışır.
- **MM03 ürün hiyerarşisi F4 seviye pencereleri** (`wnd[n]`, "Düzey +" `tbar[0]/btn[6]`) script'le kaydırılamadı (`VerticalScrollbar`, `sendVKey 82`, `resizeWorkingPane` etkisiz); yalnız ilk ~22 satır okunur. Tam liste DB'den doğrulanır.

## TILES-857'den (18.11.2026)
- **Jira'da kişi atarken `assignee` obje olarak verilir:** `editJiraIssue` → `fields: {"assignee": {"accountId": "<id>"}}`. Düz metin (`"assignee": "<id>"`) hata vermeden atamayı **boşaltır**. `transitionJiraIssue` parametresi `transitionId: "5"`'tir; `transition: {"id": ...}` reddedilir.
- **SE16N'de büyük okuma SAP GUI'yi çökertebilir** ("remote procedure call failed", saplogon kapanır). MARA'da çok kolonlu okuma ~80 satırda düştü; yalnız gereken kolonları seç, `max`'ı makul tut. Çökerse kullanıcıdan SAP Logon'a yeniden girmesini iste, okumayı tekrarla.
- **SE16N `max` okuması anahtar sırasıyla gelir; sayım için kullanma.** USMD120C'de ilk 20000 satırın hepsi durum 05'ti. Açık CR saymak için durum listesini USMD130C'den al, her durum (ya da ilk karakter joker, ör. `M*`) için ayrı oku. TSQ'da açık MM CR: 747; MM tipleri USMD110C `USMD_MODEL=MM`.
- **USMD1213 `USMD_VALUE` malzeme numarası değil, iç kimliktir.** CR'ın malzemelerini `cl_usmd_crequest_api=>get_instance` + `read_objectlist( 'MATERIAL' )` ile al (ZMDG_P_0027/0028 kalıbı). 747 açık CR'ın obje listesini okumak TSQ'da birkaç saniye sürdü.
- **ATC bulgusunun satırı/değişkeni script'le okunamıyor.** Grid kolonlarında satır yok; detay bir HTML kontrolünde ve `BrowserHandle.Document.body.innerText` boş döndü. Yeri kodu şablon programla karşılaştırarak bul (ör. yalnız yeni programda olan ad), düzeltip ATC'yi tekrar çalıştırarak doğrula.
- **`apply_plan_local.ps1` kaynağı UTF-16 bekler.** Yeni programın 6 satırlık şablonunu yerelde UTF-8 yazınca "DUR: satir sayisi 1" verdi; `[Text.Encoding]::Unicode` ile yaz.
- **`se38_apply` son satıra uzanan `@@REPLACE`'te son satırı siliyor** (TSD'de 6→403 doğrulandı; geri okumada tekrar eden `REPORT` yok).
- **BAPI_MATERIAL_SAVEDATA yalnız `MATERIAL_LONG` ile çalışıyor;** MDG'deki ZMDG_ENH_MATERIAL_MAINTAIN BAPI güncellemesini engellemedi. CDHDR'de TCODE `MM02(BAPI)` görünür.
- **`se38_textpool.vbs` en fazla 27 text symbol yazar;** tasarımda metinleri buna göre say (TILES-857'de tam 27).
- **SAP GUI ekranına bakmak için computer-use izni reddedilebilir;** teşhisi script çıktısıyla sürdür.

## TILES-815'ten (17.11.2026)
- **Yeni rapor (program + include) script'le yaratılabilir.** `se38_create.vbs ... I` include yaratır; her yaratmadan sonra editörü kaydet (şablon kaydedilmezse kaynak boş kalır). Şablonlar: tip 1 = 6 satır (son satır `REPORT`), include = 3 satır yorum. `se38_apply` artık son satıra kadar uzanan `@@REPLACE`'te son satırı da siliyor (TSD'de doğrulandı: 6→29, 3→131, 3→600 satır).
- **Birden çok inaktif objede etkinleştirme listesi açılır** ("Inactive Objects for ALIERY"); boş satırların hücreleri alt çizgiyle dolu gelir, `GetCell` boş satırda "invalid argument" verir. `se38_activate.vbs <REQUEST> <ÖNEK>` kullan.
- **İşlem kodu (SE93) script'le yaratılabilir:** `se93_create.vbs`. Kısa metin ekran alanı Türkçe karakteri kabul eder; adım dosyası ASCII olduğu için karakterleri `ChrW(304)` (İ), `ChrW(214)` (Ö) ile ver.
- **Talebe özel yazan adım dosyaları hook'a takılmaz.** `gate_hook.ps1` yalnız bilinen script adlarını görür; özel adımla SAP'ye yazmadan önce kapının onaylı olduğunu kendin kontrol et (bu talepte etkinleştirme ve SE93 adımları Kapı 1+2'den sonra çalıştı).
- **Splitter içindeki ALV'de `GetCellValue` ~31. satırdan sonra bozuk/boş döndü** (`FirstVisibleRow`, `CurrentCellRow` işe yaramadı). Toplu karşılaştırma için grid'i "Dışa aktar → Yerel dosya → Sekmeli metin" ile UTF-8 (4110) dosyaya al: `_programlar\ZITH_R_0008\testler\export_z17.vbs`. Gerçek veri içerdiği için `ekler` gibi git dışı klasöre yaz.
- **Tarih tipli `SELECT-OPTIONS ... NO-EXTENSION` alanları `txtS_X-LOW/HIGH`** olarak gelir (`ctxt` değil).
- **F8 seçim ekranında işlenebilir:** AT SELECTION-SCREEN'de `sscrfields-ucomm = 'ONLI'` iken iş yap, ucomm'u temizle; ALV'ler AT SELECTION-SCREEN OUTPUT'ta docking + splitter ile seçim ekranının altına kurulur, global veri korunur. TSD/TSQ'da çalıştı (SE51/SE41 gerekmez).
- **TSD'de `CreateSession` sessizce başarısız oldu** ("açık SAP bağlantısı yok" hatası, oysa bağlantı açıktı). Kullanıcı TSD'den çıkıp yeniden girince düzeldi; zorlama, kullanıcıya sor.
- **PowerShell tuzakları:** `rd` Remove-Item'ın kısaltmasıdır, yardımcı fonksiyona bu adı verme. `Select-String` varsayılan olarak büyük/küçük harfe duyarsızdır; Türkçe `ı/İ` normal `i/I` ile eşleşir; Türkçe karakter ararken `-CaseSensitive` ve `[^\x00-\x7F]` kullan.
- **SE16N'de boş değer koşulu (`LOEKZ=`) filtre uygulamaz;** silinmemiş kayıt ararken sonucu kendin süz.

## TILES-802'den (17.11.2026)
- **SE37 test sırasında TABLES parametresi liste editörüyle doldurulabilir.** Test ekranında tablo satırının ikonuna (`lbl[34,<satır>]`) odaklanıp F2 → "Structure Editor". Kolonlar mutlak konumla adreslenir: `usr.HorizontalScrollbar.Position = <kolon>` sonrası alan `txt[0,<y>]` olur. Yeni satır `tbar[1]/btn[32]` (imleç son satırdayken). Enter'dan sonra girilmiş satırlar `lbl[...]` olur, yalnız son satır `txt` kalır; geri okurken ikisini de dene. BCS mail gönderen FM için test sırası (FM + `BAPI_TRANSACTION_COMMIT`, menü Function Module → Execute → Test Sequences) gerekir. Örnek script'ler: `_programlar\SAPLZMM_FG_SEND_GOODS_MOV_MAIL\testler\`.
- **Mail üreten test adımı auto mode izin denetimince reddedilebilir** ("Unsanctioned Communication"). TSQ'da gerçek veriyle SE37 çalıştırması, alıcı yalnız test adresi olsa da üç kez reddedildi. Mail testini planlarken bunu Kapı 1'de söyle; gerekirse UAT'ye bırak ya da kullanıcı kendi terminalinde çalıştırsın.
- **Mail gövdesi tablolardan okunamadı:** SOOD/SOOS konu ve alıcıyı verir (`OBJTP=RAW;OBJYR=<yy>;OBJNO=..`; OBJYR vermeden sorgu başka yılların kayıtlarını da getirir), OBJLEN 255 × satır sayısıdır. BCS belgesi SOFM'de yok; gövde SOST'ta görsel kontrol edilir.
- **Ek oturum SE16N sonuç ekranında tamamen takıldı:** `/n`, geri tuşu ve `close_session` etkisiz kaldı, yeni oturum da açılamadı ("TSD için açık SAP bağlantısı yok"). Kullanıcı SAP'de oturumu kapatıp tekrar girince düzeldi. Böyle durumda zorlamadan kullanıcıya sor; ekran izi dosyalarını (`sapjira_my*_<SYS>_<KEY>.txt`) sonra sil.

## TILES-850'den (17.11.2026)
- **`se38_apply` son satıra kadar uzanan REPLACE'te son satırı silmiyor** (`DeleteRange a,1,b+1,1`; b+1 yok). Yeni programın 6 satırlık şablonunu `@@REPLACE 1 6` ile değiştirince sonda `REPORT` satırı kaldı, sözdizimi "only one REPORT" hatası verdi. Böyle bir planda uyguladıktan sonra son satırları oku ya da `se38_check` hatasına bak; açık editörde fazla satırı sil.
- **SE38 yaratma popup'ları üst üste açılır:** özellikler (wnd1) → paket "Create Object Directory Entry" (wnd2) → transport (wnd2) → "Create Request" (wnd3). Her adımda en üstteki pencereyi işle (`se38_create.vbs`). Özellik popup'ını iptal etmek "Exit Attribute Editing" (Evet/Hayır) sorar; iptal yarım kalırsa script kaldığı yerden devam eder.
- **VBScript'te `resume` değişken adı derleme hatası verir** (`On Error Resume Next` anahtar kelimesi). Adım dosyalarında kullanma.
- **SE16N'de `USMD_CREQUEST=95*` joker sonuç vermez** (iç biçim baştaki sıfırlarla). CR numaralarını tek tek sorgula; tam değer çalışır.
- **ATC "Possible sequential read on a sorted table" (öncelik 2) `"#EC CI_SORTSEQ` ile kapanmadı** (iki aday satırda denendi). Yeri ATC ekranından bulunmadan pseudo-comment deneme; bulgu Kapı 3'te bildirilir.
- **TSQ'da USMD_REASON listesini `max` kısıtlı okuma:** 16 nedeni için 1635 kayıt vardı, 40 satırlık örnek "son 30 günde yok" sonucuna götürdü. Tarih penceresi analizi için tamamını oku.

## TILES-591'den (17.11.2026)
- **T100'ün dil alanı `SPRSL`'dir, `SPRAS` değil.** `se16n_read` "secim ekraninda alan yok: SPRAS" ile durdu. Mesaj metni ararken `ARBGB=Z*` ekle; yoksa ilk 500 satır standart mesaj sınıflarıyla dolar ve Z mesajı görünmez.
- **Dinamik doldurulan mesaj CROSS'ta görünmez.** `ls_return-number = '577'` ile dönen mesajın kullanım yeri `CROSS | TYPE=N` sorgusunda çıkmadı. Programın çağırdığı FM'leri (`TFDIR` → include adı) indirip kaynakta ara; FM'in kullanım yerini ise `CROSS | TYPE=F;NAME=<FM>` verir.
- **FM include'u SE38'den açılınca Function Builder'a yönlenir.** Editör ve durum alanı ID'leri farklıdır (`scripts.md` → "Fonksiyon modülü include'ları"). `se38_read/check/apply/activate` artık bu ekranı tanıyor. ATC ve ana program sözdizimi için `SAPL<FG>` ver.
- **Kapı kaydı ile yazan adımı aynı komutta çalıştırma.** `state.ps1 -Gate 3` ve `se01_release` aynı PowerShell çağrısında olunca hook, kapı henüz yazılmadığı için komutu reddetti. Önce kapıyı ayrı komutla kaydet.
- **SE37 test ekranında import parametresini boş bırakma.** "Enter Parameter Value" popup'ı açıldı ve oturum orada kaldı; F12 ile kapatıldı. Boş değer senaryosunu SE37'den test etme.
- **Arka planda SAP adımı çalışırken aynı `-Key` ile ikinci adım çalıştırma.** Ekran izi tutmadı, `lib.vbs` yeni oturum açtı ve TSQ'da iki sahipsiz oturum kaldı (sonda elle kapatıldı).
- **TSD-TSQ farkı requestsiz olabilir.** Include TSD'de başka kullanıcı tarafından değiştirilmiş ama hiçbir request'te yoktu (`REPOSRC` UNAM/UDAT ile görüldü; `E071`, `TLOCK`, `DWINACTIV` boş). Bu durumda kendi request'in o değişikliği de taşır; kullanıcıya sor.

## TILES-1414'ten
- **SAP yeniden açılınca oturum numaraları değişir.** Eski numara kullanıcının oturumuna denk geldi ve script `ZPP0112` ekranını değiştirdi. `lib.vbs` artık ekran izini karşılaştırıyor. Yine de `probe.vbs`'te beklemediğin bir işlem kodu görürsen dur.
- **Paralel Claude oturumları aynı `sapjira_myses_*` dosyalarını paylaşıyordu.** Çözüm (13.11.2026): `run.ps1 -Key <Jira no>`; dosyalar talep başına ayrılır. `-Key` verilmeden çalıştırılırsa sorun geri gelir.
- **STMS kuyruğu eski görüntüyü gösterebilir.** Başlıktaki tarih/saate bak, "request yok" demeden önce yenile (F5). Sayfa sayfa tarama yerine Request filtresi kullan.
- **Filtre açıkken request numarası başlıkta da görünür.** `FindLabel` başlığı bulur, import "No transport request selected" der. Kuyruk satırı 8. satırdan sonradır.
- **Yeni program SE38'de:** `btnNEW` → başlık + `cmbTRDIR-SUBC.Key = "1"` → kaydet → paket → `btn[8]` Create Request. Transport penceresi alakasız request önerir.
- **Serbest bırakılmış objeyi yeni request'e almak:** Değişiklik yoksa SAP transport sormaz. Değişiklik sonrası request yalnızca `LIMU REPS/REPT` içerir. Tam program için request satırındayken (görevde değil) Include Objects → Object List from Request kullan, E071'de `R3TR PROG` gör.
- **String template dönüşüm rutini uygulamaz.** `LENUM` alanı mailde 20 hane olur; `WRITE ... TO` + `CONDENSE` kullan. `LENUM` ve `CHAR20` ekranda farklı görünse de iç değerleri aynıdır.
- **Mail gönderen testten önce SOST'a bak.** TSQ'da satırların tamamı "Beklemede" kaldı, mail dışarı çıkmadı. Teslimat TSQ'da doğrulanamaz; gövdeyi SOST'ta belge görüntüleyerek kullanıcı kontrol eder.
- **Test tarihini önce SE16N'den seç.** Yalnızca hedef paleti etkileyen tarih, gereksiz alıcı satırı oluşturmaz.

## Skill bakımı (13.11.2026)
- **`run.ps1` çıktısını `Select-Object -First` ile kesme.** Pipeline script'i yarıda durdurdu, `save_fp.vbs` çalışmadı; sonraki iki çağrı oturumu tanımayıp yenisini açtı ve TSQ'da iki sahipsiz ek oturum kaldı. Çıktıyı değişkene al, sonra kes.
- **cscript yönlendirilmiş çıktıyı OEM kod sayfasıyla (cp857) yazar.** `run.ps1` artık bu kodlamayla okuyor; Türkçe karakterler doğru gelir. `//U` bu çağrı biçiminde hiç çıktı vermedi.
- **TSQ'da E070'te görev satırı yoktur.** `tr_objects.vbs` TSQ'da "gorev yok" der; görev kontrolü TSD'de yapılır.
- **SE01 log özeti hedef sistem adımlarını da gösterir** (`Export | tarih | (0) Completed`, altında TSQ import adımları). `tr_log.vbs` bunu okur.
- **ST22 "Today" tüm kullanıcıların dump'larını listeler;** kendi dump'ını UNAME kolonundan seç. Uzun metnin ilk satırları her sayfada tekrar eden sabit başlıktır.

## Alan doldurma: önce sil, sonra yaz
Testlerde SE16N/SE11'e girince alanlarda önceden kalan yazılar vardı; silinmeden yazılan değer eskisinin sonuna eklendi ve işlem hatalı çalıştı. Kural, ekran hangi yolla kullanılırsa kullanılsın aynı: **doldurduğun her alanı önce boşalt, sonra yaz, sonra okuduğunu doğrula.**
- **Script ile:** `.Text = ...` yerine `SetField id, değer` (boşaltır + yazar + geri okur). SE16N'de tablo adını girip Enter'dan sonra önce `Se16nClearSel` ile tüm LOW/HIGH satırlarını sil; yalnızca kendi alanını yazmak yetmez, başka satırda kalan eski filtre sonucu daraltır. Aralık alanında HIGH'ı `ClearField` ile boşalt.
- **Ekranı elle (computer-use) kullanırken:** Alana tıkla → `Home` → `Shift+End` → `Delete` → yaz. Enter'dan önce alanı zoom ile oku. SE16N'de seçim tablosundaki diğer satırlarda değer kalmış mı bak, varsa sil.
- **Otomatik tamamlama listesi** alanın altında açılır ve alttaki alanı (ör. SE51'de ekran numarası) kapatır; o noktaya tıklamak listedeki bir öneriyi seçer. Listeyi kapatmak için `Escape` kullanma: SAP alanı eski değerine döndürür. Başka bir boş yere tıkla ya da doğrudan işlem tuşuna (F6/F7/F8) bas.
- **Çoklu seçim** (More/→ butonu) içinde kalan değerler alanın kendisinde görünmez; ikon dolu görünüyorsa çoklu seçimi açıp temizle ya da kullanıcıya söyle.

## Oturum ve ekran
- **Kullanıcının ana oturumunda çalışma.** İki script arasında kullanıcı pencereye dokundu, ekran başka işleme geçti ve SE11 değişikliği kayboldu. Bu yüzden `lib.vbs` her zaman ayrı bir oturum açar.
- **Fare ve klavyeyle SAP sürmek yavaş ve kırılgandır.** Clipboard'dan alana eski bir metin yapıştırılabilir. Mümkün olan her şeyi scripting ile yap. Ekranda veya clipboard'da gördüğün kullanıcı bilgisini hiçbir yere yazma.
- **Küçültülmüş pencerede modal onaylar işlemeyebilir.** STMS'te "Continue" ve "Cancel" tepkisiz kaldı. Sebep, `wnd[1]`'in üstünde açılan görünmez bir pencereydi (`wnd[2]` "Start import"). Bu adımı `-NoIcon` ile çalıştır ve `wnd[2]`'yi kontrol et.
- **TMS RFC sırasında oturum meşgul olur.** Bu sırada `findById` "control could not be found" hatası verir. Önce `WaitIdle` çalıştır, sonra tekrar dene.
- **Döngülere üst sınır koy.** Sayfa boyutu 0 gelince bir döngü sonsuza girdi ve cscript'i öldürmek gerekti.

## SE11 / SE38
- **Transport penceresi son kullanılan request'i önerir.** Bu öneri alakasız bir request olabilir (ör. "Sistem Saglik Agent"). Talebe ait yeni bir request aç ya da doğru request'i elle gir.
- **Girintili `*` yorum ABAP'ta hatadır.** `*` yalnızca 1. kolonda yorum sayılır; girintili satırlarda `"` kullan.
- **Inline `FIELD-SYMBOL(<x>)` aynı metotta ikinci kez tanımlanamaz.** Yeni koda benzersiz bir isim ver (ör. `<fs_brgew_cs_a>`).
- **JOIN eklerken alanları nitele.** MARA join'e girince `hoehe`, `laeng`, `breit` ve `meabm` belirsizleşir; `marm~hoehe` gibi yaz.
- **Yeni QUAN/CURR alanları referans ister.** Referans olarak yapıdaki bir birim alanını göster (ör. `<YAPI>-GEWEI`).
- **Aktivasyondaki "Enhancement category missing" uyarısı** çoğu Z yapıda zaten vardır. Yeni bir sorun değildir; kullanıcıya böyle söyle.
- **Sözdizimi kontrolü eski uyarıları da listeler** (generic key vb.). Yalnızca hatalar ve yeni satır aralığındaki mesajlar önemlidir.

## ALV ve test
- **Rapor varsayılan layout ile açılıyorsa** (`is_variant` + `i_save='A'`), DDIC'ye eklenen yeni alanlar **gizli** gelir ve kullanıcı ilk açışta göremez. Jira notunda kolonların nasıl açılacağını adım adım anlat. Layout'u kaydetme kararı kullanıcınındır.
- **"Düzeni değiştir" penceresinde** `CONTAINER1_LAYO` gizli kolon kümesidir, `CONTAINER2_LAYO` görünen kolonlardır. Kolon adı yoktur; `SELTEXT` başlığıyla eşleştir.
- **Gizli kolonlar `GetCellValue` ile okunamaz.**
- **TSD verisi zayıftır.** Örneğin CS satırlarında brüt ağırlık hep 0'dı. Anlamlı testi TSQ'da yap; değeri dolu malzemeleri SE16N ile bul.
- **Karşılaştırmalı test en güçlü kanıttır.** Aynı malzeme için "eski yol" ile "yeni yol" aynı değeri vermeli. Bir de "değer yok" senaryosu ekle: birim tanımsızsa sonuç 0 olmalı ve dump olmamalı.
- **SE16N seçim tablosunda satır sırası tabloya göre değişir.** Satırı `GS_SELFIELDS-FIELDNAME` (kolon 6) ile bul; sabit indekse güvenme.

## Transport / STMS
- **Serbest bırakmada önce görev, sonra request gelir.** Export log'unda "(0) Completed" görülmeli.
- **TSQ import kuyruğu kullanıcıya kayıtlı bir filtreyle açılabilir** ve tek bir request gösterebilir. Edit → Delete All Filters ile kaldır, sonra **kullanıcıya söyle**, çünkü onun görünümünü değiştirdin.
- **"Import Request"e basmadan önce imleç yalnızca hedef satırda olmalı.** İmleç başkasının satırındaysa o request import edilir. Açılan pencerede request numarasını doğrula.
- **TSQ'da otomatik import çalışıyor olabilir.** `stms_import.vbs` kuyruk satırında RC görürse import etmeden durur; yine de Import History'ye bak.
- **RC 4 kullanıcı tarafından kabul edildi.** RC 8 ve üstünde dur ve log'u göster.

## Jira
- **Statü geçişi:** Effort Estimation'dan In UAT'ye doğrudan geçilebiliyor. Id kayda göre değişir (TILES-819: 5, TILES-1414: 4); önce `listJiraIssueTransitions` ile oku.
- **Talebi açan kişi** `reporter.accountId`'dir. Atamayı `editJiraIssue` ile `assignee` alanına yap.

## TILES-471 (ZMM0141, 20.11.2026)
- `IF condense( ... ) IS INITIAL.` bu sürümde sözdizimi hatası ("Unexpected operator IS"): IS INITIAL'ın solunda fonksiyonel ifade olmaz; önce değişkene ata.
- SE51 alfanümerik layout editöründe table control'e kolon eklemek pratik değil: görünür alan TC genişliğinde biter, sağdaki kolonlar görünmez ve araya kolon eklenemez. Kolon eklemeyi kullanıcı grafik editörde yapar (ya da RPY_DYNPRO_* ile). SE51 ayarı: Utilities > Settings > Screen Painter > `RSEUMOD-MOTIF`.
- SE41 status düzenleme: değiştirme modunda bölümler kapalı gelir; `lbl[21,<satır>]` (ikon B_EXPA) odaklanıp F2 ile açılır. Uygulama araç çubuğu kutuları `txt[26|37|48|59|70|81|92, 7|10|13|...]`. Yeni kodda sırayla: "Enter Function Text" (Static `radRSMPE-B_TXT_STAT`) → metin/ikon/bilgi (`txtRSMPE-MENU`, `ctxtRSMPE-ICON_NAME`, `txtRSMPE-INFO_TEXT`) → "Assign Function to Function Key" listesi (satıra odaklan + Devam). Ctrl+F3 aktive eder.
- `se38_activate`: tek obje "Inactive Objects" listesinde zaten seçili gelir; tekrar `Selected = True` hata veriyordu (düzeltildi).
- Kullanıcı SE51'de aynı programın ekranını düzenlerken SE38 include'u değiştirme modunda açmaz (`se38_apply` DUR "degistirme modunda degil").
- (22.11) **DDIC programatik:** DDIF_*_PUT + _ACTIVATE, ardından TR_TADIR_INTERFACE (srcsystem = `CONV srcsystem( sy-sysid )`; tip uyuşmazlığı dump verir ve işi geri alır) ve TR_APPEND_TO_COMM_OBJS_KEYS. TRANSP tabloya STRING alanı eklemek için exclass '4' (deep) gerekir; 3 ile aktivasyon rc 8. DD02V'de as4local yok.
- (22.11) **SE54 TMG** script ile yaratılabilir (`adim\se54_*.vbs`); paket alanı değiştirilemez.
- (22.11) **SE41 ikon:** ICON_CHECKLIST geçersiz (popup döngüye girer), ICON_CHECK geçerli. İkon metni hücreye çift tık → "Function Attributes" → RSMPE-ICON_TEXT. Aynı fonksiyon kodu ikinci statüde paylaşılır (metin/ikon ortak). Fonksiyon tuşu penceresi her statüde ayrı.
- (22.11) **CUA programatik:** RS_CUA_INTERNAL_FETCH/WRITE (tr_key PROG/CUAD, state 'I', `sy-tcode = 'SE41'`) ile başlık (TIT) eklendi; aktivasyon sonra se38_activate/SE41 Ctrl+F3 ile. Modal popup için mevcut STATUS_0250 gibi yalın bir statü yeniden kullanılabilir; butonlar ekranın üzerine konur.
- (22.11) **Smartform programatik (CL_SSF_FB_SMART_FORM):** XML_DOWNLOAD/XML_UPLOAD ile değiştirilebilir. Kök düğüme `xmlns:sf` + ifr `xmlns` eklenmeli; satırlar etiket sınırında ayrıksız birleştirilip `set_normalizing( abap_false )`. Yazma: enqueue(suppress_corr_check) → store(im_active) → dequeue → FB_GENERATE_FORM (0 olmalı) → TR_APPEND R3TR SSFO. **Döngü WCOND'unda iki satır üretimde sözdizimi hatası verdi (GENERATE 4)**; ikinci koşulu metin düğümüne sf:COND olarak taşı. Hata listesi: SMARTFORMS > Kontrol et (tbar btn[28]) → `wnd[0]/shellcont[1]/shell` grid.
- (22.11) **CATSXT_SIMPLE_TEXT_EDITOR** satır tipi TXLINE CHAR72; kaydırma kalıcı satır sonuna dönüşür. Satır sonu korunacaksa modal ekran + cl_gui_textedit (wordwrap_to_linebreak_mode false, get/set_textstream).
- (22.11) **Jira ek yükleme:** curl `CRYPT_E_NO_REVOCATION_CHECK` hatasında `--ssl-no-revoke`.
- (22.11) **se38_read TSQ'da import sonrası eski sürümü okuyabilir** (açık editör tamponu); REPOSRC-UDAT/UTIME ile doğrula, yeniden oku.
- (22.11) **Excel COM bu ortamda diske yazamıyor:** Workbooks.Open ReadOnly=True açıyor, Save/SaveAs hata vermeden hiçbir şey yazmıyor. Kaydettikten sonra mutlaka LastWriteTime'a bak. Çözüm: xlsx'i zip olarak açıp sheet/styles XML'ini PowerShell ile düzenle (TILES-471 scratchpad xlsx_edit.ps1 kalıbı), sonra Excel ile salt-okunur açıp doğrula.
- (22.11) **Jira atama:** editJiraIssue'da assignee'yi düz accountId string'i olarak vermek alanı BOŞALTTI (hata yok). {"accountId": "..."} nesnesi ile ver ve yanıttaki assignee'yi kontrol et.
