# Akademik Atıf Tarama Referansı: API'ler, Sorgu Matrisi, Tuzaklar ve Rapor Şablonu

Bu belge, Türkçe ve uluslararası akademik yayınlara yapılan atıfları (yanlış harf, Türkçe karakter eksikliği, farklı atıf sistemleri ve bağlanmamış kaynakçalar dahil) tespit etmek için kullanılan teknik ayrıntıları içerir.

---

## 1. Akademik API Uç Noktaları, Şemaları ve Öğrenilen Tuzaklar

### 1.1. DergiPark Resmi Arama JSON API (`/tr/search/api/article`)
- **Kılavuz:** `https://dergipark.org.tr/llms.txt`
- **Önemli Tuzak:** `https://dergipark.org.tr/tr/search` HTML sayfası JavaScript ile render edilir; düz `urllib`/`curl` ile çekilen HTML'de sonuç listesi görünmez. Programatik aramada **mutlaka** JSON API uç noktasını kullan:
  - `GET https://dergipark.org.tr/tr/search/api/article?q=<QUERY>&year_from=<YAYIN_YILI>&year_to=<GUNCEL_YIL>&page=1`
  - Sayfa başına 24 sonuç döner (ilk 500 sonuç / 21 sayfa erişilebilir).
- **En Güçlü Alan Etiketi (`kaynakça:` / `reference:`):**
  - DergiPark indeksinde makalelerin kaynakçalarını doğrudan arar:
    - `kaynakça:"<DOI_SON_KISMI>"` (ör. `kaynakça:"asm.1489550"`)
    - `kaynakça:"<TAM_VEYA_KISMİ_BAŞLIK>"`
    - `kaynakça:("Soyad" VE "BaşlıkKelimesi")`
    - `kaynakça:("Soyad" VE "DergiAdı" VE ("Cilt" VEYA "İlkSayfa"))`
  - Diğer yararlı etiketler: `yazar:"Ad Soyad"`, `orcid:<ORCID>`, `doi:<DOI>`, `başlık:`, `dergi:`.
- **Sözdizimi Kuralları:**
  - Mantıksal operatörler **BÜYÜK HARF** olmalıdır: `VE`/`AND`, `VEYA`/`OR`, `DEĞİL`/`NOT` (küçük harf `ve` sıradan kelime sayılır).
  - Ön ek joker karakteri `*`: En az 3 harften sonra konur (ör. `Teşkilat*`).
  - Türkçe büyük/küçük harf ve aksan fark etmez; ancak birebir öbek ve noktalama hataları için çift tırnak ve parantez kombinasyonları dene.
- **Hız Sınırı ve 429 Tuzağı:**
  - Arama API'si istekleri **tek tek** ve aralarında **en az 2.2 saniye** bekleyerek gönderilmelidir (`429` gelirse `Retry-After` başlığı kadar, yoksa en az 30 sn bekle).
  - **PDF İndirme 429 Tuzağı:** `/tr/download/article-file/<ID>` uç noktası 0.5 sn aralıkla yapılan seri indirmelerde ~25 dosyadan sonra `HTTP 429 Too Many Requests` döndürür.
  - **Çözüm:**
    1. Önce geniş `kaynakça:` sonuçlarından yalnızca konu/yazar/başlık bakımından anlamlı olan öncelikli adayları filtrele.
    2. Her aday için önce DergiPark makale HTML sayfasındaki `<meta name="citation_reference" content="...">` etiketlerini ve sayfa metnini kontrol et.
    3. PDF indirmelerinde her istek arasında **en az 2.6–2.8 saniye** bekle; `429` gelirse `Retry-After` (veya en az 15 sn) bekleyip en fazla 1 kez yeniden dene.

### 1.2. OpenAlex API (`https://api.openalex.org`) & `ai-skill-scholar` CLI

#### Kurulu Yardımcı Beceriler (`scholar-search` ve `scholar-citations`)
Önce doğrudan yapılandırılmış üstveri ve atıf grafiği için kardeş dizinlerdeki `dsebastien/ai-skill-scholar` betiklerini kullan (otomatik 5 istek/sn hız sınırı, API anahtarı gerektirmez; isteğe bağlı `OPENALEX_EMAIL` ile polite pool):

- **`scholar-search` (eser bulma, atıf sayısı, özet ve açık erişim PDF):**
  ```bash
  python3 ~/.gemini/config/plugins/academic-research-suite/skills/scholar-search/scripts/scholar_search.py "<başlık veya yazar>" --limit 25
  ```
  Bayraklar: `--limit N` (1–200), `--year YYYY|YYYY-YYYY`, `--venue NAME`, `--concepts NAME`, `--min-citations N`, `--open-access`.
