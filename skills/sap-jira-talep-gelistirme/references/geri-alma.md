# Geri alma

Ne zaman: TSD/TSQ testi düzeltilemeyen bir hata verdiğinde, kullanıcı UAT'de reddettiğinde ya da kullanıcı istediğinde. Kendi kararınla geri alma; öner ve onay al.

1. Değişen her program/include için TSD'deki güncel kaynağı `se38_read.vbs` ile indir.
2. `make_rollback_plan.ps1 -Current <güncel> -Original <WORKDIR'deki orijinal> -OutFile <plan>` ile geri alma planını üret. Script planın orijinali birebir verdiğini kendisi doğrular; `DUR:` verirse plan yoktur, kullanıcıya söyle. "FARK YOK" derse o obje zaten orijinal halindedir.
3. **Onay (Kapı 2 ile aynı kural):** geri alma diff'ini göster, hangi request'e yazılacağını söyle. Request henüz serbest bırakılmadıysa aynı request; serbest bırakıldıysa yeni request (`<JIRA> <tcode> geri alma`).
4. Uygula: `se38_apply.vbs` → `se38_check.vbs` → `se38_activate.vbs` → ana program kontrolü. Script "değişiklik son satıra kadar uzanıyor" uyarısı verdiyse, uyguladıktan sonra kaynağı tekrar indirip orijinalle `Compare-Object` ile karşılaştır.
5. TSQ'ya daha önce taşındıysa geri almanın da taşınması gerekir: Onay Kapısı 3'ü yeniden sor, sonra TSQ'da eski davranışın geri geldiğini test et.
6. **DDIC geri alınmaz:** eklenen yapı alanları, veri öğeleri ve text pool girdileri için script yok ve alan silmek veri kaybettirebilir. Bunları listele; kalmaları çoğu zaman zararsızdır, silme kararı ve işlemi kullanıcıdadır.
7. `state.ps1 -Event "geri alındı: <neden>"` yaz; Jira'ya not gerekiyorsa Onay Kapısı 4 kuralıyla sor.

Not: Geri alma planının üretimi ve yerel uygulaması doğrulandı (13.11.2026); SAP'ye uygulanması ilk gerçek kullanımda denenecek. İlk kullanımda 4. adımdaki karşılaştırmayı her durumda yap.
