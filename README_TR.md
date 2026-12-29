# NudgeLine

<p align="center">
  Apple Takvim ve Anımsatıcılar için hafif, yerel bir macOS ekran kenarı zaman çizgisi çubuğu — tek tıkla toplantıya katılım ve animasyonlu masaüstü maskotlarıyla.
</p>

<p align="center">
  <a href="README.md">English</a> | <a href="README_KR.md">한국어</a> | <a href="README_JP.md">日本語</a> | <a href="README_CN.md">简体中文</a> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <a href="README_FR.md">Français</a> | <a href="README_DE.md">Deutsch</a> | <a href="README_ES.md">Español</a> | <a href="README_IT.md">Italiano</a> | <a href="README_PT.md">Português</a> | <strong>Türkçe</strong>
</p>

<p align="center">
  <a href="https://nudgeline.web.app/"><img src="https://img.shields.io/badge/Website-nudgeline.web.app-0A84FF.svg" alt="Website" /></a>
  <a href="https://github.com/rareram/NudgePet-Maker"><img src="https://img.shields.io/badge/Custom%20Pets-NudgePet--Maker-FF9500.svg" alt="NudgePet-Maker" /></a>
  <a href="https://github.com/rareram/NudgeLine/releases/latest"><img src="https://img.shields.io/github/v/release/rareram/NudgeLine?label=Release&color=34C759" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/Platform-macOS%2015.0%2B%20(Sequoia)-blue.svg" alt="Platform" />
  <img src="https://img.shields.io/badge/Swift-6.0-orange.svg" alt="Swift Version" />
  <img src="https://img.shields.io/badge/Architecture-Apple%20Silicon%20%2F%20Intel-success.svg" alt="Architecture" />
  <img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="License" />
</p>

<p align="center">
  <img src="docs/images/preview_en.png" width="100%" alt="Apple Takvim etkinlik kartı, Anımsatıcı işaretçisi, tek tıkla Microsoft Teams katılım düğmesi ve animasyonlu maskot içeren NudgeLine macOS ekran kenarı zaman çizgisi çubuğu" />
</p>

---

## Neden NudgeLine?