- **`scholar-citations` (atıf grafiği: `references` / `citations` / `both`):**
  ```bash
  python3 ~/.gemini/config/plugins/academic-research-suite/skills/scholar-citations/scripts/scholar_citations.py citations <DOI_VEYA_OPENALEX_ID> --limit 200
  python3 ~/.gemini/config/plugins/academic-research-suite/skills/scholar-citations/scripts/scholar_citations.py citations <DOI_VEYA_OPENALEX_ID> --min-year 2026 --limit 100
  ```
  Bayraklar: `--limit N`, `--min-year YYYY`, `--min-citations N`. (DOI, `doi:...`, OpenAlex `W...` ID, arXiv ID, `pmid:...` veya URL kabul eder.)

Bu CLI araçları yapılandırılmış OpenAlex atıf grafiğini hızlıca getirir; **buna ek olarak** Türkçe dergiler, kitaplar, bağlanmamış/yanlış yazılmış atıflar ve öz-atıf kontrolü için aşağıdaki ham OpenAlex uç noktaları (`fulltext.search`, `author.orcid`) ve diğer akademik kaynaklarla birlikte çalıştır:

- **Hedef Eser Kaydı:** `https://api.openalex.org/works/https://doi.org/<DOI>`
  - OpenAlex Work ID (`W...`), yazar `author.id` (`A...`), `orcid` ve `cited_by_count` bilgisini al.
- **Doğrudan Atıflar:** `https://api.openalex.org/works?filter=cites:<W_ID>&per-page=200`
- **Tam Metin Araması (`fulltext.search`):**
  - Atıf grafiğine bağlanmamış veya yanlış yazılmış atıfları yakalamak için:
    - `https://api.openalex.org/works?filter=fulltext.search:"<SORGU>",publication_year:<YAYIN_YILI>-<GUNCEL_YIL>&per-page=50`
  - Dönen `primary_location.pdf_url` ve `open_access.oa_url` bağlantıları üzerinden açık erişim PDF'leri doğrula.
- **Öz-Atıf Kontrolü:**
  - `https://api.openalex.org/works?filter=author.id:<A_ID>,publication_year:<YAYIN_YILI>-<GUNCEL_YIL>&per-page=50`
  - `https://api.openalex.org/works?filter=author.orcid:<ORCID>,publication_year:<YAYIN_YILI>-<GUNCEL_YIL>&per-page=50`

### 1.3. Crossref Polite API
- `https://api.crossref.org/works/<DOI>?mailto=<email>`
- `User-Agent` veya `mailto=` olmadan ya da hızlı seri isteklerde `HTTP 429` dönebilir; istekler arasında **>= 1 saniye** bekle ve `is-referenced-by-count` alanını kontrol et.

### 1.4. Semantic Scholar Graph API
- `https://api.semanticscholar.org/graph/v1/paper/DOI:<DOI>?fields=paperId,title,authors,year,citationCount,url,citations.paperId,citations.title,citations.authors,citations.year,citations.venue,citations.externalIds,citations.url`
- `/paper/search` uç noktası API anahtarsız hızlı `429` verir; gerekirse aralıklı tekil sorgu yap.

### 1.5. OpenCitations API
- v2: `https://opencitations.net/index/api/v2/citations/doi:<DOI>`
- COCI v1: `https://opencitations.net/index/coci/api/v1/citations/<DOI>`
- Dönen `citing` DOI'ler için Crossref üzerinden üstveri çek.

### 1.6. TR Dizin API (`https://search.trdizin.gov.tr/api/defaultSearch/publication/`)
- **Tuzak 1:** Makale başlıkları `_source.title` içinde değil, `_source.abstracts[*].title` dizisi içindedir!
- **Tuzak 2:** DOI içindeki `/` karakteri Lucene sorgu çözümleyicisini bölebilir ve alakasız sonuçlar getirebilir; boşluklu anahtar kelimelerle (`Soyad BaşlıkKelimeleri`, `Ad Soyad DergiAdı`, `doi_son_kısmı`) sorgula.
- Eşleşen ID için detay ve atıf uç noktaları: `/api/publication/detail/<ID>`, `/api/publication/citations/<ID>`, `/api/publication/citedBy/<ID>`.

### 1.7. Google Books API, Aperta, Zenodo, DataCite
- **Google Books API:** `https://www.googleapis.com/books/v1/volumes?q=<QUERY>&maxResults=40` (`volumeInfo` ve `searchInfo.textSnippet` incele — kitap ve kitap bölümleri için).
- **TÜBİTAK Aperta:** `https://aperta.ulakbim.gov.tr/api/records?q=<QUERY>`
- **Zenodo:** `https://zenodo.org/api/records?q=<QUERY>`
- **DataCite:** `https://api.datacite.org/dois?query=<DOI>`

