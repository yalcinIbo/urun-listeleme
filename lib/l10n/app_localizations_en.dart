// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Product Catalog';

  @override
  String get products => 'Products';

  @override
  String get favorites => 'Favorites';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get productDetail => 'Product Detail';

  @override
  String get noProducts => 'No products found';

  @override
  String get noFavorites => 'No favorites yet';

  @override
  String get errorMessage => 'Something went wrong';

  @override
  String get retry => 'Try again';

  @override
  String get price => 'Price';

  @override
  String get rating => 'Rating';

  @override
  String get description => 'Description';

  @override
  String get discount => 'Discount';

  @override
  String get stock => 'Stock';

  @override
  String get category => 'Category';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get allCategories => 'All';
}
