class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  static const String products = '/products';
  static const String searchProducts = '/products/search';
  static const String categories = '/products/categories';
  static String productsByCategory(String slug) => '/products/category/$slug';

  static const int pageSize = 20;

  static String productDetail(int id) => '/products/$id';
}