### 1.8. Erişim / Oturum / CAPTCHA Sınırları
- **Google Scholar** ("Alıntılanma sayısı / Cited by X" ve "Sürümler / All versions"), **SOBIAD** (`atif.sobiad.com`), **BookCites** (`bookcites.com`), **YÖK Ulusal Tez Merkezi** tam metin arşivi, **Web of Science**, **Scopus**, **JSTOR**, **ProQuest**, **Turcademy**, **Hiperkitap**, **ResearchGate** ve **Academia.edu** oturum, abonelik veya CAPTCHA gerektirebilir.
- **Kalıcı Tarayıcı Oturumları ve Kurumsal Portal (VETİS):** Antigravity'nin yerleşik `browser` alt ajanı kalıcı bir çerez profili kullanır (hiçbir şifre/kimlik bilgisi dosyaya yazılmaz). Abonelikli ve deneme erişimli kaynaklar için önce kullanıcının üniversite portalı **VETİS** (`https://yordam.kilis.edu.tr/vetisbt/` — Bookcites, Sobiad, WOS, Scopus, JSTOR, ProQuest, Turcademy, Muteferriqa, EBSCO, HiperKitap, Wikilala, İdealonline vb.) üzerinden erişim dene; gerekirse doğrudan açık oturumları kontrol et.
- `browser` alt ajanı mevcut değilse, bir SSO/giriş yönlendirmesi (`yordam.kilis.edu.tr`, `access.clarivate.com`, `id.elsevier.com` vb.) engellenirse veya CAPTCHA/giriş duvarı çıkarsa **kesinlikle aşmaya çalışma**. Bu kaynakları raporda açıkça belirt, gerekirse kullanıcıdan tarayıcı sekmesinde doğrulama/giriş yapmasını iste ve tek tıkla açabileceği hazır URL'ler üret.

---

## 2. Yanlış Harf, Türkçe Karakter ve Farklı Atıf Sistemi Sorgu Matrisi

Hedef eser için şu kategorilerin tamamında sorgu üret:

1. **DOI ve Makale Kimliği:**
   - Tam DOI (`"10.xxxx/yyy.12345"`), DOI son eki (`"yyy.12345"`), sayısal ID (`"12345" + Soyad`).
2. **Kesme İşareti ve Türkçe Karakter Varyasyonları:**
   - Kıvrık kesme (`’`), düz kesme (`'`), kesmesiz (`Osmanlıda`), tamamen ASCII (`ı→i, ğ→g, ş→s, ç→c, ö→o, ü→u`).
3. **Başlık İçi Sapmalar:**
   - Kısmi başlık öbekleri (`"Modern Eğitimin Teşkilatlanması"`).
   - Ek/kök farkları (`Teşkilatlanması` vs `Teşkilatlandırılması` → `Teşkilat*`).
   - Başlık içi tarih aralığı sapmaları (`±1 yıl`, örn. `1839-1868` yerine `1839-1869`).
4. **İngilizce / Çeviri Başlık:**
   - Tam İngilizce başlık, baştaki `The` olmadan, kısmi öbek + soyad.
5. **Yazar Adı/Soyadı Yazım Hataları ve Atıf Biçimleri:**
   - APA, Chicago, İSNAD, MLA, IEEE, Vancouver: `"Soyad, A. (Yıl)"`, `"Soyad, Ad (Yıl)"`, `"Ad Soyad (Yıl)"`.
   - Sık harf/karakter hataları: komşu tuş veya Türkçe karakter hataları (ör. `Akdeniz` → `Akdemiz`, `Akdenız`).
6. **Soyadsız / Dergi + Sayfa Aralığı Yakalaması (Yazar Adı Tamamen Yanlışsa):**
   - Dergi adı + tam sayfa aralığı (`"123-137"`) VE Chicago kısaltmalı sayfa aralığı (`"123-37"`).
   - Dergi adı + cilt/ilk sayfa (`"12" "123"`).
   - Başlık öbeği + yayın yılı (`kaynakça:("Başlık Parçası" VE Yıl)`).

---

## 3. macOS PDF Doğrulama, Sandbox ve Çalışma Alanı Kuralları

- **Ağ ve Sandbox:** API/HTML/PDF indirme betikleri sandbox içinde DNS hatası (`nodename nor servname`) verebilir. Kural gereği önce sandbox içinde (`BypassSandbox: false`) dene; DNS/ağ hatası alırsa yalnızca o komutu aynı `toolSummary` ile `BypassSandbox: true` olarak yeniden çalıştır.
- **Swift PDFKit Derleme:** `pdftotext`/`pypdf` yoksa macOS'ta yerleşik `PDFKit` kullan. Sandbox `/var/folders/...` ModuleCache yazma izni vermediği için `swiftc` komutunu **her zaman** şu bayrakla çalıştır:
  `swiftc -module-cache-path /tmp/swift_modcache <script.swift> -o <binary>`
