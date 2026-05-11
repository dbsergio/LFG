import '../../../../core/network/api_client.dart';
import '../../data/models/user_model.dart';

class AuthRepository {
  final ApiClient apiClient;

  AuthRepository(this.apiClient);

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await apiClient.dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      }
      throw Exception('Error al iniciar sesión');
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> signup(String username, String email, String password) async {
    try {
      final response = await apiClient.dio.post(
        '/auth/signup',
        data: {
          'username': username,
          'email': email,
          'password': password,
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      }
      throw Exception('Error al registrarse');
    } catch (e) {
      rethrow;
    }
  }
}
