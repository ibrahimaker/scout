# Game Scout - Football Talent Discovery Game

## Proje Özeti
Futbol yetenek keşfi üzerine kurulu bir strateji/yönetim oyunu. Oyuncu, bir scout şirketi kurarak dünya genelindeki genç yetenekleri keşfeder, kendi ajansına bağlar ve büyük kulüplere satarak para kazanır.

---

## Teknik Bilgiler

| Özellik | Detay |
|---------|-------|
| **Framework** | Flutter 3.41.0 |
| **Dil** | Dart 3.11.0 |
| **Platformlar** | Web, iOS, Android |
| **State Management** | Provider (ChangeNotifier) |
| **Responsive** | Geniş ekran (>800px) side nav, dar ekran bottom nav |
| **Tema** | Dark theme (0xFF0D1B2A bg, 0xFF1B2838 surface, 0xFF4FC3F7 accent) |

---

## Dosya Yapısı

```
lib/
├── main.dart                      # Uygulama giriş noktası, tema, Provider setup
├── models/
│   ├── player.dart                # Player modeli, PlayerSkills (15 attribute), Position enum
│   ├── club.dart                  # Club modeli (isim, ülke, kıta, lig, bütçe, itibar)
│   ├── scout_company.dart         # ScoutCompany modeli (bütçe, itibar, seviye, hafta)
│   └── message.dart               # GameMessage modeli, MessageType enum
├── data/
│   └── game_data.dart             # 100 kulüp + 2500 oyuncu prosedürel üretimi
├── providers/
│   └── game_provider.dart         # Tüm oyun state'i, iş mantığı, save/load
├── screens/
│   ├── main_menu_screen.dart      # Ana menü (Yeni Oyun, Yükle, Çıkış)
│   ├── new_game_screen.dart       # Şirket adı + zorluk seviyesi seçimi
│   ├── dashboard_screen.dart      # Ana dashboard (Inbox, Clubs, Players, My Players tabları)
│   ├── clubs_screen.dart          # Kulüp arama ve listeleme
│   ├── club_detail_screen.dart    # Kulüp detay + kadro listesi
│   ├── players_screen.dart        # Keşfedilen oyuncu arama
│   ├── player_detail_screen.dart  # Oyuncu detay + skill barları + sözleşme
│   ├── my_players_screen.dart     # Ajansa bağlı oyuncular + satış teklifi
│   └── message_detail_screen.dart # Mesaj detay + kabul/red/pazarlık
└── services/
    └── save_service.dart          # Oyun kaydetme/yükleme (şu an in-memory)
```

---

## Ekranlar ve Özellikler

### 1. Ana Menü (`MainMenuScreen`)
- **NEW GAME**: Yeni oyun başlatma ekranına yönlendirir
- **LOAD GAME**: Kaydedilmiş oyunu yükler
- **EXIT**: Oyundan çıkış
- Gradient arka plan, futbol ikonu, Game Scout başlığı

### 2. Yeni Oyun (`NewGameScreen`)
- Şirket adı girişi (TextField)
- 3 zorluk seviyesi:
  - **Easy**: €5.000.000 başlangıç bütçesi, 30 itibar puanı
  - **Medium**: €2.000.000 başlangıç bütçesi, 15 itibar puanı
  - **Hard**: €500.000 başlangıç bütçesi, 5 itibar puanı
- START GAME butonu ile oyun başlar

### 3. Dashboard (`DashboardScreen`)
- **Responsive tasarım**:
  - Geniş ekran (>800px): Sol tarafta side navigation paneli
  - Dar ekran: Üstte bilgi barı + altta bottom navigation
- Sol panelde şirket adı, bütçe, hafta numarası, itibar puanı
- "Next Week" butonu ile hafta ilerletme
- Save / Quit butonları
- 4 sekme: Inbox, Clubs, Players, My Players

### 4. Inbox (Dashboard içinde)
- Gelen mesajlar ters kronolojik sırada
- Mesaj tipleri renkli ikonlarla:
  - 💰 **Offer** (sarı): Kulüplerden gelen transfer teklifleri
  - ✅ **Acceptance** (yeşil): Kabul edilen anlaşmalar
  - ❌ **Rejection** (kırmızı): Reddedilen teklifler
  - 🤝 **Negotiation** (turuncu): Pazarlık mesajları
  - ℹ️ **Info** (mavi): Bilgilendirme mesajları