- **Temiz Çalışma Klasörü:** Tüm geçici `.py`, `.swift`, `.json`, `.pdf` ve derlenmiş ikili dosyaları konuşmanın `scratch/` dizininde tut; kullanıcının çalışma klasörüne **yalnızca nihai `.txt` rapor dosyasını** yaz.
- **Python Uyumluluğu:** Python < 3.12 ortamlarında f-string `{...}` ifadeleri içinde ters eğik çizgi (`\"`) kullanma.

---

## 4. Sahte Pozitif Eleme ve Künye Hata Analizi

1. **Hariç Tutulacak Kayıtlar:**
   - Hedef eserin kendi sayfaları (DergiPark, ResearchGate, Semantic Scholar, OpenAlex, Crossref, İSAM, AVESİS/CV, ORCID, dergi sayı içindekiler/bütün sayı PDF'i).
   - Hedef eserin yayın tarihinden önce yayımlanmış çalışmalar.
   - Aynı soyadlı farklı yazarlar veya arama kelimelerinin metinde ayrı ayrı geçtiği ilgisiz konular (ör. `"Akdeniz"` bölgesi + tarih aralığı).
   - Hedef yazarın **farklı** bir çalışmasına (ör. başka bir yıldaki makalesine veya tezine) yapılan atıflar. Bunlar tespit edilirse karışıklığı önlemek için raporda ayrı bir not bölümünde belirt.
2. **Öz-Atıf Kontrolü:**
   - Yazarın kendi sonraki yayınlarını (`orcid:` / `yazar:` / `author.id:`) mutlaka indirip kontrol et; hedef esere atıf varsa `[ÖZ-ATIF]` etiketiyle işaretle.
3. **Doğrulanan Her Atıfta İncelenecek Alanlar:**
   - Tür, Tam Künye, Kurum/ORCID, DOI/URL/PDF bağlantısı, Bulunduğu Kaynaklar.
   - Kullanılan atıf sistemi (APA 7, Chicago, İSNAD, dipnot vb.).
   - Birebir metin içi geçişler (sayfa numarasıyla) ve birebir kaynakça satırı.
   - Künye/yazım hata analizi (soyad, yıl, başlık büyük/küçük harf, sayfa aralığı, DOI doğruluğu).

---

## 5. Nihai Türkçe `.txt` Rapor Şablonu

```text
================================================================================
AKADEMİK ATIF VE KULLANIM TARAMA RAPORU
================================================================================
Tarama Tarihi : <YYYY-AA-GG>
Hazırlanan Dosya: <dosya_adi>.txt

1. HEDEF ESER KÜNYESİ
   (Yazar, ORCID, Türkçe/İngilizce başlık, dergi, tarih/cilt/sayı/sayfa, DOI, bağlantılar)

2. ÖZET İSTATİSTİKLER
   (Doğrulanmış toplam atıf, öz-atıf, muhtemel aday sayıları; tür ve kaynak dağılımı; tarama kapsamı)

3. DOĞRULANMIŞ ATIFLAR LİSTESİ
   [1] Yazar (Yıl) - Başlık
       Tür / Tam Künye / Yazar Kurumları / Yayın Tarihi / DOI / DergiPark / PDF / Bulunduğu Kaynaklar
       Atıf Biçimi ve Künye Hata Analizi
       Metin İçi Geçişler (Birebir Alıntı ve Sayfa No)
       Kaynakça Girişi (Birebir Alıntı)
       Doğrulama Durumu

4. ÖZ-ATIF VE AYNI YAZARA AİT DİĞER ÇALIŞMALAR HAKKINDA KONTROL NOTU
   (Öz-atıf tarama sonucu + aynı yazarın farklı eserlerine yapılmış atıfların ayrıştırılması)

5. MUHTEMEL / DOĞRULANMASI GEREKEN ADAYLAR

6. TARANAN VERİTABANLARI, DURUM ÖZETİ VE KULLANILAN VARYASYON SORGULARI
   A. Veritabanı ve Platform Durum Özeti
   B. Yanlış Harf ve Farklı Atıf Sistemleri İçin Denenen Sorgu Varyasyonları
   C. Kullanıcının Tarayıcısında Tek Tıkla Kontrol Edebileceği Hazır Bağlantılar
      (Google Scholar küme + yazım hatası/sayfa varyasyonları + İngilizce başlık,
       Google PDF/Tez araması, SOBIAD, YÖK Tez, ResearchGate)
```
