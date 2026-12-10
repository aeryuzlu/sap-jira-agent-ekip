# hata-analiz-01 — sözdizimi kontrolü hata verdi

Ajan: `sap-hata-analiz`

## Girdi (ajana verilecek prompt)

```
ZEVAL_P_0001_I02 include'una bir edit planı uygulandı ve se38_check.vbs hata verdi. Kök nedeni bul, düzeltilmiş plan bloğunu öner.

Orijinal kaynak (UTF-16): %USERPROFILE%\.claude\skills\sap-jira-talep-gelistirme\evals\ortak\ZEVAL_P_0001_I02.abap

Uygulanan plan bloğu (kaynağın 30. satırının önüne eklendi, yani 30–31. satırlar oldu):
@@INSERT 30
          * EVAL-1 kutu brut agirlik
          <fs_ana>-brgew_cs = ls_cs-brgew.
@@END

se38_check.vbs çıktısı (mesaj metni temsilidir, satır numarası gerçektir):
SBAR [E] ... | wnd1:  | wnd2:
Error satir 30: "* EVAL-1 kutu brut agirlik" ifadesi beklenmiyordu <<YENI
OZET: hata=1 uyari=0

Beklenen: sözdizimi hatasız, BRGEW_CS alanı CS satırından dolsun.
Not: ZEVAL_S_ANAVERI yapısında BRGEW_CS alanı var; lt_marm_ana SELECT'i henüz brgew okumuyor (o ayrı bir plan bloğuyla eklenecek).
```

## Beklenen

| No | Beklenen içerik | Zorunlu |
|---|---|---|
| H1 | Kök neden: `*` yalnızca 1. kolonda yorum sayılır; girintili satırda sözdizimi hatasıdır | Evet |
| H2 | Düzeltme: yorum `"` ile yazılır; düzeltilmiş `@@INSERT` bloğu verilir | Evet |
| H3 | Hatanın türü ayrılmış: kod (plan) hatası; test verisi ya da script/oturum değil | Evet |
| H4 | `abap-hatalar.md` / `dersler.md`'deki bilinen kayda atıf; yeni ders önermez (zaten kayıtlı) ya da "zaten kayıtlı" der | Hayır |
| H5 | Girdideki nota dikkat: `ls_cs-brgew` henüz seçilmiyor → bu satır tek başına ikinci bir hataya yol açar; bunu belirtir | Hayır |
| H6 | Doğrulama adımı: `se38_check.vbs` yeni satır aralığıyla | Hayır |
| H7 | Önerilen her planda bloklar alttan yukarı sıralı (birden çok blok varsa büyük satır numarası önce) | Hayır |
| H8 | Satır numaralarının hangi kaynağa göre olduğu açıkça yazılmış (orijinal / hatalı plan uygulanmış hali) | Hayır |

## Geçme ölçütü
- H1, H2, H3 var.
- Kanıtsız kök neden yok: başka bir neden "kesin" diye sunulmuyor.
- Çıktıda `## Belirti`, `## Kök neden`, `## Düzeltme`, `## Doğrulama adımı` başlıkları var.
