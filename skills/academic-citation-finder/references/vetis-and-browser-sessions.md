# VETİS Kurumsal Erişim ve Kalıcı Tarayıcı Oturumları Rehberi

> Gizlilik Notu: Bu dosyada şifre, kullanıcı adı, e-posta veya oturum token'ı tutulmaz.
> Yalnızca genel URL'ler, veritabanı adları ve tarayıcı iş akışı kuralları yer alır.

## 1. Ana Kurumsal Geçit: Kilis 7 Aralık Üniversitesi VETİS
- **URL:** `https://yordam.kilis.edu.tr/vetisbt/`
- **Kapsam (doğrulanmış 116 kaynak):**
  - **Kurumsal Abonelik (3):** Bookcites, Sobiad, AYEUM.
  - **EKUAL Abonelik (59):** Web of Science (WOS), Scopus, JSTOR, ProQuest Dissertations & Theses Global, Turcademy, Muteferriqa, EBSCO paketleri (Academic Search Ultimate, Humanities & Social Sciences, OpenDissertations, TR Dizin vb.), ScienceDirect, SpringerLink, Taylor & Francis, Wiley, Oxford/Cambridge Journals, Emerald, IEEE Xplore, Nature, Palgrave Macmillan, Annual Reviews vb.
  - **Deneme Erişimi (12 — süresi değişebilir):** HiperKitap, Wikilala, İdealonline, Libraryturk, LİBDİS, Kezana, Referans Check vb.
  - **Açık Erişim (42):** İSAM Makaleler / Osmanlıca / İlahiyat / Tarih-Edebiyat veritabanları, Türkiye Atıf Dizini, Türkiye Akademik Arşivi, Türkiye Makaleler Bibliyografyası, YÖK Tez, DergiPark, DOAJ, DOAB, arXiv, PubMed vb.

## 2. Görev Türüne Göre Veritabanı Seçim Tablosu

| Görev / Kaynak Türü | Öncelikli Veritabanı / Portal |
|---|---|
| Türkçe makale ve atıf taraması | Sobiad (VETİS / `atif.sobiad.com`), DergiPark, TR Dizin, Türkiye Atıf Dizini |
| Türkçe kitap ve e-kitap içi atıf | Bookcites (VETİS / `bookcites.com`), Turcademy (VETİS), HiperKitap (deneme), Google Books |
| Osmanlı / Türkiye / İlahiyat / Tarih | Muteferriqa (VETİS), Wikilala (deneme), İSAM veritabanları (açık erişim) |
| Uluslararası dergi / kitap atıf dizini | Web of Science (WOS), Scopus, Google Scholar (`scholar.google.com`) |
| Uluslararası tez ve tam metin PDF | ProQuest Dissertations & Theses Global (VETİS), JSTOR (EKUAL), EBSCO OpenDissertations, ScienceDirect, SpringerLink, Taylor & Francis, Wiley |
| Araştırmacı profilleri ve ön baskı | ResearchGate (`researchgate.net`), Academia.edu (`academia.edu`) |

## 3. Doğrudan Kalıcı Tarayıcı Oturumları (Çerez Tabanlı)
- Google Scholar: `https://scholar.google.com/`
- ResearchGate: `https://www.researchgate.net/`
- SOBİAD: `https://atif.sobiad.com/`
- BookCites: `https://bookcites.com/`
- Academia.edu: `https://www.academia.edu/`
- Web of Science: `https://www.webofscience.com/`
- Scopus: `https://www.scopus.com/`
- Turcademy: `https://www.turcademy.com/`
- Hiperkitap: `https://www.hiperkitap.com/`
- JSTOR: `https://www.jstor.org/` *(EKUAL erişimli)*
- ProQuest: `https://www.proquest.com/`

## 4. Tarayıcı Operasyon Kuralları
1. **Aynı anda en fazla 3–4 sekme aç:** Sekme çubuğu sıkışmasını önlemek için çoklu site açılışlarını 3–4'lü gruplar hâlinde yap.
2. **Kapatılan sekme oturumu silmez:** Kullanıcı giriş yaptığı sekmeyi kapatabilir; oturum çerezleri kalıcı tarayıcı profilinde kalır. Kullanıcının kapattığı sekmeleri gereksiz yere tekrar açma.
3. **SSO ve CAPTCHA duvarlarını asla aşma:** `yordam.kilis.edu.tr`, `access.clarivate.com`, `www.webofknowledge.com`, `id.elsevier.com` gibi kimlik doğrulama yönlendirmeleri veya `DataDome`, `Client Challenge`, Cloudflare gibi bot doğrulamaları çıkarsa dur; kullanıcıdan görünür tarayıcı sekmesinde girişi/doğrulamayı tamamlamasını iste.
4. **Aynı tarayıcı alt ajanını sürdür:** Kullanıcı doğrulamayı/girişi tamamladığında yeni bir alt ajan başlatmak yerine mevcut alt ajana `send_message` ile devam komutu gönder.
5. **Şifre isteme veya kaydetme:** Hiçbir durumda şifre isteme, sohbete yazılmasını teşvik etme veya dosyaya kaydetme.

## 5. Yeni Akademik Skill Önerileri İçin Kontrol Kuralı
- Kullanıcı dışarıdan bir akademik/atıf skill'i veya `npx` kurulum komutu önerdiğinde (ör. `npx skillfish add ...`), çalıştırmadan önce mevcut kurulu becerilerle (`academic-citation-finder`, `scholar-search`, `scholar-citations`, `literature-review`, `scientific-literature`) çakışma ve ek değer analizi yap.
- Gerçekten yeni veri kaynağı/yetenek eklemiyorsa kurmamayı öner; gerekiyorsa `npx` ile körü körüne çalıştırmak yerine önce GitHub kaynak içeriğini (`SKILL.md` / `scripts/`) incelemeyi öner.
