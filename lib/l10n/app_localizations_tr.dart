// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Ürün Kataloğu';

  @override
  String get products => 'Ürünler';

  @override
  String get favorites => 'Favoriler';

  @override
  String get searchProducts => 'Ürün ara...';

  @override
  String get productDetail => 'Ürün Detayı';

  @override
  String get noProducts => 'Ürün bulunamadı';

  @override
  String get noFavorites => 'Henüz favori ürün yok';

  @override
  String get errorMessage => 'Bir hata oluştu';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get price => 'Fiyat';

  @override
  String get rating => 'Puan';

  @override
  String get description => 'Açıklama';

  @override
  String get discount => 'İndirim';

  @override
  String get stock => 'Stok';

  @override
  String get category => 'Kategori';

  @override
  String get addToFavorites => 'Favorilere ekle';

  @override
  String get removeFromFavorites => 'Favorilerden çıkar';

  @override
  String get allCategories => 'Tümü';
}