- Okunmamış mesajlar koyu arka plan ile vurgulanır
- "ACTION" badge'i ile aksiyon gerektiren mesajlar belirtilir

### 5. Kulüpler (`ClubsScreen`)
- Arama çubuğu (kulüp adı, ülke, lig, kıta)
- Kıta bazlı filtreleme chip'leri: All, Europe, South America, Africa, Asia, North America, Oceania
- Her kulüp kartında:
  - Ülke bayrağı (emoji)
  - Kulüp adı
  - Lig ve ülke bilgisi
  - 5 yıldızlı itibar göstergesi
  - Bütçe bilgisi
- Kulübe tıklayınca detay sayfasına gider

### 6. Kulüp Detay (`ClubDetailScreen`)
- Kulüp header: İsim, lig, ülke, kıta, bütçe, yıldız puanı
- 25 kişilik kadro listesi:
  - Overall puanı (renk kodlu: 80+ yeşil, 70+ açık yeşil, 60+ sarı, 50+ turuncu, altı kırmızı)
  - Pozisyon etiketi
  - Oyuncu adı, yaş, uyruk, potansiyel
  - Market değeri
  - Ajansa bağlı ise "SIGNED" etiketi
- Oyuncuya tıklayınca keşfedilir ve detay sayfasına gider

### 7. Oyuncu Detay (`PlayerDetailScreen`)
- Büyük overall dairesi (renk kodlu)
- Oyuncu bilgileri: İsim, pozisyon, yaş, kulüp, uyruk, market değeri, potansiyel
- Motivasyon barı (yeşil/turuncu/kırmızı)
- **15 Skill barı** (FM tarzı):
  - Pace, Shooting, Passing, Dribbling, Defending, Physical
  - Goalkeeping, Vision, Crossing, Heading, Stamina
  - Aggression, Composure, Positioning, Free Kick
- Her skill renk kodlu ilerleme çubuğu ile gösterilir
- **"Sign Player"** butonu: Market değerinin %10'u karşılığında oyuncuyu ajansa bağla
- Zaten bağlı ise yeşil "Signed to your agency" göstergesi

### 8. Oyuncularım (`MyPlayersScreen`)
- Ajansa bağlı tüm oyuncuların listesi
- Her oyuncu kartında:
  - Overall, pozisyon, isim, kulüp, yaş, uyruk
  - Market değeri, potansiyel
  - Motivasyon barı
  - **View** butonu: Oyuncu detayına git
  - **Offer to Club** butonu: Satış teklifi gönder
- Satış teklifi dialog'u:
  - Hedef kulüp seçimi (dropdown, bütçeleriyle birlikte)
  - İstenen fiyat girişi
  - Send Offer butonu

### 9. Mesaj Detay (`MessageDetailScreen`)
- Mesaj başlığı, gönderen, hafta numarası
- Mesaj metni
- Teklif mesajlarında aksiyon butonları:
  - **Accept Offer**: Teklifi kabul et
  - **Reject**: Teklifi reddet
  - **Negotiate**: Karşı teklif yaz ve gönder

---

## Oyun Mekaniği

### Ekonomi
| İşlem | Maliyet/Gelir |
|-------|---------------|
| Oyuncu ajansa bağlama | Market değerinin %10'u (gider) |
| Oyuncu satış komisyonu | Transfer bedelinin %15'i (gelir) |
| İtibar artışı | Her başarılı satışta +2 puan |

### Hafta İlerleme Sistemi
Her "Next Week" butonuna basıldığında:
1. Ajansa bağlı her oyuncu için %30 ihtimalle kulüplerden transfer teklifi gelir
2. %20 ihtimalle keşfedilmemiş yüksek potansiyelli oyuncular hakkında ipucu mesajı gelir
3. Oyuncu motivasyonları -5 ile +5 arasında rastgele değişir

### Teklif ve Pazarlık
- **Gelen teklifler**: Kulüp itibarı ve rastgelelik ile belirlenir
- **Kabul**: Direkt satış, %15 komisyon
- **Red**: Kulüp gelecekte tekrar teklif yapabilir
- **Pazarlık**:
  - Karşı teklif orijinalin %120'sine kadar → kabul edilir
  - %120-%150 arası → kulüp orta noktada karşı teklif yapar
  - %150 üzeri → kulüp pazarlıktan çekilir
