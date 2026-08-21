# Food App

Food App, Flutter ve Dart ile geliştirilmiş basit bir yemek kataloğu ve sipariş simülasyonu uygulamasıdır.

Uygulama yemekleri TheMealDB API üzerinden listeler, kategori filtreleme ve arama özellikleri sunar, yemek detaylarında ingredients bilgisini gösterir ve demo fiyatlandırma, adet kontrolü, dinamik toplam tutar ve sipariş simülasyonu içeren basit bir sepet akışı sağlar.

Bu proje Flutter ve Dart eğitimi kapsamında geliştirilmiştir. Projenin amacı widget yapısı ile arayüz oluşturmayı, REST API ve JSON verisiyle çalışmayı, model sınıfları oluşturmayı, navigation kullanmayı, liste ve grid yapıları göstermeyi ve `StatefulWidget` ile `setState` kullanarak basit arayüz durumlarını yönetmeyi öğrenmektir.

## Ekran Görüntüleri

<p>
  <img src="screenshots/home.png" alt="Ana Sayfa" width="230">
  <img src="screenshots/search-results.png" alt="Arama Sonuçları" width="230">
  <img src="screenshots/meal-detail.png" alt="Yemek Detayı" width="230">
  <img src="screenshots/cart.png" alt="Sepet Ekranı" width="230">
</p>

## Özellikler

- TheMealDB API üzerinden yemek listeleme
- Kategori filtreleme
- Tüm yemekleri gösteren All görünümü
- Yemek arama
- Arama ve kategori filtresini birlikte kullanma
- Yemek detay sayfası
- Malzeme listeleme
- Demo fiyatlandırma
- Sepete ürün ekleme
- Adet artırma ve azaltma
- Dinamik sepet toplamı
- Sepet ürün sayısı badge'i
- Boş sepet görünümü
- Sipariş simülasyonu
- API loading state
- API error handling
- Try Again işlevi
- Network üzerinden görsel yükleme
- Görsel yükleme hatası için placeholder

## API

Food App, yemek verisi kaynağı olarak [TheMealDB](https://www.themealdb.com/) kullanır.

API şu bilgileri sağlar:

- Meal id
- Meal name
- Meal image
- Category
- Cuisine / area
- Ingredients
- Ingredient measurements

Projede kullanılan ana API endpointleri:

```text
https://www.themealdb.com/api/json/v1/1/filter.php?c=<category>
https://www.themealdb.com/api/json/v1/1/lookup.php?i=<meal-id>
```

Fiyat bilgileri TheMealDB tarafından sağlanmaz. Uygulamada görünen fiyatlar, sipariş simülasyonu için yerel olarak oluşturulan demo değerlerdir.

## Kullanılan Teknolojiler

- Flutter 3.44.8
- Dart 3.12.2
- Material Design
- REST API
- JSON
- TheMealDB
- `http`

## Flutter ve Dart Konuları

- `StatelessWidget`
- `StatefulWidget`
- `setState`
- `Navigator.push` / `Navigator.pop`
- `MaterialPageRoute`
- `GridView.builder`
- `ListView.builder`
- `TextField`
- `Image.network`
- `Future`
- `async` / `await`
- JSON parsing
- Model classes
- Factory constructors
- `fromJson`
- `List` / `Map`
- `where` / `contains`
- Null Safety

## Proje Yapısı

```text
lib/
|-- main.dart
|-- models/
|   `-- product.dart
|-- services/
|   `-- product_service.dart
|-- screens/
|   |-- cart_page.dart
|   |-- home_page.dart
|   `-- product_detail_page.dart
`-- widgets/
    |-- category_chip.dart
    `-- product_card.dart

screenshots/
|-- home.png
|-- search-results.png
|-- meal-detail.png
`-- cart.png
```

## Başlangıç

### Gereksinimler

- Flutter SDK
- Dart SDK
- Android Emulator veya fiziksel Android cihaz

### Projeyi Çalıştırma

```bash
git clone https://github.com/msa-ata/food-app.git
cd food-app
flutter pub get
flutter run
```

### Analiz

```bash
flutter analyze
```

Proje kalite kontrolü:

```text
flutter analyze: No issues found!
```

## Demo / Sınırlamalar

Food App, eğitim amaçlı geliştirilmiş bir yemek kataloğu ve sipariş simülasyonu uygulamasıdır. Gerçek ödeme sistemi, backend, kullanıcı doğrulama veya veritabanı içermez.


## Proje Durumu

Proje Durumu: Tamamlandı

Bu proje Flutter ve Dart eğitim projesi olarak tamamlanmıştır ve GitHub teslimi için hazırdır.
