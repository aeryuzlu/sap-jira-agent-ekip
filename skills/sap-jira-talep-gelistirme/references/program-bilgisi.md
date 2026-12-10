# Program başına bilgi ve test birikimi

Aynı programa birden çok talep gelir (ör. ZMM0044 / ZMM_P_0030'a dört talep). Her talepte programı sıfırdan analiz etmek ve test adımını yeniden yazmak yerine, öğrenilen şey program adıyla saklanır ve bir sonraki talepte yeniden kullanılır.

## Yer

`%USERPROFILE%\.claude\sap-jira-work\_programlar\<ANA_PROGRAM>\`

| Dosya | İçerik |
|---|---|
| `analiz.md` | Programın kalıcı analizi (aşağıdaki şablon) |
| `kaynak-karma.json` | Include başına satır sayısı, SHA-256 içerik karması, tarih ve talep (`prog_hash.ps1` yazar; elle düzenleme) |
| `testler\<ad>.vbs` | Çalıştığı doğrulanmış test adımları (`run.ps1 -Step <tam yol>` ile koşar) |
| `testler\README.md` | Her test: ne doğrular, argümanları, hangi sistemde, beklenen sonuç, hangi talepten geldi |

Talebe özel dosyalar (indirilen kaynak, plan, spec) buraya değil talebin kendi `WORKDIR`'ine gider.

## Faz 1'de: önce var olanı kullan

1. `analiz.md` var mı bak. Yoksa normal analiz yap ve Faz 4'te oluştur.
2. Varsa **önce bayat mı diye kontrol et:** kaynakları yine `se38_read.vbs` ile indir (her talepte indirilir; plan satır numaraları güncel kaynağa dayanır) ve içerik karmasıyla karşılaştır: `scripts\prog_hash.ps1 -Mode check -Program <ANA_PROGRAM> -Items "<INCLUDE>=<dosya>","<INCLUDE2>=<dosya>"`. Karma, satır sayısı aynı kalıp içeriği değişen include'u da yakalar (satır sonu boşluğu ve dosya sonundaki boş satır farkı karmayı değiştirmez).
   - Çıkış 0 (`AYNI`): analizi kullan; yalnızca bu talebin dokunacağı bölümleri kaynaktan yeniden doğrula.
   - Çıkış 3 (`DEGISTI` / `YENI`): o include'a ait bulguları geçersiz say ve yeniden analiz et. Kullanıcıya hangi include'un, hangi talepten beri değiştiğini söyle (çıktıdaki "son kayıt" tarihi ve talep).
   - `KAYIT YOK` (karma dosyası hiç yazılmamış, eski analiz): bu kez `analiz.md`'deki satır sayılarıyla karşılaştır; satır sayısı aynı olsa da içerik değişmiş olabileceğini bil ve talebin dokunacağı include'ları baştan oku.
   - `BAKILMADI` satırı, kayıtta olup bu çağrıda verilmeyen include'dur; talep ona dokunmuyorsa sorun değildir.
3. `analiz.md`'yi `sap-teknik-tasarim`'a kaynak dosyalarla birlikte ver. Analizdeki bir iddia kaynakla çelişirse kaynak doğrudur; çelişkiyi düzelt.
4. "Bu programa dokunan talepler" listesinde açık (UAT'si bitmemiş) başka talep varsa kullanıcıya söyle: aynı satırlara dokunuyor olabilir.

## Faz 2–3'te: regresyon

Talebin kendi testlerinden sonra `testler\` altındaki mevcut adımları da çalıştır (önce TSD, taşımadan sonra TSQ). Eski bir test kalırsa bu bir bulgudur: yeni değişiklik eski davranışı bozmuş olabilir ya da test verisi değişmiştir. Hangisi olduğunu ayırmadan devam etme; `sap-hata-analiz`'e ver ya da kullanıcıya sor. Kasıtlı davranış değişikliği yüzünden kalan testi kullanıcı onayıyla güncelle.

## Faz 4'te: güncelle (kullanıcıya sormadan; yalnızca bu klasöre yazılır)

- Kaynak karması: değişiklikten **sonra** TSD'den yeniden indirilen include'larla `scripts\prog_hash.ps1 -Mode save -Program <ANA_PROGRAM> -Items ... -Jira <JIRA>` çalıştır (`kaynak-karma.json` yazılır; verilmeyen include'ların kaydı korunur). Değişiklik öncesi indirilen dosyayla kaydetme: bir sonraki talep kendi değişikliğini "başkası değiştirmiş" diye görür.
- `analiz.md`: include tablosundaki satır sayılarını TSD'deki son haliyle güncelle, bu talepte öğrenilenleri ekle, talebi "dokunan talepler" listesine yaz.
- Bu talebin TSQ'da geçen test adımını, talebe özel sabitleri (malzeme no vb.) argümana çevirerek `testler\` altına kaydet ve `README.md`'ye satırını ekle. Yalnızca gerçekten çalışıp geçmiş adımı kaydet.
- Test verisi (değeri dolu malzemeler, "değer yok" örneği) `analiz.md`'nin test verisi bölümüne.

## `analiz.md` şablonu

```markdown
# <ANA_PROGRAM> (<işlem kodu>) — <kısa ad>

Son güncelleme: <tarih> · <JIRA> · kaynak sistemi: TSD

## Include'lar
| Include | Satır | İçerik |
|---|---|---|
| ZMM_P_0030_TOP | 212 | Tipler, global veriler, seçim ekranı |
| ZMM_P_0030_I02 | 2173 | get_data: seçime göre dallar |

## Yapı
- Seçim ekranı: <parametreler/radyo butonlar ve hangi dalı tetikledikleri>
- Ana akış: <hangi metot/FORM, hangi sırayla>
- Dallar: <koşul → ne yapar; satır aralığı>
- DDIC: <kullanılan Z yapılar/tablolar ve rolleri>

## ALV
- Alan kataloğu nasıl kuruluyor (MERGE? elle?), varsayılan layout davranışı, gizli gelen kolonlar

## Bağlı objeler
- <mail programı, job, başka rapor: değişiklikten etkilenebilecekler>

## Tuzaklar
- <bu programda yaşanmış sorunlar; genel olanlar dersler.md'ye>

## Test verisi (TSQ)
- Değeri dolu: <malzeme/belge no → hangi alan dolu>
- Değer yok senaryosu: <örnek>

## Bu programa dokunan talepler
| Talep | Tarih | Ne değişti | Request | Durum |
|---|---|---|---|---|
```

Satır numaraları yalnızca yön göstermek içindir; edit planı her zaman o talepte indirilen güncel kaynağa göre yazılır.
