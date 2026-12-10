# Jira (tiles4) bilgileri

- **cloudId:** `1a4f8322-8fa4-4dd4-99c0-1f0811cf2144`
- **Projeler:**
  - `TILES` (Tiles Group Software Space): asıl kayıtlar.
  - `GEN`: Eski kopyalar. Aynı talebin GEN karşılığı olabilir; işlem TILES kaydında yapılır.
- **Alanlar:**

  | Alan | ID | Değerler |
  |---|---|---|
  | Inhouse Development | `customfield_10203` | Evaluate 10532 / Yes 10533 / No 10534 |
  | Main Module | `customfield_10210` | – |
  | Company Code | `customfield_10214` | – |

- **Geçişler (TILES iş akışı):**

  | ID | Geçiş |
  |---|---|
  | 2 | Open |
  | 3 | In Functional Development |
  | 4 | In Technical Development |
  | **5** | **In UAT** |
  | 6 | Cancel |
  | 7 | On Hold |
  | 8 | Ready for Production |
  | 9 | Close |
  | 17 | Effort Estimation |
  | 18 | Effort Approval |
  | 19 | Rejected |

  **Id'ler kayda göre değişir** (TILES-1414'te In UAT = 4). Kullanmadan önce `executeRead` → `listJiraIssueTransitions` ile doğrula.
- **Ek yükleme (spec .docx):** İki aşamalıdır.
  1. `uploadAttachmentToJiraIssue` çağrısı `filePath` ile yapılır ve bir curl komutu döner. Komutu `--ssl-revoke-best-effort` ekleyerek çalıştır.
  2. Aynı aracı bu kez dönen `fileId` ile tekrar çağır.

## Kapanış sırası (Onay Kapısı 4'ten sonra)
1. `addOrEditJiraIssueComment`: kullanıcı notu.
2. `transitionJiraIssue`: `listJiraIssueTransitions`'tan okunan In UAT id'si.
3. `editJiraIssue`: `fields: {"assignee": {"accountId": "<reporter.accountId>"}}`.

## Kullanıcı notu şablonu

Okuyan kişi iş biriminden biri olacak; ABAP, DDIC, include gibi terimler kullanma. Hitap reporter'ın adıyla yapılır (ör. "Merhaba Damla Hanım,").

```markdown
Merhaba <Ad> Hanım/Bey,

Talebiniz geliştirildi ve test sistemine (TSQ) alındı. Kullanıcı kabul testi (UAT) için size atıyoruz.

**Ne değişti?**
<İşlem kodu – rapor adı> raporunda **"<seçim/ekran>"** <ne eklendi/değişti>:
- <madde>
- <madde>

<Değerlerin nasıl hesaplandığı, sade dille. Hangi durumda boş/0 gelir.>

**Nasıl görürsünüz?**
<Gerekirse adım adım: ör. gizli kolonları Düzen seç → Düzeni değiştir ile açma>

**Bizim yaptığımız test (TSQ)**
- <malzeme/belge aralığı> → <sonuç, 1 somut örnek değer>
- <negatif senaryo> → <sonuç, hata oluşmadı>

**Sizden ricamız**
Kendi kullandığınız <malzeme/belge> ile TSQ'da <işlem kodu> → <seçim> çalıştırıp kontrol etmeniz. Sorun yoksa onayınızı bu kayda yazmanız yeterli.

Not: <Kapsam dışı bırakılan şey (ör. günlük mail)> bu geliştirme kapsamında **eklenmedi**. İhtiyaç olursa ayrıca ele alınabilir.

Teknik bilgi: Transport <TSDK...> (TSD → TSQ, <tarih>).
```
