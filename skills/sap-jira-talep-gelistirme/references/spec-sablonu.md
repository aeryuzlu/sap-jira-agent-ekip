# Spec şablonu (build_spec_docx.ps1 JSON'u)

Spec, Onay Kapısı 1'de kullanıcının karar vermesini sağlar. Bulgular **gözlenmiş** olmalı: program adı, satır, yapı, alan, örnek veri. Tahminleri "Açık noktalar" bölümüne yaz.

## Bölümler
1. **Meta tablosu**

   | Alan | Değer |
   |---|---|
   | Jira | Talep numarası |
   | Modül | – |
   | İşlem kodu / Program | – |
   | Doküman tipi | Fonksiyonel + teknik spec (Inhouse Development) |
   | Hazırlayan | `<kullanıcı> – Claude ile hazırlandı` |
   | Tarih | – |
   | Analiz sistemi | TSQ |
   | Tahmini efor | geliştirme + test, gün cinsinden |
   | Durum | Taslak – onay bekliyor |

2. **Amaç:** Talebin 2–3 cümlelik özeti ve iş değeri.
3. **Mevcut durum (TSQ analizi):** Madde madde. Hangi program/include/metot, alanın bugün nerede dolduğu, hangi dalda eksik olduğu, ALV alan kataloğu ve layout davranışı, ilgili yapılar ve veri öğeleri.
4. **Fonksiyonel gereksinimler:** Tablo (No | Gereksinim). FS-01, FS-02…
5. **Teknik tasarım:** Madde madde değişiklikler. DDIC, kod (satır yeri), transport kapsamı. Kısa kod parçası `c` bölümüne.
6. **Test senaryoları:** Tablo (No | Senaryo | Beklenen). Pozitif, negatif ("değer yok"), karşılaştırmalı ("eski yol = yeni yol") ve varsa mail/arka plan testi.
7. **Açık noktalar:** İş biriminin karar vermesi gerekenler, varsayımlar, aynı objelere dokunan diğer talepler.

## JSON iskeleti
```json
{
  "key": "TILES-819",
  "title": "ZMM0044 Ortak Rapora kutu/palet brüt-net ağırlık",
  "meta": [["Jira","TILES-819"],["Modül","MM"],["İşlem kodu / Program","ZMM0044 / ZMM_P_0030"],
           ["Doküman tipi","Fonksiyonel + teknik spec (Inhouse Development)"],
           ["Hazırlayan","Ali Eryüzlü – Claude ile hazırlandı"],["Tarih","03.11.2026"],
           ["Analiz sistemi","TSQ"],["Tahmini efor (inhouse)","1 gün (geliştirme 0,5 + test 0,5)"],
           ["Durum","Taslak – onay bekliyor"]],
  "sections": [
    {"type":"h","text":"1. Amaç"},
    {"type":"p","text":"..."},
    {"type":"h","text":"2. Mevcut durum (TSQ analizi)"},
    {"type":"b","items":["...","..."]},
    {"type":"h","text":"3. Fonksiyonel gereksinimler"},
    {"type":"t","header":["No","Gereksinim"],"rows":[["FS-01","..."]]},
    {"type":"h","text":"4. Teknik tasarım"},
    {"type":"b","items":["..."]},
    {"type":"c","text":"WHEN 'CS'. ...\nWHEN 'PAL'. ..."},
    {"type":"h","text":"5. Test senaryoları"},
    {"type":"t","header":["No","Senaryo","Beklenen"],"rows":[["T-01","...","..."]]},
    {"type":"h","text":"6. Açık noktalar"},
    {"type":"b","items":["..."]}
  ]
}
```
Çalıştırma:
```powershell
& "$env:USERPROFILE\.claude\skills\sap-jira-talep-gelistirme\scripts\build_spec_docx.ps1" -Json "$env:TEMP\TILES-819.json" -OutFile "$env:TEMP\TILES-819 Spec.docx"
```
