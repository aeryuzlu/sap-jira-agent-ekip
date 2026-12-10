# Obje türleri: neyi okuyabiliyoruz, neyi yazabiliyoruz

Her tür için üç ayrı seviye izlenir; bir dosyanın var olması çalışan yetenek demek değildir.

- **K** = kural/script yazıldı
- **O** = salt okuma ya da yerel deneme geçti (tarih ve sistemle)
- **U** = gerçek talepte uçtan uca doğrulandı

Bir talep bu tabloda **yazma** sütunu boş olan bir obje türüne dokunuyorsa: Faz 1'de kullanıcıya söyle, o adımı kullanıcının SAP GUI'de elle yapacağı şekilde spec'e yaz (ya da önce salt okuma yoklamasıyla script'i geliştir ve kullanıcıya onaylat). Denenmemiş bir yazma yolunu TSD'de ilk kez sessizce deneme.

| Obje türü | Okuma | Yazma | Not |
|---|---|---|---|
| Rapor / include (REPS) | `se38_read.vbs` — K, O, U | `se38_apply.vbs` + `se38_check` + `se38_activate` — K, O (sahte editör), U (TILES-819 vb.) | Ana yol. |
| Yapı / tablo alanı | `se16n_read`: `DD03L \| TABNAME=<YAPI> \| POSITION,FIELDNAME,ROLLNAME,DATATYPE,LENG,DECIMALS,REFTABLE,REFFIELD` — K, O, U | `se11_add_fields.vbs` (yalnızca alan ekleme) — K, U | Alan silme/değiştirme yok. |
| Veri öğesi (DTEL) | `se16n_read`: `DD04L \| ROLLNAME=<AD> \| ROLLNAME,DOMNAME,DATATYPE,LENG,DECIMALS,REFKIND` ve `DD04T \| ROLLNAME=<AD>;DDLANGUAGE=T \| ROLLNAME,DDTEXT,REPTEXT,SCRTEXT_S,SCRTEXT_M,SCRTEXT_L` — K, O (TSQ, 2026-11-14, `BRGEW`) | **yok** | Yeni veri öğesi gerekiyorsa kullanıcı SE11'de açar; ad, domain/tip ve dört başlık metni spec'e yazılır. Mümkünse standart veri öğesi + alan kataloğunda başlık tercih edilir. |
| Sınıf metodu (CLAS, metot gövdesi) | Metot listesi: `se16n_read`: `TMDIR \| CLASSNAME=<SINIF> \| CLASSNAME,METHODINDX,METHODNAME` — K, O (TSQ, 2026-11-14, `ZCL_MM_HUMANIST`). Include adı: `cm_include.ps1 -Class <SINIF> -Index <METHODINDX>` — K, O (yerel). Gövde: `se38_read.vbs <include>` — K, O (TSQ, 2026-11-15: `ZCL_MM_HUMANIST` metot 1 `FIND_APPROVER` 190 satır, metot 5 `SAT_APPROVE_PROCESS` 159 satır; ikisi de `METHOD … ENDMETHOD.` ile başlayıp bitiyor) | **yok** | SE38 bu include'u Class Builder editöründe açar (`SAPLSEO_CLEDITOR` 0200; editör `usr/subEDITORSUBSCREEN:SAPLEDITOR_START:8430/cntlEDITOR/shellcont/shell`). `se38_read.vbs` bu Id'yi ikinci olarak dener ve çıktıda metot adını ve durumu (`active`) yazar. Normal include okuması bu değişiklikten sonra da çalışıyor (`ZMM_P_0030_I02`, 2198 satır); var olmayan include `DUR:` ile çıkış 3 veriyor ve dosya yazmıyor. `se38_apply`/`se38_check`/`se38_activate` Class Builder ekranında **çalışmaz** (Id'ler farklı); metot değişikliği şimdilik kullanıcıya elle uygulatılır, edit planı yine yerelde `apply_plan_local.ps1` ile doğrulanıp diff olarak verilir. |
| Sınıf tanımı (public/protected/private bölüm, yerel sınıflar) | Include adı: `cm_include.ps1 -Class <SINIF> -Part CU\|CO\|CI\|CCDEF\|CCIMP\|CCMAC` — K, O (yerel). `se38_read.vbs` ile okuma — K, O (TSQ, 2026-11-15: `ZCL_MM_HUMANIST` public bölüm `CU`, 74 satır, `class … definition` ile başlıyor; durum alanı bu ekranda boş gelir). `CO`, `CI`, `CCDEF`, `CCIMP`, `CCMAC` denenmedi | **yok** | Yeni metot/öznitelik eklemek SE24 işidir; elle. |
| Metin havuzu (text pool: seçim metinleri, metin sembolleri, başlık) | **yok** | **yok** | Şeffaf tabloda değildir (SE16N ile okunmaz). Okuma için SE38 → "Text elements" ekranının yoklanması gerekir. Yeni seçim alanı/metin sembolü eklenen talepte metinler spec'e tablo olarak yazılır ve kullanıcı SE38'de girer; aktivasyon sonrası `se38_check` uyarılarında eksik metin görünür. |
| Ekran (dynpro, SE51) | Başlık bilgisi: `se16n_read`: `D020S \| PROG=<PROGRAM> \| PROG,DNUM,TYPE` — K; denenmedi. Akış mantığı ve ekran alanları: **yok** | **yok** | Ekran değişikliği gerektiren talep "inhouse ama elle" olarak sınıflandırılır. |
| MDG kuralı / BRF+ | BAdI uygulaması ABAP ise rapor/sınıf yoluyla okunur. BRF+ uygulaması, karar tablosu, UI yapılandırması: **yok** | **yok** | Ayrıntı ve okuma sırası: `mdg.md`; envanter `_programlar\_MDG\envanter.md` (K, O: TSQ, 2026-11-16, tablo/BAdI/sınıf/CR tipi okumaları; kural metodu gövdesi okunmadı). BRF+ içeriği GUI scripting ile güvenilir okunmaz; kullanıcıdan ekran görüntüsü/dışa aktarım istenir. |

## Yeni bir tür eklerken

1. Önce **salt okuma yoklaması** yaz (ekranı aç, `Dump` ile ağacı dök, hiçbir alanı değiştirme, sonunda `/n` ile çık) ve TSQ'da çalıştır. Editör/alan Id'lerini yoklamadan al; tahmin etme.
2. Okuma script'ini yaz, TSQ'da bilinen bir objeyle dene, sonucu bu tabloya **O** olarak tarih ve obje adıyla yaz.
3. Yazma script'i yalnızca gerçek bir talep gerektirdiğinde, Kapı 2 onayıyla ve TSD'de yazılır; önce sahte nesneyle ya da kaydetmeden denenir. `gate_hook.ps1`'in denetlediği script listesine eklenmeden kullanılmaz.
4. `scripts.md` envanterine ve `evals` altına (gerekiyorsa) ekle.