- **Kendi teklifin**: İtibar puanına ve fiyata göre kabul/red olasılığı hesaplanır

### Oyuncu Üretimi
- Her kulüpte 25 oyuncu (3 GK, 5 CB, 2 LB, 2 RB, 2 CDM, 3 CM, 2 CAM, 2 LW, 2 RW, 2 ST)
- Yaş: 17-23 arası genç oyuncular
- Skill'ler pozisyona göre ağırlıklandırılmış:
  - GK: Yüksek kaleci, düşük şut
  - CB: Yüksek defans/fizik/kafa, düşük hız
  - ST: Yüksek şut/pozisyon/kafa, düşük defans
  - CAM: Yüksek vizyon/pas/dribling
  - LW/RW: Yüksek hız/dribling/orta
- Kulüp itibarı yükseldikçe oyuncuların base skill'i artar
- Market değeri: Overall, potansiyel ve yaşa göre hesaplanır

---

## Veri Seti

### 100 Kulüp Dağılımı
| Kıta | Kulüp Sayısı | Örnek Kulüpler |
|------|-------------|----------------|
| **Avrupa** | 38 | Barcelona, Real Madrid, Man Utd, Bayern, Juventus, PSG, Galatasaray, Fenerbahçe... |
| **Güney Amerika** | 20 | Boca Juniors, Flamengo, Palmeiras, River Plate, Colo-Colo... |
| **Afrika** | 15 | Al Ahly, Mamelodi Sundowns, Wydad AC, TP Mazembe, Enyimba... |
| **Asya** | 15 | Al-Hilal, Al-Nassr, Persepolis, Ulsan HD, Yokohama F. Marinos... |
| **Kuzey Amerika** | 8 | Club America, Chivas, Monterrey, Saprissa... |
| **Okyanusya** | 4 | Auckland City, Wellington Phoenix, Hienghene Sport... |

### Ülkelere Göre İsimler
Toplam 2500 oyuncu, her biri ülkesine uygun isim havuzundan üretilir:
- **İspanya**: Alejandro Garcia, Pablo Martinez...
- **İngiltere**: James Smith, Oliver Johnson...
- **Almanya**: Lukas Müller, Jonas Weber...
- **İtalya**: Marco Rossi, Luca Bianchi...
- **Fransa**: Antoine Martin, Lucas Bernard...
- **Brezilya**: Gabriel Silva, Matheus Santos...
- **Arjantin**: Santiago Gonzalez, Mateo Rodriguez...
- **Türkiye**: Emre Yilmaz, Burak Demir, Arda Kaya...
- **Mısır**: Mohamed Salah, Ahmed Elneny...
- **Japonya**: Takefusa Kubo, Kaoru Mitoma...
- **Meksika**: Hirving Lozano, Raul Jimenez...
- ...ve 40+ ülke daha

---

## Çalıştırma

### Gereksinimler
- Flutter SDK (3.41.0+)
- PowerShell (Windows için PATH'te olmalı)

### Web'de Çalıştırma
```bash
export PATH="/c/WINDOWS/System32/WindowsPowerShell/v1.0:/d/game/flutter/bin:$PATH"
cd /d/game/scout
flutter pub get
flutter run -d chrome --web-port=8080
```

### Build
```bash
flutter build web          # Web build
flutter build apk          # Android APK
flutter build ios          # iOS build
```

---

## Gelecek Geliştirmeler (Roadmap)
- [ ] Kalıcı save/load sistemi (shared_preferences veya dosya tabanlı)
- [ ] Oyuncu gelişim sistemi (haftalık antrenman, skill artışı)
- [ ] Sezon sistemi (transfer penceresi açık/kapalı dönemler)
- [ ] Scout ağı genişletme (farklı bölgelere scout gönderme)
- [ ] Rakip scout şirketleri (AI rakipler)
- [ ] Oyuncu sakatlık sistemi
- [ ] Detaylı istatistikler ve grafikler
- [ ] Ses efektleri ve müzik
- [ ] Çoklu dil desteği (TR, EN)
- [ ] Liderlik tablosu / başarı sistemi
