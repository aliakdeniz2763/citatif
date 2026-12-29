---
name: university-database-access
description: >-
  Kilis 7 Aralık Üniversitesi VETİS geçidi (yordam.kilis.edu.tr/vetisbt/) ve
  kalıcı tarayıcı oturumları üzerinden tekil makale, kitap, tez veya abonelikli
  veritabanı aramalarını (Web of Science, Scopus, JSTOR, ProQuest, ScienceDirect,
  SpringerLink, Taylor & Francis, Wiley, Turcademy, HiperKitap, Muteferriqa,
  SOBİAD, BookCites, ResearchGate, Academia.edu) yönlendirir ve üçüncü parti
  akademik/atıf skill kurulum önerilerini (ör. npx skillfish) mevcut kurulumla
  karşılaştırarak değerlendirir. Atıf taraması (`academic-citation-finder`) veya
  sistematik literatür taraması (`literature-review`) dışındaki tekil akademik
  erişim ve skill değerlendirme isteklerinde kullan.
---

# University Database Access (VETİS & Akademik Skill Yönlendiricisi)

Kapsamlı veritabanı listesi, görev türüne göre seçim tablosu ve ayrıntılı kurallar için tek kaynak referansa başvur:
[vetis-and-browser-sessions.md](../academic-citation-finder/references/vetis-and-browser-sessions.md)

## Kullanım Kuralları

1. **Öncelikli Erişim Kapısı:** Abonelikli ve deneme erişimli kaynaklar (Bookcites, Sobiad, WOS, Scopus, JSTOR, ProQuest, Turcademy, Muteferriqa, EBSCO, ScienceDirect, SpringerLink, Taylor & Francis, Wiley, HiperKitap vb.) için önce **VETİS** (`https://yordam.kilis.edu.tr/vetisbt/`) geçidini ve kalıcı tarayıcı oturumlarını (`browser` alt ajanı ile) kullan.
2. **Sekme ve Oturum Yönetimi:**
   - Aynı anda **en fazla 3–4 sekme** aç.
   - Kullanıcı giriş yaptığı sekmeyi kapatabilir; çerez oturumu kalıcı tarayıcı profilinde korunur. Kapatılan sekmeleri gereksiz yere tekrar açma.
   - Kullanıcı giriş/doğrulama yaptığında yeni alt ajan açmak yerine mevcut `browser` alt ajanını `send_message` ile sürdür.
3. **Güvenlik ve Erişim Sınırları:**
   - Hiçbir zaman şifre isteme, sohbete yazılmasını teşvik etme veya dosyaya kaydetme.
   - SSO/kimlik doğrulama yönlendirmelerini (`yordam.kilis.edu.tr`, `access.clarivate.com`, `www.webofknowledge.com`, `id.elsevier.com` vb.) veya CAPTCHA/bot doğrulamalarını (`DataDome`, `Client Challenge`, Cloudflare) **kesinlikle aşmaya çalışma**; durup kullanıcıdan görünür tarayıcı sekmesinde tamamlamasını iste.
4. **Üçüncü Parti Akademik Skill Değerlendirmesi:**
   - Kullanıcı `npx skillfish add ...` gibi bir akademik/atıf skill kurulumu sorduğunda önce kurulu becerilerle (`academic-citation-finder`, `scholar-search`, `scholar-citations`, `literature-review`, `scientific-literature`) çakışma ve ek değer analizi yap.
   - Gerçekten yeni veri kaynağı veya yetenek katmıyorsa kurmamayı öner; gerekiyorsa doğrudan `npx` çalıştırmak yerine GitHub kaynak içeriğini (`SKILL.md` / `scripts/`) incelemeyi öner.
