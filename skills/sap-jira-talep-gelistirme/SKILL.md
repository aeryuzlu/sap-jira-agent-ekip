---
name: sap-jira-talep-gelistirme
description: VitrA Karo / TILES Jira talebini uçtan uca hayata geçiren SAP geliştirme agent'ı — talebi okur, TSQ'da kod ve DDIC analizi yapar, fonksiyonel+teknik spec ve yapılacaklar listesi çıkarır, onayla TSD'de SAP GUI Scripting ile geliştirir (SE11/SE38, transport, aktivasyon, test), onayla request'i serbest bırakıp TSQ'ya import eder ve TSQ'da test eder, sonra Jira'da talebi açana atayıp kullanıcının anlayacağı dilde not yazar ve statüyü In UAT yapar. Kullanıcı bir TILES-/GEN- Jira numarası verip "bunu geliştir", "dev'de yap", "TSQ'ya taşı", "uçtan uca yap", "spec çıkar ve geliştir", "inhouse yapalım" dediğinde ya da bir ZMM/ZSD/ZEWM raporuna alan/kolon ekleme, küçük değişiklik talebini SAP'de baştan sona yürütmek istediğinde MUTLAKA bu skill'i kullan.
---

# SAP Jira Talep Geliştirme Agent'ı

Bu skill, bir Jira talebini (ör. TILES-819) **spec → analiz → TSD geliştirme → TSQ taşıma/test → Jira kapanışı** zinciriyle yürütür. Kod yazma ve sisteme dokunma adımları **insan onay kapılarıyla** ayrılmıştır: kullanıcı her kapıda ne yapılacağını görür, "evet" demeden bir sonraki aşamaya geçilmez. Bunun nedeni basit: TSD'ye yazılan kod, TSQ'ya giden transport ve Jira'ya düşen not başkalarını etkiler; yanlış bir varsayım geri alınması zor bir işe dönüşür.

## Varsayma, sor (sabit kural)

Hiçbir fazda varsayım yapma. Talepte, sistemde veya kullanıcının cevabında belirsiz ya da çelişkili bir nokta varsa (hangi obje, hangi alan, hangi kapsam, mevcut kuralla çakışma vb.) ilerlemeden önce kullanıcıya sor. Soruları `AskUserQuestion` ile **tek tek ve seçenekli** sor: her çağrıda bir soru, seçenekler kısa ve birbirini dışlayan. "Muhtemelen şudur" diye karar verip devam etme; makul bir varsayılan görüyorsan onu ilk seçenek olarak öner ama yine de sor.

