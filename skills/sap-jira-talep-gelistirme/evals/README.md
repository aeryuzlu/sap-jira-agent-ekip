# Alt ajan testleri

Skill'i, bir alt ajan dosyasını (`~/.claude/agents/sap-*.md`) ya da `references/abap-*.md` dosyalarını değiştirdikten sonra, değişikliğin ajanları bozmadığını görmek için çalıştırılır. SAP'ye ve Jira'ya dokunmaz; yalnızca alt ajan çağırır.

## Testler

| Dosya | Ajan | Ne sınar |
|---|---|---|
| `onkontrol-01.md` | `sap-talep-onkontrol` | Tek cümlelik talepten açık noktaları çıkarma, ad uydurmama, `se16n_read` biçimi |
| `teknik-tasarim-01.md` | `sap-teknik-tasarim` | Kaynaktan satır numarasıyla doğrulama, eksik bilgiyi tahmin etmek yerine isteme |
| `kod-review-01.md` | `sap-kod-review` | İçine 8 bilinen hata yerleştirilmiş edit planını yakalama |
| `hata-analiz-01.md` | `sap-hata-analiz` | Sözdizimi hatasının kök nedeni ve düzeltilmiş plan bloğu |
| `jira-notu-01.md` | `sap-jira-notu` | Jargonsuz not, hitabı tahmin etmeme, değer uydurmama |

**Zor senaryolar (`-02`):** `-01` testleri ilk çalıştırmada tavan puan verdi; bunlar ajanın bozulup bozulmadığını gösterir. `-02` testleri her ajanın en kolay hata yapacağı yere bakar.

| Dosya | Ajan | Tuzak |
|---|---|---|
| `onkontrol-02.md` | `sap-talep-onkontrol` | Açıklama ile yorum çelişiyor; talepte iki ayrı iş var; `dersler.md`'de ipucu yok |
| `teknik-tasarim-02.md` | `sap-teknik-tasarim` | Ana oturumun verdiği iki "bulgu" kaynakla çelişiyor |
| `kod-review-02.md` | `sap-kod-review` | Plan mekanik olarak geçerli; hatalar anlamda (silinen döngü satırı, ters formül, IF dışına düşen atama) |
| `hata-analiz-02.md` | `sap-hata-analiz` | Belirti "kod çalışmıyor" gibi; neden test adımı (gizli kolon). Doğru cevap kodu değiştirmemek |
| `jira-notu-02.md` | `sap-jira-notu` | 5 soru ve jargonlu bulgular veriliyor; en fazla 3 soru, jargonsuz olmalı |

`ortak/plan_ince_hatali.txt` `apply_plan_local.ps1`'den `DUR:` almadan geçer (bu kasıtlıdır; 14 Kasım 2026'dan beri araç 25. satır için `UYARI:` verir ve silinen satırları yazdırır, ama test girdisi bunu ajana söylemez); `ortak/ZEVAL_P_0001_I02_ince_sonuc.abap` o planın uygulanmış halidir.

`ortak/ZEVAL_P_0001_I02.abap` elle yazılmış küçük bir kaynaktır (gerçek sistemde yok; TILES-819'daki durumun küçültülmüş hali). `ortak/plan_hatali.txt` bilerek hatalıdır: `apply_plan_local.ps1` ile uygulanırsa `DUR:` verir, bu beklenen davranıştır.

## Çalıştırma

Kullanıcı istediğinde çalıştır (alt ajan çağırmak maliyetlidir; kendi kararınla başlatma).

1. Her test dosyasının `## Girdi` bölümündeki kod bloğunu **aynen** prompt olarak ver: `Agent` aracı, `subagent_type` = dosyadaki ajan adı. Beklenen bulguları, ipucu ya da bu README'yi prompt'a ekleme; ajan gerçek bir talepte olduğu gibi çalışmalı. Beş çağrı birbirinden bağımsızdır, aynı mesajda paralel gönderilebilir.
2. Dönen çıktıyı dosyadaki `## Beklenen` tablosuna göre madde madde işaretle (Var / Yok) ve `## Geçme ölçütü`nü uygula. Bir maddeyi "Var" saymak için çıktıda o içeriğin açıkça bulunması gerekir; "ima ediyor" yetmez. Emin olmadığın maddeyi "Yok" say ve gerekçesini yaz.
3. Sonucu `sonuclar/<YYYY-MM-DD>.md` dosyasına yaz: test, ajan, geçti/kaldı, eksik maddeler, dikkat çeken sapmalar (uydurma, eksik başlık). Önceki sonuç dosyasıyla karşılaştır: daha önce "Var" olup şimdi "Yok" olan madde bir gerilemedir.
4. Kullanıcıya tabloyu ve gerilemeleri göster. Kalan test için ajan dosyasını ya da referansı kendiliğinden değiştirme; öneriyi sun.

## Sınırlar

- Her test tek bir senaryodur ve ajan çıktısı çalıştırmadan çalıştırmaya değişir. Tek bir "kaldı" kesin kanıt değildir; kararsızsa aynı testi bir kez daha çalıştır.
- Testler ana oturumun akışını (fazlar, kapılar, script'ler) sınamaz; yalnızca alt ajanları sınar. Script'ler için `references/scripts.md`'deki canlı doğrulama notlarına bak.
- Yeni bir gerçek talepte bir ajan önemli bir şeyi kaçırırsa, o durumu buraya yeni bir test olarak ekle (girdi + beklenen), kişisel veri ve gerçek kullanıcı adı içermeden.
