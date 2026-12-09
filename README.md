# Mini Ürün Kataloğu

Flutter Case Çalışması kapsamında geliştirilen, DummyJSON REST API üzerinden ürün listeleme, arama, kategori filtreleme ve favori yönetimi sağlayan mobil uygulamadır.

## Özellikler

- Ürün listeleme ve detay ekranı
- API üzerinden ürün arama
- 400 ms debounce mekanizması
- Sonsuz kaydırma (Pagination)
- Kategoriye göre filtreleme
- Aşağı çekerek yenileme (Pull-to-refresh)
- Favorilere ekleme ve çıkarma
- Favorilerin cihazda kalıcı olarak saklanması
- Loading, Error ve Empty durumlarının yönetimi
- Hata durumunda tekrar deneme
- Türkçe ve İngilizce dil desteği
- Açık ve koyu tema desteği
- Görsel önbellekleme
- Unit Test ve Widget Test

## Kullanılan Paketler ve Tercih Nedenleri

| Paket | Tercih nedeni |
|---|---|
| flutter_riverpod | Durum yönetimi, bağımlılık yönetimi ve test edilebilirlik |
| dio | REST API istekleri, hata yönetimi, timeout ve istek iptali |
| go_router | Merkezi navigasyon yönetimi |
| shared_preferences | Favori ürünlerin cihazda kalıcı olarak saklanması |
| cached_network_image | Görsel önbellekleme ve ağ kullanımının azaltılması |
| flutter_localizations | Çoklu dil desteği |
| intl | Lokalizasyon ve fiyat biçimlendirme |
| flutter_test | Birim ve arayüz testlerinin gerçekleştirilmesi |

## Proje Mimarisi

Projede Layer-First (katman odaklı) mimari kullanılmıştır. Arayüz, iş mantığı ve veri erişim katmanları birbirinden ayrılmıştır.

Durum yönetiminde Riverpod 3, AsyncNotifier ve FutureProvider yapıları tercih edilmiştir.

Veri akışı:

```text
Screen / Widget
      ↓
Provider / Notifier
      ↓
Repository
      ↓
Service
      ↓
REST API / Local Storage
```

API istekleri doğrudan arayüz içerisinde gerçekleştirilmemektedir. Bağımlılıklar Riverpod provider'ları üzerinden yönetilmektedir.

## Klasör Yapısı

```text
lib/
├── core/
│   ├── constants/
│   ├── network/
│   ├── theme/
│   └── utils/
├── l10n/
├── models/
├── notifiers/
├── providers/
├── repositories/
├── routes/
├── screens/
├── services/
├── widgets/
├── app.dart
└── main.dart

test/
├── models/
├── notifiers/
├── utils/
└── widgets/
```

- **core:** Sabitler, ağ yapılandırması, tema ve yardımcı sınıflar.
- **l10n:** Türkçe ve İngilizce dil dosyaları.
- **models:** Veri modelleri ve JSON dönüşümleri.
- **notifiers:** İş mantığı ve durum yönetimi.
- **providers:** Bağımlılık ve provider tanımları.
- **repositories:** Veri erişim katmanı.
- **routes:** Navigasyon yönetimi.
- **screens:** Uygulama ekranları.
- **services:** API ve yerel depolama işlemleri.
- **widgets:** Tekrar kullanılabilir arayüz bileşenleri.
- **test:** Birim ve arayüz testleri.

## API Entegrasyonu

Veri kaynağı olarak DummyJSON API kullanılmıştır.

Base URL: https://dummyjson.com

| Metot | Endpoint |
|---|---|
| GET | /products |
| GET | /products/{id} |
| GET | /products/search |
| GET | /products/categories |
| GET | /products/category/{slug} |

Ürünler 20'şerli gruplar halinde yüklenmektedir. Kullanıcı listenin sonuna yaklaştığında sonraki ürünler otomatik olarak getirilmektedir.

Arama işlemlerinde gereksiz API isteklerini önlemek için 400 ms debounce mekanizması kullanılmaktadır.

## Kurulum ve Çalıştırma

Flutter SDK'nın stable sürümünün kurulu olması gerekmektedir.

```bash
git clone https://github.com/yalcinIbo/urun-listeleme.git
cd urun-listeleme
flutter pub get
flutter gen-l10n
flutter run
```

API anahtarı veya ek ortam değişkeni gerekmemektedir.

## Testler

Proje kapsamında 8 test dosyasında toplam 40 test senaryosu hazırlanmıştır.

| Test | Senaryo sayısı |
|---|---:|
| ProductModel | 4 |
| ProductResponseModel | 5 |
| CategoryModel | 3 |
| ProductNotifier | 8 |
| FavoriteNotifier | 8 |
| Debouncer | 4 |
| EmptyWidget | 3 |
| AppErrorWidget | 5 |
| **Toplam** | **40** |

Notifier testlerinde gerçek API ve yerel depolama yerine sahte repository sınıfları kullanılmıştır.

Testleri çalıştırmak için:

```bash
flutter test
```

Son test sonucu:

```text
+40: All tests passed!
```

## Kod Kalitesi

Kod biçimlendirme:

```bash
dart format lib test
```

Statik kod analizi:

```bash
flutter analyze
```

Son analiz sonucu:

```text
No issues found!
```
## Yapay Zekâ Kullanımı

Geliştirme sürecinde yapay zekâdan teknik danışmanlık, alternatif çözüm yaklaşımlarının değerlendirilmesi,
kod örnekleri, test senaryoları ve hata çözümü konularında yardımcı araç olarak yararlanılmıştır.
Mimari kararlar, kodların projeye entegrasyonu ve doğrulama süreçleri tarafımdan gerçekleştirilmiştir.
## Geliştirici

**İbrahim Halil Yalçın**

Flutter Developer

GitHub: https://github.com/yalcinIbo