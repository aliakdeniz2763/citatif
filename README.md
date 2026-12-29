# Akademik Atıf ve Araştırma Paketi (`academic-research-suite`)

Türkçe ve uluslararası akademik atıf taraması, atıf grafiği analizi, iki aşamalı sistematik literatür incelemesi ve üniversite VETİS veritabanı erişimini tek bir taşınabilir Antigravity eklentisi (plugin) altında birleştirir.

## Paket İçeriği (5 Skill)

| Skill | Görev |
|---|---|
| `academic-citation-finder` | Türkçe ve uluslararası çok kaynaklı atıf taraması (DergiPark `kaynakça:`, OpenAlex, Crossref, Semantic Scholar, TR Dizin, Google Books, VETİS/SOBİAD/BookCites/WOS/Scopus/JSTOR), PDF tam metin doğrulama (`scripts/pdf_to_text.swift`) ve 6 bölümlü `.txt` raporu. |
| `scholar-search` | OpenAlex üzerinden yayın arama, atıf sayısı, özet ve açık erişim PDF bağlantıları (`scripts/scholar_search.py`). |
| `scholar-citations` | OpenAlex atıf grafiği — ileriye dönük atıflar ve geriye dönük kaynakça taraması (`scripts/scholar_citations.py`). |
| `literature-review` | İki aşamalı sistematik literatür taraması oturum yönetimi (`scripts/literature_review.py`). |
| `university-database-access` | Tekil makale/kitap/tez erişimleri için Kilis 7 Aralık Üniversitesi VETİS geçidi yönlendirmesi ve üçüncü parti akademik skill kurulum önerisi değerlendirmesi. |

### Referans Dosyaları (`skills/academic-citation-finder/references/`)
- `query-variants-and-apis.md` — API uç noktaları, hız sınırları, yanlış harf / Türkçe karakter / farklı atıf sistemi sorgu matrisi ve rapor şablonu.
- `vetis-and-browser-sessions.md` — VETİS 116-kaynak kategori özeti, görev türüne göre veritabanı seçim tablosu, kalıcı tarayıcı oturumları listesi ve tarayıcı operasyon kuralları.

## Başka Bir Bilgisayara Taşıma

### GitHub ile (önerilen)
- **macOS / Linux:**
  ```bash
  git clone https://github.com/aliakdeniz2763/academic-research-suite.git ~/.gemini/config/plugins/academic-research-suite
  ```
- **Windows (PowerShell):**
  ```powershell
  git clone https://github.com/aliakdeniz2763/academic-research-suite.git "$env:USERPROFILE\.gemini\config\plugins\academic-research-suite"
  ```
- Sonraki güncellemeleri çekmek için eklenti klasörü içinde `git pull` çalıştırmanız yeterlidir.

### Klasör kopyalayarak
Tek yapmanız gereken **`academic-research-suite`** klasörünün tamamını kopyalamaktır:

1. Yeni bilgisayarda şu dizine yapıştırın:
   - **macOS / Linux:** `~/.gemini/config/plugins/academic-research-suite/`
   - **Windows:** `%USERPROFILE%\.gemini\config\plugins\academic-research-suite\`
2. Antigravity'yi açın (veya eklenti listesini yenileyin). 5 skill tek seferde ve varsayılan olarak etkin şekilde yüklenir.

## Gizlilik Notu

Bu eklenti **hiçbir şifre, kullanıcı adı, e-posta veya tarayıcı oturum çerezi içermez.** Yeni bir bilgisayara geçtiğinizde yalnızca ilk kullanım öncesinde VETİS (`https://yordam.kilis.edu.tr/vetisbt/`) ve kullanacağınız diğer akademik sitelere yerleşik tarayıcıda bir defalığına giriş yapmanız gerekir.

## Gereksinimler

- **Python 3.11+** (sadece standart kütüphane; ek paket gerektirmez).
- **macOS** üzerinde PDF metin çıkarma için `swiftc` (`scripts/pdf_to_text.swift`, yerleşik `PDFKit`).
- İsteğe bağlı: OpenAlex polite pool için `OPENALEX_EMAIL` ortam değişkeni.
