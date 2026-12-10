# Başka bir hesapta / makinede kurulum

Paket yalnızca ajan dosyalarını taşır: skill ve alt ajanlar. Aşağıdakiler pakette **yoktur** ya da hesaba bağlıdır; her hesapta bir kez elle kurulur. Bu klasördeki dosyalar o kurulum için kopyalardır, kendiliğinden etkinleşmez.

## 1. Dosyaları kopyala

Paketteki `agents\sap-*.md` dosyalarını `%USERPROFILE%\.claude\agents\` altına, `skills\sap-jira-talep-gelistirme\` klasörünü `%USERPROFILE%\.claude\skills\` altına kopyala. `~/.claude` içinde başka ayarlar varsa onları ezme; yalnızca bu dosyaları ekle. `sap-jira-work\` klasörü ilk talepte `state.ps1` tarafından kendiliğinden oluşturulur.

Yeni sürüm geldiğinde aynı klasörleri üzerine kopyala.

## 2. Onay kapısı hook'u (`settings.json`)

`hook-ornegi.json` içindeki `hooks.PreToolUse` girdisini `~/.claude/settings.json` dosyasına ekle (dosyada başka ayar varsa onları koru; `hooks` anahtarı varsa `PreToolUse` dizisine ekle). Örnekteki `<KULLANICI_KLASORU>` yerine o makinedeki kullanıcı klasörünün tam yolunu yaz; hook komutu ortam değişkeni genişletmez.

Kontrol: Kapı kaydı olmayan bir `-Key` ile `se38_apply` içeren bir komut çalıştırılmadan reddedilmeli. Hook kurulmazsa yazan adımlar onay kaydı denetlenmeden çalışır; skill'deki kapılar yine geçerlidir ama unutmaya karşı ikinci kontrol olmaz.

Gereken: PowerShell 7 (`pwsh`) yolda olmalı.

## 3. Haftalık sınıflandırma görevi

`it-operation-haftalik-siniflandirma.SKILL.md` dosyasını `~/.claude/scheduled-tasks/it-operation-haftalik-siniflandirma/SKILL.md` olarak kopyala ve görevi uygulamanın zamanlanmış görevler bölümünden oluştur (pazartesi 08:30). Görev salt okumadır; Jira bağlantısı o hesapta kurulu olmalı. İlk çalıştırmadan sonra `sap-jira-work\_haftalik\` altında rapor oluştuğunu doğrula.

## 4. Hesaba ve makineye bağlı olanlar

- Atlassian (Jira) bağlantısı: o hesapta ayrıca yetkilendirilir.
- SAP GUI ve SAP GUI Scripting: makinede kurulu ve açık olmalı; TSD/TSQ bağlantıları SAP Logon'da tanımlı olmalı.
- `.agents` altındaki eski skill kopyası (varsa) bu paketten beslenmez; kullanılan sürüm `~/.claude` altındakidir.

## 5. Çalıştığını doğrula

1. Yeni bir oturumda `/sap-jira-talep-gelistirme` skill'i ve beş `sap-*` alt ajan listede görünmeli.
2. `evals\README.md` adımlarıyla bir alt ajan testi (ör. `onkontrol-02`) çalıştır; çıktıda `## Cevaba göre sonra sorulacaklar` başlığı varsa güncel ajan tanımı yüklenmiştir.
