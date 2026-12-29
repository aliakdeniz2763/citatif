---
name: academic-citation-finder
description: >-
  Türkçe ve uluslararası akademik çalışmalara (makale, kitap, tez, bildiri) yapılmış
  atıfları ve metin içi kullanımları kapsamlı biçimde tarar, PDF/HTML tam metinlerden
  doğrular ve çalışma klasörüne düzenli bir .txt raporu yazar. Kullanıcı "atıflarımı bul",
  "eserime gelen atıflar", "kimler atıf yapmış", "citation search", "DergiPark/OpenAlex/
  Crossref/Semantic Scholar/VETİS/SOBİAD/BookCites/WOS/Scopus/JSTOR/ResearchGate/Academia
  atıf taraması" istediğinde veya yanlış harf, Türkçe karakter
  eksikliği ve farklı atıf sistemleriyle verilmiş atıfların yakalanması gerektiğinde kullan.
  Bir taslak makalenin kendi kaynakça doğruluğunu veya iddia kontrolünü yapmak için kullanma (bunun için citation-checker kullan).
---

# Academic Citation Finder (Akademik Atıf Tarama Sistemi)

Verilen bir akademik eser künyesi için çok kaynaklı atıf taraması yürüt, aday çalışmaları HTML/PDF tam metinlerinden birebir doğrula, yanlış harf veya farklı atıf sistemi kaynaklı yazım hatalarını tespit et ve bulguları temiz bir `.txt` raporunda topla.

Tüm teknik API ayrıntıları, hız sınırları, öğrenilen tuzaklar, sorgu matrisi ve rapor şablonu için [query-variants-and-apis.md](./references/query-variants-and-apis.md) dosyasına ve macOS PDF metin çıkarma için [pdf_to_text.swift](./scripts/pdf_to_text.swift) betiğine başvur.

## İş Akışı

### 1. Hedef Eser Üstverisini Kesinleştir
- Eserin OpenAlex kimliğini (`W...`), atıf sayısını, özetini, dış kimliklerini (DOI/arXiv/PMID) ve açık erişim PDF bağlantılarını hızlıca bulmak için kurulu `scholar-search` becerisini (`dsebastien/ai-skill-scholar`) çalıştır:
  `python3 ~/.gemini/config/plugins/academic-research-suite/skills/scholar-search/scripts/scholar_search.py "<başlık / yazar>" --limit 25`
- Kullanıcının verdiği künyeden (ve gerekirse DOI/DergiPark/OpenAlex sorgularıyla) şu alanları netleştir:
  - Yazar ad/soyadı, ORCID, kurum
  - Türkçe ve varsa İngilizce başlık
  - Dergi/kitap adı, yayın yılı/tarihi, cilt, sayı, sayfa aralığı
  - DOI, DergiPark makale ID, OpenAlex Work ID (`W...`) ve Author ID (`A...`)

### 2. Programatik Açık API ve DergiPark `kaynakça:` Taraması
- Geçici betik, JSON ve indirilen PDF dosyalarını **her zaman** konuşmanın `scratch/` dizininde tut; kullanıcının çalışma klasörünü kirletme.
- İlk ağ komutunu kurallar gereği sandbox içinde dene; DNS/ağ engeli çıkarsa yalnızca ağ betiğini aynı `toolSummary` ile `BypassSandbox: true` olarak çalıştır.
- Şu kaynakları sorgula (detaylı uç noktalar ve tuzaklar için [query-variants-and-apis.md](./references/query-variants-and-apis.md) belgesini izle):
  1. **DergiPark Resmi JSON Arama API (`/tr/search/api/article`):** `kaynakça:` alan etiketi, tam/kısmi başlık, DOI son eki, soyad/harf hataları (`Akdemiz`, `Akdenız`), Türkçe karaktersiz/ASCII yazım, tarih aralığı sapmaları (`±1 yıl`), Chicago kısaltmalı sayfa aralığı (`123-37` vs `123-137`), farklı atıf sistemleri (APA, Chicago, İSNAD, dipnot) ve `orcid:` / `yazar:` (öz-atıf kontrolü). İstekler arasında **en az 2.2 saniye** bekle.
  2. **OpenAlex (`scholar-citations` & `scholar-search` + `fulltext.search`):**
     - Önce kurulu `scholar-citations` becerisini (`dsebastien/ai-skill-scholar`) kullanarak doğrudan atıf grafiğini (`citations` / `references` / `both`; kullanıcı belirli bir yıl soruyorsa `--min-year YYYY`) otomatik hız sınırı (5 istek/sn) ile çek:
       `python3 ~/.gemini/config/plugins/academic-research-suite/skills/scholar-citations/scripts/scholar_citations.py citations <DOI_VEYA_OPENALEX_ID> --limit 200`
     - Bu çıktı OpenAlex'in yapılandırılmış atıf grafiğini ve üstverisini sağlar; **buna ek olarak** Türkçe dergiler, kitaplar, yanlış harfli/bağlanmamış atıflar ve tam metin doğrulaması için DergiPark `kaynakça:` API, OpenAlex `filter=fulltext.search:...` (yayın yılından bugüne), `filter=author.orcid:<ORCID>` (öz-atıf), Google Books, Crossref, Semantic Scholar, TR Dizin ve PDF metin doğrulaması birlikte çalıştırılır.
  3. **Crossref Polite API (`?mailto=...`), Semantic Scholar Graph API, OpenCitations API, TR Dizin API, Google Books API, TÜBİTAK Aperta, Zenodo, DataCite.**
  4. **SOBIAD / Acarindex:** Yalnızca herkese açık erişimi nazikçe kontrol et; oturum/üyelik duvarı varsa aşmaya çalışma ve durumu not et.