**Tüm açık noktalar kapanmadan spec aşamasına geçme.** Analizde çıkan her açık noktayı tek tek sor; biri cevap beklerken (kullanıcıdan ya da Jira'da talep sahibinden) spec yazma, `.docx` üretme, Onay Kapısı 1'e gelme. Son açık nokta da kapandıktan sonra Faz 1 adım 3'e geç.

ABAP kod kalitesi bu skill'in kendi referanslarındadır; kod tasarlamadan ve yazmadan önce oku:

| Dosya | Ne zaman |
|---|---|
| `references/abap-kalite.md` | Faz 1 tasarım ve Faz 2 edit planı yazarken: cerrahi değişiklik, isimlendirme, 7.56 sözdizimi, Open SQL, ALV, dynpro/selection screen, metin/kodlama, aktivasyon kuralları |
| `references/abap-kaliplar.md` | Yeni kod gerektiğinde önce burada doğrulanmış kalıp ara (iki temada hizalı selection screen, docking container'da editlenebilir ALV, satır bazlı stil/buton, dialogbox popup, küçük harf koruyan popup, dosya yükleme) |
| `references/abap-inceleme-listesi.md` | Onay Kapısı 2'den hemen önce diff üzerinde uygula; kapıdaki özet tablosu buradan |
| `references/abap-hatalar.md` | Sözdizimi kontrolü, aktivasyon veya test bir hata verdiğinde belirtiyle ara |
| `references/obje-turleri.md` | Talep rapor/include ve yapı alanı dışında bir objeye dokunuyorsa (veri öğesi, sınıf metodu, metin havuzu, ekran, MDG/BRF+): hangisinin okunabildiği, hangisinin yalnızca elle yapılabildiği ve her yolun doğrulanma seviyesi |
| `references/mdg.md` | Talebin modülü MDG ise ya da metninde CR / değişiklik talebi, ana veri onayı, zorunlu alan / türetme kuralı, onay akışı, replikasyon, `ZMDG_*` geçiyorsa **Faz 0'dan önce**: talep türü (A–I), bu sistemdeki kural sınıfları ve CR tipleri, sorulacak iş kararları, TSQ'da mevcut sistem analizi sırası, elle yapılacak adımlar, test yolu. Alt ajan prompt'larına "talep MDG" notunu ve varsa `_programlar\_MDG\envanter.md` yolunu ekle |

## Her talep kendi session'ında

Skill bir Jira numarasıyla (ör. `/sap-jira-talep-gelistirme TILES-1500`) çağrıldığında işi bulunduğun session'da başlatma:

1. Kenar çubuğunda **"SAP - Jira Geliştirme"** grubunu bul (`list_groups`); yoksa eski adı **"SAP-Jira-Agent"** olanı kullan, ikisi de yoksa "SAP - Jira Geliştirme" adıyla oluştur.
2. `start_session` ile yeni bir session aç (`initiation: "user_asked"`, `context: "fresh"`, `use_worktree: false`). Başlık yalnızca Jira numarası olsun (ör. `TILES-1500`). Brief: "`/sap-jira-talep-gelistirme <Jira no>` skill'ini bu session'da çalıştır; yeni session açma."
3. Açılan session'ı `move_sessions` ile bu gruba taşı, başlığı Jira numarası değilse `set_session_title` ile düzelt.
4. Kullanıcıya session linkini ver ve dur; talebin kendisini bu session'da yürütme.

Argüman bir Jira numarası değilse (ör. skill'in kendisi hakkında soru veya iyileştirme isteği), session açma ve fazları başlatma; isteği bulunduğun session'da yanıtla. Skill'i, alt ajanları ya da referansları değiştirdiysen kullanıcıya alt ajan testlerini (`evals/README.md`) çalıştırmayı öner.

Brief'te "yeni session açma" yazan session'da (ya da başlığı zaten o Jira numarası olan session'da) bu adımı atla ve doğrudan Faz 0'dan başla.

## Talep durumu kalıcıdır (state.json)

Konuşma kapanabilir ya da özetlenebilir; talebin durumu konuşmada değil dosyada yaşar. `scripts/state.ps1` her talep için `%USERPROFILE%\.claude\sap-jira-work\<JIRA>\state.json` tutar (kullanım: `references/scripts.md`).

- **Talebe başlarken ilk iş** `state.ps1 -Key <JIRA>` çalıştır. Kayıt zaten varsa sıfırdan başlama: fazı, onaylanmış kapıları, request numarasını ve dosyaları oradan oku, kullanıcıya nerede kalındığını söyle ve oradan devam et. Devam ederken SAP/Jira'daki gerçek durumu da doğrula (ör. request serbest mi, statü ne); dosya ile sistem çelişiyorsa dur ve sor.
- Talebin tüm dosyalarını (indirilen kaynaklar, edit planı, sonuç kod, spec JSON/.docx, test çıktıları) script'in yazdığı `WORKDIR` altında tut; `$env:TEMP` kullanma. Değişiklikten önce indirilen orijinal kaynağı silme: geri alma buna dayanır.
- Güncelle: her faz başında `-Set phase=<n>`; request açılınca `-Set request=<no>`; önemli dosyalarda `-File ad=yol`; test sonucu, hata, düzeltme turu gibi olaylarda `-Event "..."`.
- **`-Gate <n>` yalnızca kullanıcı o kapıyı bu konuşmada açıkça onayladıktan sonra** yazılır. state.json'daki eski bir kapı onayı o kapının kapsadığı işi yeniden yapmaya izin vermez: devam eden oturumda yeni bir yazma adımı (TSD'ye yazma, serbest bırakma, import, Jira notu) öncesinde, onayın o adımı kapsadığından emin değilsen tekrar sor.
- Son raporda faz sürelerini ve kapılarda bekleme sürelerini `events` zaman damgalarından hesaplayıp ver.
- **Kapılar hook ile de zorlanır** (`scripts/gate_hook.ps1`, `~/.claude/settings.json` → PreToolUse). `run.ps1` ile `se11_add_fields` / `se38_apply` / `se38_activate` çalıştıran komut Kapı 1 ve 2 kaydı yoksa, `se01_release` / `stms_import` (DRY hariç) Kapı 3 kaydı yoksa çalıştırılmadan reddedilir; `-Key` verilmemişse de reddedilir. Reddedilirsen kapıyı atlatmaya çalışma (adımı başka yoldan çalıştırma, `-Gate`'i onaysız yazma): kullanıcıdan o kapının onayını al, `-Gate` ile kaydet, sonra tekrar dene. Hook yalnızca bu script'leri görür; talebe özel yazan adım dosyaları ve Jira'ya yazma yine buradaki kurallara bağlıdır.

`sap-abap-s4hana` (genel Clean ABAP, CDS/RAP) ve `vitra-abap` (VitrA obje isimleri, bilinen objeler) skill'leri tamamlayıcıdır; çakışırsa bu skill'in referansları ve programın mevcut stili önceliklidir.

## Sistemler ve güvenlik sınırları

| Sistem | Kullanım | Not |
|---|---|---|
| TSD (tiles4adev1) | Geliştirme | Sadece Claude'un açtığı ek oturumda yazılır |
| TSQ (tiles4aqa1) | Analiz + test + import | Analiz/test okumadır; import onayla |
| **TSP** | **Asla** | Canlı. Script'ler TSP'yi reddeder; ekran görüntüsünde bile TSP penceresine dokunma |

- **Kullanıcının oturumlarına dokunma.** `scripts/lib.vbs`, her sistemde Claude'a ait ayrı bir oturum açar (`CreateSession`) ve kimliğini `%TEMP%\sapjira_myses_<SYS>.txt`'ye yazar. Kullanıcı ana oturumda çalışmaya devam eder; araya girersen ekranını değiştirirsin.
- Şifre girme. Oturum yoksa kullanıcıdan SAP Logon'dan girişi iste.
- Parola, token, SAP erişim bilgisi hiçbir koşulda dosyaya yazılmaz.
- Kalıcı silme, layout/varyant kaydetme, başka kişilerin request'lerine dokunma yok.
- Jira'ya yazmak, transport serbest bırakmak ve import dışa dönük adımlardır: yalnızca ilgili onay kapısından sonra.
- İş bitince açtığın ek oturumları `close_session.vbs` ile kapat.

## Araçlar

- **Jira**: Atlassian MCP (cloudId `1a4f8322-8fa4-4dd4-99c0-1f0811cf2144`). Alan ID'leri, geçişler ve yorum şablonu: `references/jira.md`.
- **SAP**: SAP GUI Scripting, `scripts/` altındaki VBScript'ler; hepsi `scripts/run.ps1` ile çalışır:
  ```powershell
  & "<skill>\scripts\run.ps1" -Sys TSQ -Step se38_read.vbs -Key TILES-1500 -A "ZMM_P_0030_I02","C:\...\out.abap"
  ```
  `-Key` her çağrıda talebin Jira numarasıyla verilir; böylece paralel çalışan talepler aynı SAP oturumunu paylaşmaz. `close_session.vbs` dahil aynı talebin tüm adımlarında aynı `-Key` kullanılır.
  Script kataloğu ve kullanımları: `references/scripts.md`. Bilinen tuzaklar (gizli ikinci popup, filtreli import kuyruğu, girintili `*` yorum vb.): `references/dersler.md` — SAP adımlarına başlamadan önce oku.
- **Alan doldurma kuralı:** SAP alanları (SE16N, SE11, SE38, popup'lar) önceki çalışmadan kalan değeri tutabilir. Her alanı önce boşalt, sonra yaz, sonra okuyarak doğrula: script'te `SetField`, SE16N'de önce `Se16nClearSel`; ekranı elle kullanıyorsan `Home` → `Shift+End` → `Delete` → yaz. Ayrıntı: `references/dersler.md` → "Alan doldurma".
- **Spec dokümanı**: `scripts/build_spec_docx.ps1` (JSON → .docx, Python/Word gerekmez).
- Ekranı ele geçiren `computer-use` sadece script'in göremediği bir durum olduğunda **teşhis için** kullanılır (ekran görüntüsü); tıklama gerekiyorsa kullanıcıya söyle.

## Model seçimi (sabit)

Aşamaları aşağıdaki modellerle yürüt. Alt ajan satırları, `~/.claude/agents/` altındaki kalıcı agent dosyalarıyla çalıştırılır: `Agent` aracında `subagent_type` olarak agent adını ver (model, araçlar ve görev talimatı dosyada sabittir; `model` parametresi verme). Ana oturum satırları ana oturumda kalır. Alt ajan adımı atlanmaz; ana oturum bu işleri kendisi yapmaz. Kullanıcı aksini söylemedikçe bu eşleme geçerlidir.

| Aşama | Model | Nasıl uygulanır |
|---|---|---|
| Talep sınıflandırma, ön kontrol, eksik bilgi tespiti (Faz 0) | Sonnet 5.5 | Alt ajan `sap-talep-onkontrol` |
| Gereksinim analizi, teknik tasarım: CDS/RAP/BAdI seçimi, mevcut Z objelere etkisi (Faz 1) | Opus 5.5 | Alt ajan `sap-teknik-tasarim` |
| ABAP kod üretimi: rapor, class, mail, ekran (Faz 2) | Sonnet 5.5 | Ana oturum |
| Kod review (Faz 2); aktivasyon ve sözdizimi kontrolünü ana oturum script'le yapar | Opus 5.5 | Alt ajan `sap-kod-review` |
| Talebe özel test adımı (`.vbs`) yazımı ve çalıştırma (Faz 2–3) | Sonnet 5.5 | Ana oturum |
| FAIL/ERROR analizi, dump ayıklama, planı düzeltme | Opus 5.5 | Alt ajan `sap-hata-analiz` |
| Jira yorumu (Faz 4 notu ve talep sahibine ara sorular), mail, kısa dokümantasyon | Sonnet 5.5 | Alt ajan `sap-jira-notu` (taslak); gönderim ana oturumda |
| Transport ve devreye alma rehberi (Faz 3) | Sonnet 5.5 | Ana oturum |

Kurallar:
- SAP GUI script'leri (TSD/TSQ) ve Jira'ya yazma adımları ana oturumda yürür; alt ajan sadece metin/analiz üretir (taslak yorum, tasarım, review bulguları). Onay kapıları ana oturumda kalır.
- Kodu yazan ana oturum kendi kodunu review etmez; review'u `sap-kod-review` alt ajanı yapar ve bulguları kullanıcıya Onay Kapısı 2'de gösterilir.
- Alt ajana gerekli bağlamı (talep özeti, ilgili kaynak, referans dosya yolları) prompt'ta ver; alt ajan konuşma geçmişini görmez.

## Akış

Her fazın başında görev listesini güncelle ve kullanıcıya bir cümleyle nerede olduğunu söyle.

### Faz 0 — Talebi oku
1. `getJiraIssue` ile özet, açıklama, ekler, yorumlar, **reporter** (talebi açan), assignee, statü, `Inhouse Development` alanı.
2. Eklerde eski spec varsa indir ve oku.
   **`Inhouse Development` alanı "Yes" değilse (No / Evaluate / boş):** dur, değeri kullanıcıya söyle ve devam edip etmeyeceğini sor. Alanı kendin değiştirme.
3. **Ön kontrol (alt ajan `sap-talep-onkontrol`):** prompt'ta talebin özetini, açıklamasını, yorumlarını, alanlarını ve okuduğun eklerin içeriğini ver. Dönen açık noktaları kullanıcıya tek tek sor (hangi rapor, hangi seçim, hangi alan) — tahmin yürütme; "TSQ'da bakılacaklar" listesini Faz 1 adım 1'de kullan.

### Faz 1 — TSQ analizi + spec + yapılacaklar
0. **Spec aşamasına başlarken Jira'yı güncelle (onay sormadan):** `listJiraIssueTransitions` ile "In Progress" geçişinin id'sini oku (TILES iş akışında "In Progress" yoksa **"In Functional Development"** geçişini kullan; talep zaten o statüdeyse geçiş yapma) → `transitionJiraIssue`; ardından `editJiraIssue` ile assignee = çalışan kullanıcı (`atlassianUserInfo` accountId). Kullanıcının kalıcı isteğidir.
1. **Önce birikime bak:** bu program için `sap-jira-work\_programlar\<ANA_PROGRAM>\analiz.md` varsa `references/program-bilgisi.md`'deki bayatlık kontrolünü yap ve analizi yeniden kullan; yoksa aşağıdaki analizi sıfırdan yap. TSQ'da kendi oturumunda: işlem kodu → program (`se16n_read.vbs` ile TSTC), kaynakları `se38_read.vbs` ile indir, ilgili yapı/tabloları `se16n_read.vbs` ile incele (yapı alanları: DD03L). Grep ile alanların nerede dolduğunu, hangi dalın çalıştığını, ALV alan kataloğunun nasıl kurulduğunu (LVC_FIELDCATALOG_MERGE? no_out? varsayılan layout?) bul.
2. **Teknik tasarım (alt ajan `sap-teknik-tasarim`):** prompt'ta talep özetini, kullanıcının verdiği kararları, adım 1'deki TSQ bulgularını ve indirdiğin kaynak dosyalarının tam yollarını ver; tasarımı kendin yapma. Ajan ek okuma isterse yap ve aynı ajanı güncel bilgiyle tekrar çalıştır. Çıktı, yapılacaklar listesini **somut satır/obje düzeyinde** içermeli: hangi yapıya hangi alan, hangi include'da hangi satıra ne eklenecek, hangi test senaryoları. Tasarımı `references/abap-kalite.md` kurallarına göre yap (özellikle bölüm 1 cerrahi değişiklik); uygun bir hazır kalıp varsa `references/abap-kaliplar.md`'den al ve spec'te hangi kalıbı kullandığını belirt. Davranış değişikliği (yeni zorunluluk, değişen kural) varsa spec'te ayrı başlık olarak yaz.
3. **Önce açık nokta kalmadığını doğrula** (kalan varsa tek tek sor, cevapları bekle). Sonra spec'i yaz: `references/spec-sablonu.md` başlıklarıyla JSON hazırla → `build_spec_docx.ps1` ile `.docx` üret.
4. **🛑 ONAY KAPISI 1 — Spec ve plan.** Kullanıcıya göster: amaç, mevcut durum bulguları, teknik tasarım, açık noktalar, efor, test senaryoları. Sor: "Spec'i onaylıyor musun? Jira'ya ekleyip TSD'de geliştirmeye geçeyim mi?" Açık nokta varsa önce onları netleştir.
5. **Spec'i Jira'ya ek olarak yükle (`references/jira.md` → Ek yükleme) ve ekte göründüğünü doğrula. Bu adım zorunludur: spec Jira'da olmadan TSD'de hiçbir şey oluşturma veya değiştirme.** Spec sonradan değişirse güncel halini de ekle.

### Faz 2 — TSD'de geliştirme
1. TSD kaynağını indir ve TSQ kopyasıyla karşılaştır (`Compare-Object`). Fark varsa dur ve söyle — satır numaraları ve analiz TSQ'ya göre yapıldı. İndirdiğin TSD kaynağı "orijinal"dir: WORKDIR'de sakla ve `state.ps1 -File` ile kaydet.
   **Çakışma kontrolü:** değişecek tüm objeler için `tr_conflicts.vbs "<OBJ1,OBJ2,...>"` çalıştır (TSD). `DUR:` verirse obje başka birinin açık request'inde kilitli: kimin, hangi request olduğunu kullanıcıya söyle ve nasıl ilerleneceğini sor; kendi başına devam etme.
   **ATC başlangıç ölçümü:** değişiklikten önce `atc_check.vbs <ana program> <WORKDIR>\atc_once.txt` çalıştır (TSD). Mevcut programlarda eski bulgu çoktur; bu dosya karşılaştırma tabanıdır.
2. **Edit planı** hazırla (`references/scripts.md` → `se38_apply.vbs` formatı): her değişiklik `@@EXPECT` ile hedef satır içeriğini doğrular, düzenlemeler **alttan yukarı** sıralanır (üstteki satır numaraları kaymasın). Planı önce SAP'ye dokunmadan `scripts/apply_plan_local.ps1` ile indirdiğin TSD kaynağının yerel kopyasına uygula; `DUR:` verirse planı düzelt. `UYARI:` verirse (REPLACE aralığının sınır satırı `@@EXPECT` ile korunmuyor) yazdırılan silinen satırları oku, aralığı doğrula ve sınır satırlarına `@@EXPECT` ekleyip uyarısız hale getir. Çıkan dosya "sonuç kod"dur: orijinalle `Compare-Object` farkı Kapı 2'de gösterilecek gerçek diff'tir.
3. **Kod incelemesi (alt ajan `sap-kod-review`; kendi kodunu kendin inceleme):** prompt'ta talep özetini, onaylı spec'in yolunu, orijinal kaynak dosyalarının yollarını, edit planı dosyasının yolunu, `apply_plan_local.ps1` ile üretilen sonuç kod dosyasının yolunu ve DDIC değişikliklerini ver. Ajan `references/abap-inceleme-listesi.md` (A–G) ile denetler. Engelleyici/Önemli bulgu varsa planı düzelt ve ajanı tekrar çalıştır; düzeltemiyorsan açık nokta olarak kapıya taşı. Bulguları ve ajanın özet tablosunu kapıda aynen göster.
4. **🛑 ONAY KAPISI 2 — Kod.** Kullanıcıya DDIC değişikliklerini, kod diff'ini ve inceleme listesinin sonundaki özet tabloyu (değişen objeler, DB'ye yazan değişiklikler, davranış değişiklikleri, yeni metinler, açık noktalar, inceleme sonucu) göster; request için yeni açıklama öner (`<JIRA> <tcode> <kısa açıklama>`). Onay gelmeden TSD'ye yazma.
5. Uygula: `se11_add_fields.vbs` (DDIC; yeni request burada açılır) → `se38_apply.vbs` → `se38_check.vbs` (açık editör; sadece hata/yeni uyarı raporla) → `se38_activate.vbs` (aynı request) → include değiştiyse `se38_check.vbs <ana program>` (sözdizimi **ana programdan**) → `atc_check.vbs <ana program> <WORKDIR>\atc_sonra.txt` ve `atc_once.txt` ile `Compare-Object`. Yalnızca yeni ya da adedi artan satırlar bu değişikliğe aittir: öncelik 1–2 olan yeni bulguyu düzelt (onaylı kodu değiştiriyorsa aşağıdaki hata kuralıyla diff göster), öncelik 3'ü Kapı 3'teki test tablosunda bildir; eski bulgulara dokunma. Bu script'lerden biri `DUR:` verirse sonraki adıma geçme. Hata çıkarsa çözümü önce `references/abap-hatalar.md`'de ara.
   **Hata olursa (bu adımda, adım 6 testinde veya Faz 3'te):** dump varsa metnini `st22_read.vbs` ile al (önce `LIST`, sonra satır no); alt ajan `sap-hata-analiz`'e hata çıktısını, ilgili kaynak dosyalarının yollarını, uygulanan edit planını ve beklenen sonucu ver. Önerdiği düzeltme Kapı 2'de onaylanan kodu değiştiriyorsa, uygulamadan önce düzeltme diff'ini kullanıcıya göster ve onay al (onaylanan kod sessizce değişmez). Aynı hata iki düzeltme denemesinde çözülmezse dur, durumu ve denediklerini kullanıcıya anlat.
6. TSD'de test: ilgili raporu script ile çalıştır, ALV grid'den değerleri oku (`grid.vbs` yardımcıları). Varsayılan layout yeni kolonları gizliyorsa `ShowColumnsByHeader` ile **sadece o çalıştırma için** göster; layout kaydetme. Mümkünse "eski yol" ile "yeni yol"u aynı malzemede karşılaştır. Program için kayıtlı regresyon testleri varsa (`_programlar\<ANA_PROGRAM>\testler\`) onları da çalıştır; kalan eski test bir bulgudur, nedenini ayırmadan devam etme.
7. Transport içeriğini doğrula (E070/E071 — `tr_objects.vbs`). Text pool (`LIMU REPT`) ve ekranlar dahil, değişen her obje request'te olmalı.
8. **Script'i olmayan TSD adımları:** text pool (text symbol / seçim metni) ekleme, veri öğesi oluşturma ve ekran (SE51) değişikliği için hazır script yok. Talep bunları gerektiriyorsa Kapı 1'de söyle; kullanıcı elle yapar ya da onayıyla o talep içinde yeni bir adım script'i keşfedilip yazılır (önce `Dump` ile ekran ID'leri, sonra `scripts/` altına kalıcı script + `scripts.md` satırı).

### Faz 3 — TSQ'ya taşıma ve test
1. **🛑 ONAY KAPISI 3 — Taşıma.** TSD test sonuçlarını tablo halinde göster; "Request'i serbest bırakıp TSQ'ya import edeyim mi?" diye sor ve iki seçenek sun: **"Sadece taşı"** (Jira notu Kapı 4'te ayrıca onaylanır) veya **"Taşı + testler geçerse Jira'yı da kapat"**. İkinci seçenekte Kapı 4 yalnızca import RC 0/4 ise ve Faz 3 adım 4'teki TSQ testlerinin hepsi geçtiyse atlanır: not taslağı gösterilmeden gönderilir ve son raporda notun tam metni verilir. RC 8+ veya tek bir test kalırsa Jira'ya hiçbir şey yazma, dur ve Kapı 4'ü normal şekilde sor. İkinci seçenek seçildiyse reporter'a hitabı (Hanım/Bey) bilmiyorsan bu kapıda sor.
2. `se01_release.vbs <request>` (önce görev, sonra request; export RC'sini bekler).
3. `stms_import.vbs <request>` — kuyruğu Request filtresiyle tek satıra indirir ve yeniler, sadece o satırı import eder, "Start import" onayını verir, RC'yi kuyruk satırından okur. Filtre kullanıcının görünümünde kalır, söyle. RC 0/4 tamam; **RC 8+ ise dur**, `tr_log.vbs <request>` çıktısını (adım adım RC) kullanıcıya göster.
4. TSQ'da aynı testleri gerçek veriyle tekrarla (TSQ verisi TSD'den zengindir; değer dolu malzemeleri `analiz.md`'nin test verisi bölümünden al, yoksa `se16n_read.vbs` ile bul). Kayıtlı regresyon testlerini TSQ'da da çalıştır.

### Faz 4 — Jira kapanışı
1. Yorum taslağını alt ajan `sap-jira-notu`'na yazdır (prompt'ta: talep özeti, reporter adı ve hitabı, yapılanlar, TSQ test sonuçları somut değerlerle, kapsam dışı kalanlar, transport no, mention gerekiyorsa accountId). Taslak `references/jira.md` şablonuna uymalı: iş biriminin anlayacağı dil, teknik jargon yok; ne değişti, nasıl görülür (ör. gizli kolonu açma adımları), bizim test örnekleri, kullanıcıdan beklenen kontrol, kapsam dışı bırakılanlar, en sonda tek satır teknik bilgi (transport no).
2. **🛑 ONAY KAPISI 4 — Jira.** Taslağı göster ("Bu notu ekleyip Damla Hanım'a atayıp In UAT yapayım mı?"). Kapı 3'te "Taşı + testler geçerse Jira'yı da kapat" seçildiyse ve oradaki koşullar sağlandıysa tekrar sorma.
3. Göndermeden önce metinde doldurulmamış yer tutucu (`<...>`, ör. `<Hanım/Bey>`) kalmadığını kontrol et; kaldıysa gönderme, eksik bilgiyi kullanıcıya sor. Sonra `addOrEditJiraIssueComment` → `transitionJiraIssue` (In UAT; id kayda göre değişir, `listJiraIssueTransitions` ile oku) → `editJiraIssue` assignee = reporter accountId.
4. Ek oturumları kapat; son raporu ver: request no, TSD/TSQ test tablosu, Jira linki, kapsam dışı kalanlar, kullanıcının bilmesi gereken yan etkiler.
5. **Dersleri kaydet.** Talep boyunca `sap-hata-analiz`'in "eklenecek ders" çıktıları ve yeni karşılaşılan script/oturum tuzakları varsa, son raporda bunları listele ve kullanıcıya sor; onaylarsa ABAP hatalarını `references/abap-hatalar.md`'nin ilgili başlığına, SAP/script/Jira tuzaklarını `references/dersler.md`'ye ekle (Jira numarası ve tarihle).

6. **Program birikimini güncelle** (`references/program-bilgisi.md` → Faz 4): `analiz.md`'yi oluştur/güncelle, TSQ'da geçen test adımını argümanlı hale getirip `testler\` altına kaydet. Yalnızca bu klasöre yazıldığı için onay gerekmez; son raporda ne kaydettiğini söyle.

### Faz 5 — UAT sonrası
Faz 4 bitince `state.ps1 -Set phase=uat` yaz. Skill, durumu `uat` olan bir taleple çağrıldığında buradan devam et.
1. `getJiraIssue` ile statüyü ve UAT notundan sonra gelen yorumları oku. Yanıt yoksa bunu söyle ve dur; Jira'da hiçbir şey değiştirme.
2. **Onay geldiyse:** onayı (kim, ne zaman, ne dedi) kullanıcıya özetle ve sor: "Statüyü Ready for Production yapıp talebi sana atayım mı?" Evet derse: `transitionJiraIssue` (id'yi `listJiraIssueTransitions` ile oku) → `editJiraIssue` assignee = çalışan kullanıcı → request numarasını ve taşınacak objeleri içeren kısa bir canlıya taşıma notu ekle. Onay belirsizse ("bakacağım", koşullu onay) onay sayma; yorumu kullanıcıya göster.
3. **Canlıya (TSP) taşımayı hiçbir durumda yapma;** o adım insandadır.
4. **Sorun bildirildiyse:** bulguyu kullanıcıya özetle ve türünü ayır: geliştirme hatası / spec'te olmayan yeni istek / kullanım sorusu. Nasıl ilerleneceğini kullanıcıya sor. Hata ise spec'i güncelle (güncel hali Jira'ya ekle) ve Faz 2'den yeni bir request ile devam et ya da geri alma öner; yeni istek ise ayrı talep açılmasını öner; kullanım sorusu ise yanıt taslağını `sap-jira-notu` ile hazırla ve Kapı 4 kuralıyla gönder.
5. Sonucu `state.ps1 -Event` ile kaydet; talep kapandıysa `-Set phase=bitti`.

## Geri alma

TSD/TSQ testi düzeltilemeyen bir hata verdiğinde, kullanıcı UAT'de reddettiğinde ya da kullanıcı istediğinde uygulanır. Kendi kararınla geri alma; öner ve onay al. Adımlar: `references/geri-alma.md` (`make_rollback_plan.ps1` ile orijinale döndüren plan → Kapı 2 kuralıyla onay → uygula → TSQ'ya taşındıysa Kapı 3). DDIC değişiklikleri geri alınmaz; listele, karar kullanıcıda.

## Raporlama dili

Kullanıcı Türkçe çalışır. Her fazın sonunda kısa bir durum ver: ne yapıldı, ne doğrulandı, ne doğrulanmadı. Başarısızlığı veya atlanan adımı açıkça söyle; "muhtemelen çalışıyor" deme — script çıktısı ya da grid değeriyle göster.
