abstract final class ApiConstants {
  static const String baseUrl = 'https://api.shopdue.com/v1';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const String contentType = 'application/json';
  static const String authHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer ';

  static const int successCode = 200;
  static const int createdCode = 201;
  static const int noContentCode = 204;
  static const int badRequestCode = 400;
  static const int unauthorizedCode = 401;
  static const int forbiddenCode = 403;
  static const int notFoundCode = 404;
  static const int conflictCode = 409;
  static const int tooManyRequestsCode = 429;
  static const int serverErrorCode = 500;
  static const int badGatewayCode = 502;
  static const int serviceUnavailableCode = 503;

  static const String pathProducts = '/products';
  static const String pathCategories = '/categories';
  static const String pathAuth = '/auth';
  static const String pathUsers = '/users';
  static const String pathOrders = '/orders';
  static const String pathCart = '/cart';
  static const String pathWishlist = '/wishlist';
  static const String pathReviews = '/reviews';
  static const String pathSearch = '/search';
  static const String pathUpload = '/upload';
}
