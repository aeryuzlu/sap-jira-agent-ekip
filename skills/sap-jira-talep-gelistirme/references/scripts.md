# Script kataloğu

Tüm SAP adımları `scripts/run.ps1` ile çalışır. Bu dosya `lib.vbs` (oturum, yardımcılar), `grid.vbs` (ALV) ve adım dosyasını birleştirip `cscript` ile koşturur.

```powershell
$sk = "$env:USERPROFILE\.claude\skills\sap-jira-talep-gelistirme\scripts"
& "$sk\run.ps1" -Sys TSQ -Step se38_read.vbs -Key TILES-1500 -A "ZMM_P_0030_I02","$env:TEMP\I02_tsq.abap"
```

- **`-Sys`**: `TSD` veya `TSQ` (TSP kabul edilmez).
- **`-Key`**: Talebin Jira numarası (yalnızca harf, rakam, `-`). Oturum ve ekran izi dosyaları `sapjira_myses_<SYS>_<KEY>.txt` / `sapjira_myfp_<SYS>_<KEY>.txt` olur; her talep kendi SAP oturumunu kullanır. Bir talebin tüm adımlarında aynısını ver. Verilmezse eski ortak dosyalar kullanılır (paralel çalışmada güvensiz).
- **`-A`**: Adımın argümanları. Bash'ten `-File` ile değil, `powershell -Command "& 'run.ps1' -Sys TSQ -Step x.vbs -A 'a','b'"` biçiminde çağır; yoksa ikinci argüman kaybolur.
- **Oturum koruması:** `run.ps1` her adımdan sonra `save_fp.vbs` ile oturumun işlem kodu ve başlığını `%TEMP%\sapjira_myfp_<SYS>.txt`'ye yazar. `lib.vbs` eşleşmezse o oturuma dokunmaz, `UYARI:` yazıp yeni oturum açar. Önceki adımın ekranına güveniyorsan bu uyarıda dur.
- **Çıktıyı pipeline'da kesme:** `run.ps1 ... | Select-Object -First N` script'i yarıda durdurur; ekran izi kaydedilmez, sonraki çağrı oturumu tanımaz ve arkada sahipsiz bir ek oturum kalır. Çıktıyı önce değişkene al (`$o = & run.ps1 ...`), sonra kes.
- **`-NoIcon`**: Pencereyi küçültmeden çalıştırır. Yalnızca STMS import gibi modal onay isteyen adımlarda kullan.
- **Çıkış kodları:**

  | Kod | Anlam |
  |---|---|
  | 0 | Tamam |
  | 1 | Oturum/erişim hatası; ya da adım VBScript çalışma zamanı hatasıyla yarıda kaldı (`run.ps1` bu durumda `DUR: adim calisma zamani hatasiyla yarida kaldi` yazar; cscript'in kendisi 0 döndürür) |
  | 2 | Doğrulama başarısız; beklenen satır/obje yok |
  | 3 | Beklenmeyen popup |
  | 4 | Sözdizimi hatası |
  | 5 | Kullanıcı tıklaması gerekiyor |

  "DUR:" ile başlayan satır, script'in bilerek durduğu anlamına gelir. Bunu kullanıcıya ilet; zorlayarak devam etme.
- **Kendi adım dosyan:** Talebe özel testler için `$env:TEMP` altına `.vbs` yaz ve `-Step <tam yol>` ver. `lib.vbs` ile `grid.vbs`'teki her şey o dosyada da kullanılabilir.
- **Oturumları listelemek:** `cscript //nologo "$sk\probe.vbs"` (run.ps1 olmadan çalışır).

## lib.vbs yardımcıları

| Ad | İş |
|---|---|
| `S` | Claude'un ek oturumu (GuiSession) |
| `ARGS` | Adım argümanları |
| `Tcode "SE38"` | `/n` ile işlem koduna gider ve bekler |
| `WaitIdle` | Oturum meşgulken bekler |
| `HasWnd(n)` | `wnd[n]` başlığını döndürür; pencere yoksa `""` |
| `Status` | Durum çubuğunu, wnd1 ve wnd2'yi yazar |
| `Dump obj, 0` | Kontrol ağacını yazar (ID keşfi için) |
| `ListRows(max)` | Klasik liste ekranını satır metinlerine çevirir |
| `FindLabel("TSDK...")` | Tam metinle etiket ID'si bulur |
| `SetField id, değer` | Alanı **önce boşaltır**, sonra yazar ve geri okuyarak doğrular; tutmazsa `DUR:` + çıkış 2. Giriş alanına değer yazan her yerde `.Text = ...` yerine bunu kullan |
| `ClearField id` | Alan varsa boşaltır, yoksa sessizce geçer (aralığın HIGH alanı, opsiyonel filtre alanları) |
| `Se16nQuery(tab, "ALAN=değer;...", max)` | SE16N'i açar, seçimi temizler, koşulları FIELDNAME ile bulduğu satırlara yazar, çalıştırır; sonuç grid'ini ya da `Nothing` döndürür. Talebe özel adımlarda SE16N için bunu kullan |
| `Se16nClearSel` | SE16N seçim tablosundaki tüm LOW/HIGH değerlerini sayfa sayfa siler. Tablo adını girip Enter'dan sonra, kendi filtreni yazmadan **önce** çağır |

**Alan doldurma kuralı:** Ayrıntı `dersler.md` → "Alan doldurma". Çoklu seçim (More/→ butonu) bu yardımcılarla temizlenmez; seçim ekranında çoklu seçim ikonu doluysa dur ve kullanıcıya söyle.

## grid.vbs yardımcıları

| Ad | İş |
|---|---|
| `FindGrid(S.findById("wnd[0]"))` | İlk ALV grid'i bulur |
| `ShowColumnsByHeader G, Array("Başlık1",...)` | Varsayılan layout'ta gizli kolonları **yalnızca bu çalıştırma için** gösterir |
| `EchoGrid G, Array("MATNR","ALAN"), 50` | Kolon değerlerini yazar |
| `EchoVisibleColumns G` | Görünen teknik kolon adlarını yazar |

Gizli kolonlar `GetCellValue` ile okunamaz. Önce `ShowColumnsByHeader` çalıştır, sonra grid'i yeniden `FindGrid` ile al.

## Fonksiyon modülü include'ları (TILES-591, 17.11.2026)

FM include'u (`L<FG>U<nn>`; adı `TFDIR | FUNCNAME=<FM> | FUNCNAME,PNAME,INCLUDE` → `L` + PNAME'in `SAPL`'siz hali + `U` + INCLUDE) SE38'de açılınca SE37 Function Builder'a yönlenir. Editör `wnd[0]/usr/tabsFUNC_TAB_STRIP/tabpSOURCE/ssubSCREEN_HEADER:SAPLEDITOR_START:8430/cntlEDITOR/shellcont/shell`, durum alanı `txtHEADER-FBFOOTLINE`; Kontrol `btn[26]`, Aktive et `btn[27]` SE38 ile aynı. `se38_read` ve `se38_check <INCLUDE>` TSQ/TSD'de doğrulandı; `se38_apply` / `se38_activate` bu ekranı tanır (ilk yazma kullanımı TILES-591). Mesajın nerede verildiği dinamikse (`ls_return-number = '577'`) CROSS'ta görünmez; FM kaynaklarını indirip ara. ATC için fonksiyon grubunun ana programını (`SAPL<FG>`) ver.

## Adımlar

**YSP (eski sistem, salt okuma):** `-Sys YSP` yalnızca `se38_read.vbs`, `se16n_read.vbs` ve `close_session.vbs` ile çalışır; `run.ps1` diğer adımları `DUR:` ile reddeder, `lib.vbs` de `SAPJIRA_RO=1` olmadan YSP'ye bağlanmaz. Eski programları referans olarak okumak içindir (TILES-740'ta YSP/111'de doğrulandı). YSP'ye hiçbir yazma yapılmaz.

| Script | Argümanlar | Ne yapar |
|---|---|---|
| `se38_read.vbs` | PROGRAM, çıktı dosyası | Kaynağı UTF-16 dosyaya yazar. Sınıf metodu include'u verilirse (adı `cm_include.ps1` üretir) Class Builder editöründen okur (TSQ'da doğrulandı, `obje-turleri.md`). Editör bulunamazsa `DUR:` (çıkış 3). |
| `cm_include.ps1` | `-Class <SINIF> -Index <TMDIR-METHODINDX>` ya da `-Part CU\|CO\|CI\|CCDEF\|CCIMP\|CCMAC` | **SAP'ye dokunmaz** (PowerShell). Sınıf metodu / sınıf bölümü include adını üretir (`<SINIF>` 30 karaktere `=` ile doldurulur + `CM` + 3 haneli 36'lık sıra). Sıra no: `TMDIR \| CLASSNAME=<SINIF> \| CLASSNAME,METHODINDX,METHODNAME`. |
| `se38_apply.vbs` | PROGRAM, plan dosyası (UTF-8) | Edit planını uygular. Kaydetmez. `@@EXPECT` tutmazsa ya da bir REPLACE aralığının sınır satırı `@@EXPECT` ile korunmuyorsa hiçbir şeyi değiştirmeden `DUR:` (çıkış 2). |
| `se38_create.vbs` | PROGRAM, başlık, paket, `REQUEST` veya `NEW:açıklama`, [TİP `1`\|`I`] | **TSD, Kapı 1+2 ister (hook).** SE38'de yeni program yaratır; TİP verilmezse yürütülebilir program (1), `I` include (TILES-815'te eklendi; ilk kullanım TILES-815). Akış: özellikler → paket (Object Directory) → transport (NEW: ise yeni request açar, önerilen request'i kullanmaz). Program varsa DUR (çıkış 2). Yarım kalmış yaratma popup'larından devam eder. Editör 6 satırlık şablonla açılır; editörü kaydedip kaynağı `se38_apply` ile yaz (TILES-815'ten itibaren `se38_apply` son satıra kadar uzanan REPLACE'te son satırı da siler; TSD'de doğrulanana kadar uygulamadan sonra kaynağı geri oku, bkz. dersler TILES-850). `REQUEST=` yazar. TILES-850'de doğrulandı. |
| `se38_textpool.vbs` | PROGRAM, metin dosyası (UTF-8: `I\|B01\|metin`, `S\|P_DAYS\|metin`), REQUEST | **TSD, Kapı 1+2 ister (hook).** SE38 Metin öğeleri: text symbol tablosuna (boş olmalı, en fazla 27 satır) ve seçim metinlerine yazar, kaydeder, aktive eder, görüntüleme modunda geri okuyup doğrular. TILES-850'de doğrulandı (19+2). |
| `se38_check.vbs` | [PROGRAM] [satır_bas satır_son] | Sözdizimi kontrolü yapar. Hatada çıkış 4 verir. Aralıktaki mesajları `<<YENI` diye işaretler. PROGRAM yoksa açık editörü kontrol eder (`se38_apply`'den hemen sonra); PROGRAM verilirse onu görüntüleme modunda açıp kontrol eder (aktivasyondan sonra ana program için). Editörde kaydedilmemiş değişiklik varken PROGRAM verilirse popup'ta durur (çıkış 3). |
| `se93_create.vbs` | TCODE, kısa metin, PROGRAM, paket, REQUEST | **TSD, Kapı 1+2 ister (hook).** SE93'te rapor işlem kodu (program + seçim ekranı 1000, SAP GUI for Windows) yaratır, paket/transport pencerelerini doldurur. İşlem kodu varsa DUR (çıkış 2). Başarıda `TCODE=` yazar. TILES-815'te keşfedildi; script hali TILES-740'ta doğrulandı (ZMM0145, TSD: Object Directory + transport popup'ları, TSTC'de program + ekran 1000). |
| `se38_activate.vbs` | REQUEST, [ÖNEK] | Aktive eder, transport sorusuna verilen request'i girer. Birden çok inaktif obje varsa açılan "Inactive Objects" listesinde ÖNEK'le başlayan tüm objeleri seçer (liste dışı obje varsa ya da ÖNEK yoksa DUR); yeni program + include'lar birlikte aktive edilirken ÖNEK = ana program adı (TILES-815). Hata mesajı, kapanmayan popup veya "inactive" durumda `DUR:` + çıkış 2/3 verir. |
| `se11_add_fields.vbs` | YAPI, alan dosyası, `REQUEST` veya `NEW:açıklama`, [`TAB`] | Yapının sonuna alan ve referans ekler, aktive eder. `REQUEST=` satırını yazar. 4. argüman `TAB` ise şeffaf tabloya ekler (alt ekran 2201, veri öğesi kolonu 3; referans alanı desteklenmez → DUR). Tablo modu TILES-471'de doğrulandı (ZMM_CHG_HEAD; "Warning during activation" çıkar, DB otomatik genişler). |
| `se51_flow_insert.vbs` | PROGRAM, DYNNR, SATIR, BEKLENEN_ÖNCEKİ_SATIR, METİN, REQUEST | **TSD.** SE51 akış mantığına SATIR'ın önüne tek satır ekler, önceki satırı doğrular, Ctrl+F3 ile aktive eder. Argümanda çift tırnak kullanma (cscript'e `\"` geçer, argümanlar kayar). TILES-471. |
| `se51_elem_set.vbs` | PROGRAM, DYNNR, ALT_SEKME, KOLON_NO, `ALAN=DEĞER;...`, REQUEST | **TSD.** SE51 eleman listesinde alan özelliği yazar ve aktive eder. Alt sekmeler: `tabpFL` General, `tabpTX`, `tabpFM` Special, `tabpEF` Display, `tabpMG` (10 Entry help, 13 Function code), `tabpCM` References (4 Search Help, 5 Reference field). TILES-471 (0200 MAT1). |
| `se01_release.vbs` | REQUEST | Önce görevleri, sonra request'i serbest bırakır; export RC'sini bekler ve `EXPORT_RC=` yazar. Export bitmediyse, RC okunamazsa veya RC 8+ ise `DUR:` + çıkış 2 (import'a geçme). |
| `stms_import.vbs` | REQUEST, [DRY] | **`-Sys TSQ -NoIcon`** ile çalıştır. Kuyruğu Request filtresiyle tek satıra indirir, yeniler, sadece o satırı import eder; RC'yi kuyruk satırından okur. `DRY` import etmez. Satırda zaten RC varsa (ör. otomatik import) import etmeden `DUR:` + çıkış 2 verir. Filtre kullanıcının görünümünde kalır; kullanıcıya söyle. |
| `tr_objects.vbs` | REQUEST | Request'in kendi objelerini (ör. Include Objects ile eklenen `R3TR PROG`), görevlerini ve görev objelerini verir (E070/E071). TSQ'da görevler bulunmaz ("gorev yok" normaldir); görev kontrolü için TSD'de çalıştır |
| `se16n_read.vbs` | TABLO, [koşullar], [kolonlar], [max_satır] | Genel SE16N okuma. Koşullar `"ALAN=değer;ALAN2=değer"` (`*` joker), kolonlar `"MATNR,BRGEW"`; boş bırakılacak argümana `-` ver. Satırları `|` ile yazar, sonda `SATIR=n`. Örnekler: işlem kodu → program `"TSTC","TCODE=ZMM0044","TCODE,PGMNA"`; yapı alanları `"DD03L","TABNAME=<YAPI>","POSITION,FIELDNAME,ROLLNAME"`. Seçim satırını FIELDNAME ile bulur. Dil anahtarı için `SPRAS=T` ve `SPRAS=TR` aynı sonucu verir (TSQ'da doğrulandı). |
| `st22_read.vbs` | [`LIST` \| satır_no], [max_satır], [`TODAY`\|`YESTERDAY`] | Salt okuma. `LIST`: günün dump listesi (tüm kullanıcılar; no \| tarih \| saat \| kullanıcı \| hata \| exception \| program). Satır no: o dump'ın uzun metni (varsayılan 400 satır; "Source Code Extract" genelde ilk 150–300 satırda). |
| `tr_log.vbs` | REQUEST | Salt okuma. Transport log özeti: export ve TSQ import adımları `(RC) durum` ile, sonda `MAX_RC=`. Import RC 8+ olduğunda kullanıcıya bunu göster. |
| `apply_plan_local.ps1` | `-Source kaynak.abap -Plan plan.txt -OutFile sonuc.abap` | **SAP'ye dokunmaz** (PowerShell, cscript değil). Edit planını `se38_read` çıktısının yerel kopyasına `se38_apply` kurallarıyla uygular; ayrıca blokların alttan yukarı sıralandığını denetler, REPLACE'in sildiği satırları yazdırır ve `@@EXPECT` ile korunmayan sınır satırı için `UYARI:` verir. Sonuç dosyası `sap-kod-review`'a ve Kapı 2 diff'ine girer. |
| `atc_check.vbs` | PROGRAM, [çıktı dosyası] | Kaynağı değiştirmez. SE38'de ATC çalıştırır (SLIN ve Code Inspector kontrolleri dahil), bulguları gruplayıp sıralı yazar: `adet \| öncelik \| kontrol \| mesaj \| obje`, sonda `BULGU=n (oncelik 1: .., 2: .., 3: ..)`. Değişiklikten önce ve aktivasyondan sonra dosyaya alıp `Compare-Object` ile karşılaştır; aynı kaynakta iki çalıştırma aynı çıktıyı verir. Bulgu satır numarası içermez; yeni bulgunun yerini ATC ekranından ya da mesajdan bul. Editörde kaydedilmemiş değişiklik varken çalışmaz. |
| `tr_conflicts.vbs` | `"OBJ1,OBJ2,..."`, [KENDİ_REQUEST \| `-`] | Salt okuma, **TSD**. Objeler başka bir açık request'te kilitli mi (TLOCK)? Ad ön ek gibi aranır (`ZMM_P_0030` → include'ları da). Kendi request'in ve görevleri sayılmaz. Yabancı kilit varsa `DUR:` + çıkış 2. |
| `state.ps1` | `-Key <JIRA>` + isteğe bağlı `-Set a=b,c=d`, `-Gate n`, `-Event "metin"`, `-File ad=yol` | **SAP'ye dokunmaz** (PowerShell). Talep durumunu `%USERPROFILE%\.claude\sap-jira-work\<JIRA>\state.json`'da tutar; `WORKDIR=` ve güncel durumu yazar. Parametresiz çağrı yalnızca okur (klasör yoksa oluşturur). Her değişiklik zaman damgalı olay olarak kaydedilir. |
| `make_rollback_plan.ps1` | `-Current güncel.abap -Original orijinal.abap -OutFile plan.txt` | **SAP'ye dokunmaz** (PowerShell). Güncel kaynağı orijinale döndüren edit planını üretir (tek `@@REPLACE`), planı bellekte uygulayıp orijinali verdiğini doğrular. Fark yoksa plan yazmaz. Plan `se38_apply.vbs` ile uygulanır. |
| `prog_hash.ps1` | `-Mode check\|save -Program <ANA_PROGRAM> -Items "<INCLUDE>=<dosya>",... [-Jira <JIRA>]` | **SAP'ye dokunmaz** (PowerShell). İndirilen include'ların SHA-256 içerik karmasını `_programlar\<ANA_PROGRAM>\kaynak-karma.json` ile karşılaştırır (`check`: çıkış 0 hepsi aynı, 3 değişen/yeni/kayıt yok) ya da yazar (`save`). Satır sayısı aynı kalıp içeriği değişen include'u yakalar. Kullanım: `program-bilgisi.md`. |
| `gate_hook.ps1` | (stdin: hook JSON) | Elle çalıştırılmaz. `~/.claude/settings.json` PreToolUse hook'u: yazan adımları (`se11_add_fields`, `se38_apply`, `se38_activate` → Kapı 1+2; `se01_release`, `stms_import` → Kapı 3) state.json'da onay yoksa reddeder. Komut metninde `run.ps1` ile bu adlardan biri birlikte geçiyorsa tetiklenir; yalnızca metin olarak geçse bile. |
| `close_session.vbs` | – | Ek oturumu kapatır |
| `references/example_alv_test.vbs` | MATNR_low, [high] | Örnek (araç değil) karşılaştırmalı rapor testi (ZMM0044); kopyalayıp uyarla, `-Step` ile tam yol ver |
| `build_spec_docx.ps1` | `-Json spec.json -OutFile x.docx` | Spec .docx üretir (PowerShell, cscript değil) |

## Edit planı formatı (`se38_apply.vbs`)

Plan dosyası UTF-8'dir. Satır numaraları **orijinal** kaynağa göredir. Bloklar **alttan yukarı** sıralanır; böylece önce uygulanan değişiklik üstteki numaraları kaydırmaz.

```
@@LINES 2173
@@EXPECT 2001 ASSIGN COMPONENT 'MEABM2' OF STRUCTURE <fs_table> TO FIELD-SYMBOL(<fs_meabm2>).
@@EXPECT 2004 ENDIF.
@@EXPECT 1085 hoehe,
@@EXPECT 1093 INTO TABLE @DATA(lt_marm_ana).
@@INSERT 2005

            " TILES-819 Palet brut/net agirlik - Ortak rapor
            ASSIGN COMPONENT 'BRGEW_PAL' OF STRUCTURE <fs_table> TO FIELD-SYMBOL(<fs_brgew_pal_a>).
            ...
@@END
@@REPLACE 1085 1093
          marm~brgew,
          mara~ntgew,
          ...
          INTO TABLE @DATA(lt_marm_ana).
@@END
```

- `@@EXPECT` satırlarının hepsi değişiklikten **önce** kontrol edilir. Biri tutmazsa hiçbir şey yazılmaz (çıkış 2).
- `@@INSERT n`: Blok n. satırın **önüne** eklenir.
- `@@REPLACE a b`: a..b satırları silinir, blok yerine konur.
- **REPLACE aralığının ilk ve son satırına `@@EXPECT` yaz.** `apply_plan_local.ps1` ve `se38_apply.vbs` her REPLACE için silinen satırları `  - <no>: <içerik>` biçiminde yazdırır; aralığın sınır satırı (boş değilse) hiçbir `@@EXPECT` ile korunmuyorsa `apply_plan_local.ps1` `UYARI:` verir (durdurmaz, çıkış kodu değişmez), `se38_apply.vbs` ise **hiçbir şeyi değiştirmeden** `DUR:` ile çıkar (çıkış 2; kontrol doğrulama aşamasında, ilk değişiklikten önce yapılır). Yerel çıktıda `UYARI:` varsa silinen satırları tek tek oku, aralık bir satır fazla/eksik olabilir (örnek: SELECT'i değiştirirken altındaki `LOOP AT` satırının da silinmesi). Yerel araçta uyarı temizlenmeden plan Kapı 2'ye sunulmaz. Boş satır `@@EXPECT` ile yazılamaz; sınır satırı boşsa uyarı çıkmaz.
- Uyguladıktan sonra yeni satır aralığıyla `se38_check.vbs` çalıştır. Kullanıcıya göstermek için `se38_read.vbs` ile kaynağı tekrar indirip orijinalle `Compare-Object` yap.

## Alan dosyası formatı (`se11_add_fields.vbs`)

```
BRGEW_CS;ZMM_DE_BRGEW_CS;ZMM_S_ANAVERI_CHGF;GEWEI
NTGEW_CS;ZMM_DE_NTGEW_CS;ZMM_S_ANAVERI_CHGF;GEWEI
YENI_TEXT;ZMM_DE_TEXT40;;
```

Veri öğesi yoksa önce oluşturulmalı (SE11). Bu script veri öğesi yaratmaz; gerekiyorsa kullanıcıya söyle veya ayrı bir adım yaz.