32-bit macOS döneminde [PixelScheduler](https://pixelscheduler.art-mixture.com/) adlı küçük bir uygulamayı her gün kullanıyordum. macOS 64-bit'e geçince çalışmayı bıraktı ve yerini dolduran bir araç çıkmadı. NudgeLine, bu fikrin modern ve yerel bir yeniden yorumudur.

Ekran kenarındaki sade zaman çizgisini korurken imleç yaklaştığında saklanan maskotlar, toplantı öncesi nazik uyarılar, hızlı mini takvim ve görüntülü toplantılar ile Apple Anımsatıcılar'a doğrudan bağlantılar ekler:

- **Sessiz ve Engel Olmayan Tasarım**: Ekran kenarında yer alan 1–10 px inceliğindeki çubuk, takvim penceresi açmadan günün akışını görmenizi sağlar. Çubuk dışındaki tıklamalar ve kaydırmalar doğrudan arkadaki uygulamalara geçer.
- **Tek Tıkla Toplantı ve Görevler**: 11 görüntülü görüşme platformuna (Google Meet, Zoom, Teams, FaceTime vb.) tek tıkla katılın, kurumsal SafeLinks yönlendirmelerini otomatik temizleyin ve görev bağlantılarını (Notion, Slack, Things, Obsidian) doğrudan açın.
- **Nazik Hatırlatmalar**: Toplantı veya anımsatıcılardan 5–20 dakika önce kısa bir konuşma balonu (veya çubuk parlaması) alın. Beş yerleşik maskot (Üç Renkli Kedi, Jindo Köpeği, Beyaz Kaplan, Ay Ayısı, Sapsali) 3 yuvalı aksesuarlar takabilir ve istendiğinde geçici olarak gizlenebilir.
- **%100 Yerel ve Gizlilik Odaklı**: Yalnızca SwiftUI, AppKit ve EventKit ile geliştirildi — harici bağımlılık yok, yaklaşık 50 MB bellek kullanımı, sıfır izleme ve sıfır telemetri.

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="Gizle - Kuyruk" alt="Gizle - Kuyruk" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="Gizle - Baş" alt="Gizle - Baş" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="Kaybol - Esne" alt="Kaybol - Esne" style="margin: 0 18px;" /><br>
  <em>İmleç yaklaştığında maskotunuz ekran kenarının arkasına saklanır (6 farklı hareket).<br>Kendi maskotunuzu mu istiyorsunuz? <a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a> ile kolayca oluşturun.</em>
</p>

---

## Kurulum

### 1. Homebrew ile (Önerilen)

```bash
brew install rareram/tap/nudgeline
```

En son sürüme güncellemek için:
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. Doğrudan İndirme (.dmg)

1. [GitHub Releases](https://github.com/rareram/NudgeLine/releases) sayfasından `NudgeLine.dmg` dosyasını indirin ve `NudgeLine.app` uygulamasını `/Applications` klasörüne sürükleyin.
2. Sonraki güncellemeleri menü çubuğu simgesinden tek tıkla (**Güncellemeleri Denetle…**) yükleyebilirsiniz.

---

### 3. İzinler ve Güvenlik

NudgeLine, Apple Developer ID sertifikasıyla imzalanmış ve Apple tarafından noter tasdikli (notarized) olarak dağıtılır. İlk açılışta macOS yalnızca standart sistem izinlerini ister:

1. **İmzalı ve Noter Tasdikli Dağıtım**:
   - Resmi `.dmg` sürümleri Apple Developer ID ile imzalanıp Apple tarafından onaylandığından, `NudgeLine.app` uygulamasını Gatekeeper engeli olmadan doğrudan `/Applications` içinden açabilirsiniz.
2. **Takvim ve Anımsatıcılar Erişimi (TCC)**:
   - İstendiğinde programınızı gösterebilmek için **Takvim** ve **Anımsatıcılar** erişimine izin verin.
   - Bu izinleri istediğiniz zaman **Sistem Ayarları > Gizlilik ve Güvenlik > Takvimler / Anımsatıcılar** altından yönetebilirsiniz.
3. **Apple Events İzni**:
   - Bir etkinliğe tıklayıp Apple Takvim'i o tarihte açarken macOS, Apple Events izni isteyebilir.
4. **Sıfır Telemetri Garantisi**:
   - NudgeLine içinde **hiçbir analiz, izleme veya ağ telemetrisi yoktur**. Tüm veriler yalnızca Mac'inizin yerel belleğinde işlenir. Ayrıntılar için [Gizlilik Politikası](PRIVACY.md) belgesine bakın.

---

## Temel Özellikler

### 1. Ekran Kenarı Zaman Çizgisi Çubuğu
- **Esnek Konumlandırma**: Çubuğu sol, sağ veya alt ekran kenarına sabitleyin.
- **Çoklu Ekran**: Yalnızca ana ekranda veya bağlı tüm ekranlarda gösterin.
- **Tam Ekranda Otomatik Gizleme**: Tam ekran video ve sunumlarda (çentikli MacBook'lar dahil) otomatik gizlenir; ekran paylaşımı sırasında gizleme seçeneği de sunar.
- **Özelleştirilebilir Genişlik**: 1–10 px arası genişlik, üzerine gelince genişleme, geçmiş etkinlikleri soluklaştırma ve çakışan etkinliklerde yumuşak geçiş.
- **Zaman Göstergeleri**: Üçgen, Kubbe, Blok veya Halka stilleri ve isteğe bağlı neon parıltı.

### 2. Etkileşimli Kartlar ve Mini Takvim
- **Eylem Kartları**: Başlık, saat, konum, temizlenmiş notlar ve tek tıkla toplantıya katılma düğmesi.
- **Mini Takvim ve Klavye Gezinmesi**: Yön tuşlarıyla (`←/→/↑/↓`, bugün için `T`, onay için `Enter`, Takvim'de açmak için `⌘+Enter`, iptal için `Esc`) istediğiniz günün programını çubukta önizleyin.

### 3. Animasyonlu Maskotlar ve 3 Yuvalı Aksesuarlar
- **5 Yerleşik Maskot**: Üç Renkli Kedi, Jindo Köpeği, Beyaz Kaplan, Ay Ayısı ve Sapsali (16 kareli 3B animasyonlar).
- **3 Yuvalı Aksesuarlar**: Baş (Noel Şapkası, Kore Gatı, Sarı Ördek, Kardan Adam), Yüz (Güneş Gözlüğü, Spiral Gözlük) ve Pati (dünya bayrakları, buket, çiçek, kalp) aksesuarlarını birlikte kullanın. **Oto** modda sezonluk öğeler ve ulusal bayram bayrakları otomatik görünür.
- **Paylaşılabilir Özel Maskotlar (`.nudgepet`)**: Tek dosya `.nudgepet` paketlerini (30 MB bellek sınırı içinde 120 kareye kadar, 5 aşamalı yerel güvenlik doğrulaması, X/Y/açı ince ayarı) içe/dışa aktarın.

> **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker) ile Kendi Maskotunuzu Oluşturun**
> Yalnızca 5 yerleşik maskotla sınırlı kalmayın. Resmi açık kaynak yardımcı deposu **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)**, evcil hayvanınızı veya özgün karakterinizi dakikalar içinde içe aktarılabilir ve paylaşılabilir bir `.nudgepet` paketine dönüştüren yapay zeka ajan becerisi (skill) ve paketleyici içerir.

### 4. Zaman Çizgisinde Apple Anımsatıcılar
- **Anımsatıcı İşaretçileri**: Saatli anımsatıcıları SF Sembolleri veya maskot ödül simgeleriyle çubukta gösterin ve doğrudan kart üzerinden tamamlandı olarak işaretleyin.

---

## Desteklenen Entegrasyonlar

- **11 Görüntülü Toplantı Platformu**: Google Meet, Zoom, Microsoft Teams, Apple FaceTime, Cisco Webex, Amazon Chime, Discord, Lark, Whereby, Jitsi Meet, Naver Whale ON (otomatik SafeLinks temizleme ile).
- **10 Üretkenlik Uygulaması + Web**: Notion, Slack, Things 3, Obsidian, Bear, Linear, Figma, Apple Mail, Apple Notlar, Apple Anımsatıcılar (3 katmanlı güvenlik filtresiyle).
- **Haritalar**: Apple Harita, Google Haritalar, OpenStreetMap (Korece dilinde Naver Map ve Kakao Map dahil).

---

## Kısayollar, Odak Filtreleri ve Menü Çubuğu

- **3 Adımlı Başlangıç Rehberi**, **macOS Odak Filtreleri**, **Genel Kısayollar**, **URL Şeması (`nudgeline://`)** ve **Apple Kestirmeler (AppIntents)** desteğiyle programı yenileyin, maskotu gizleyin/değiştirin veya mini takvimi açın.

---

## Gereksinimler ve Derleme

- macOS 15.0+ (Sequoia) · Apple Silicon veya Intel Mac

```bash
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### Birim Testleri (12 pakette 83 test)
```bash
./scripts/run_tests.sh
```

---

## Desteklenen Diller

NudgeLine, macOS HIG standartlarına uygun olarak **13 dili** yerel olarak destekler:
- **Sistem Varsayılanı**
- **English**, **한국어**, **日本語**, **简体中文**, **繁體中文**, **Русский**, **Nederlands**, **Français**, **Deutsch**, **Español**, **Italiano**, **Português**, **Türkçe**

Dili istediğiniz zaman **Ayarlar > Genel > Dil** menüsünden değiştirebilirsiniz.

---

## SSS (FAQ)

**Google Takvim, Outlook veya iCloud ile çalışır mı?**
Evet. NudgeLine doğrudan macOS Takvim (EventKit) üzerinden okuduğu için Sistem Ayarları'na bağlı tüm iCloud, Google, Outlook ve Exchange hesapları otomatik olarak görünür.

**Tam ekran videolara veya ekran paylaşımına engel olur mu?**
Hayır. Çubuk dışındaki tıklamalar doğrudan uygulamalarınıza geçer; tam ekran video, sunum ve ekran paylaşımı sırasında çubuk otomatik olarak gizlenir.

**Takvim verilerim Mac'imden dışarı çıkar mı?**
Asla. Tüm etkinlikler ve anımsatıcılar yalnızca Mac'inizin yerel belleğinde işlenir, hiçbir analiz veya izleme yapılmaz. Bkz. [PRIVACY.md](PRIVACY.md).

**Kendi evcil hayvanım veya karakterim için özel maskot oluşturabilir miyim?**
Evet. Yapay zeka ajan becerisi ve paketleyici içeren resmi açık kaynak araç takımı [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker) ile tek dosyalık `.nudgepet` maskotlarını elle birleştirme yapmadan kolayca üretip paylaşabilirsiniz.

---

## Katkıda Bulunanlar ve Lisans

- Andreas Katzian & ARTMIXTURE'ın PixelScheduler (2014–2015) fikrinden esinlenilmiştir.
- Lisans: [MIT License](LICENSE).
- Telif Hakkı: (c) 2026 rareram. Tüm hakları saklıdır.
