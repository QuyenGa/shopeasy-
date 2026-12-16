import 'package:dio/dio.dart';
import '../../features/product/models/product.dart';
import 'auth_service.dart';

class ApiService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  static Future<List<Product>> getProducts({int limit = 30}) async {
    final response = await _dio.get('/products', queryParameters: {'limit': limit});
    final List data = response.data['products'];
    return data.map((json) => Product.fromJson(json)).toList();
  }

  static Future<Product> getProductById(int id) async {
    final response = await _dio.get('/products/$id');
    return Product.fromJson(response.data);
  }

  // đăng nhập api dummyjson, lưu token
  static Future<UserAccount> login(String username, String password) async {
    final response = await _dio.post(
      '/auth/login',
      data: {'username': username, 'password': password},
    );
    final token = response.data['accessToken'];
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
    try {
      return await getMe();
    } catch (_) {
      return UserAccount.fromJson(response.data);
    }
  }

  // lấy thông tin user hiện tại
  static Future<UserAccount> getMe() async {
    final response = await _dio.get('/auth/me');
    return UserAccount.fromJson(response.data);
  }

  // xóa token khi đăng xuất
  static void logout() {
    _dio.options.headers.remove('Authorization');
  }

  // đổi lỗi sang tiếng việt
  static String errorMessage(Object e) {
    if (e is DioException) {
      final code = e.response?.statusCode;
      if (code == null) return 'Không kết nối được máy chủ. Kiểm tra mạng và thử lại.';
      if (code == 400) return 'Tên đăng nhập hoặc mật khẩu không đúng.';
      if (code == 401) return 'Phiên đăng nhập đã hết hạn.';
      if (code == 404) return 'Không tìm thấy dữ liệu.';
    }
    return 'Đã có lỗi xảy ra. Vui lòng thử lại.';
  }
}