### 3. Web ve Tarayıcı Destekli Ek Tarama
- `search_web` ile `academia.edu`, `researchgate.net`, `.edu.tr` açık arşiv tezleri, `tez.yok.gov.tr`, `books.google.com` ve kaynakça öbeklerini tara.
- Oturumda `browser` alt ajanı kullanılabilir durumdaysa [vetis-and-browser-sessions.md](./references/vetis-and-browser-sessions.md) rehberini uygula:
  - Abonelikli ve deneme erişimli veritabanları (Bookcites, Sobiad, WOS, Scopus, JSTOR, ProQuest, Turcademy, Muteferriqa, EBSCO, HiperKitap vb.) için öncelikle **VETİS** (`https://yordam.kilis.edu.tr/vetisbt/`) geçidini ve kalıcı çerez oturumlarını kullan.
  - Aynı anda **en fazla 3–4 sekme** aç; kullanıcının kapattığı sekmeleri gereksiz yere tekrar açma (oturum çerezleri korunur).
  - SSO/giriş yönlendirmeleri (`yordam.kilis.edu.tr`, `access.clarivate.com`, `id.elsevier.com` vb.) veya CAPTCHA/bot doğrulamaları çıkarsa **kesinlikle aşmaya çalışma**; durup kullanıcıdan tarayıcı sekmesinde tamamlamasını iste ve aynı tarayıcı alt ajanı ile devam et. Erişilemeyen kaynaklar için tek tıkla kontrol edilebilir hazır linkleri rapora ekle.

### 4. Tekilleştirme, Sahte Pozitif Eleme ve PDF/HTML Tam Metin Doğrulama
- Tüm kaynaklardan gelen adayları DOI / DergiPark ID / OpenAlex ID üzerinden tekilleştir.
- **Sahte pozitifleri ele:** Eserin kendi kayıtları/sayfaları, yayın tarihinden önceki eserler, adaş yazarlar, terim çakışmaları ve aynı yazarın *başka* bir çalışmasına yapılmış atıflar (karışıklığı önlemek için başka esere atıf varsa raporda ayrıca not düş).
- **Öncelikli adayları birebir doğrula:**
  1. Önce makale HTML sayfasındaki `<meta name="citation_reference" ...>` etiketlerini kontrol et.
  2. PDF indirirken DergiPark `429` sınırına takılmamak için istekler arasında **>= 2.6–2.8 saniye** bekle.
  3. Sistemde `pdftotext`/`pypdf` yoksa [pdf_to_text.swift](./scripts/pdf_to_text.swift) betiğini `swiftc -module-cache-path /tmp/swift_modcache` ile `scratch/` altına derleyip tüm aday PDF metinlerini çıkar.
  4. Doğrulanan her atıf için: kullanılan atıf sistemini, birebir metin içi alıntıları (sayfa no ile), birebir kaynakça girişini ve varsa yazım/künye hatalarını çıkar; öz-atıf varsa `[ÖZ-ATIF]` olarak işaretle.

### 5. Raporu Yaz ve Doğrula
- Raporu kullanıcının çalışma klasöründe anlamlı bir `.txt` dosyasına (`<soyad>_<yil>_atiflar.txt`) [query-variants-and-apis.md](./references/query-variants-and-apis.md) içindeki 6 bölümlü şablona göre yaz.
- **Asla uydurma veya tahmin etme:** Bir veritabanında 0 kayıt çıktıysa veya bir kaynağa erişilemediyse dürüstçe yaz.
- **Son doğrulama:**
  - Çalışma klasörünü `ls -la` ile kontrol ederek klasörde yalnızca nihai `.txt` dosyasının bulunduğunu doğrula.
  - Oluşturulan `.txt` dosyasını `read_file` ile okuyarak UTF-8 Türkçe karakterleri ve alıntı doğruluğunu teyit et.
  - Kullanıcıya Türkçe kısa özet ve tıklanabilir `file://` bağlantısı sun.
