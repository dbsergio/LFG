import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/user_model.dart';

class AuthRepository {
  final ApiClient apiClient;

  AuthRepository(this.apiClient);

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await apiClient.dio.post(
        '/usuarios/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      
      if (response.statusCode == 200) {
        if (response.data['accessToken'] != null) {
          ApiClient.authToken = response.data['accessToken'];
        }
        return response.data;
      }
      throw Exception('Error al iniciar sesión');
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null && e.response?.data is Map) {
        throw Exception(e.response?.data['error'] ?? 'Credenciales inválidas');
      }
      throw Exception('Error de conexión con el servidor');
    } catch (e) {
      throw Exception('Error inesperado: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> signup(String username, String email, String password) async {
    try {
      final response = await apiClient.dio.post(
        '/usuarios/registro',
        data: {
          'username': username,
          'email': email,
          'password': password,
        },
      );
      
      if (response.statusCode == 200) {
        if (response.data['accessToken'] != null) {
          ApiClient.authToken = response.data['accessToken'];
        }
        return response.data;
      }
      throw Exception('Error al registrarse');
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null && e.response?.data is Map) {
        throw Exception(e.response?.data['error'] ?? 'El email ya podría estar en uso');
      }
      throw Exception('Error de conexión con el servidor');
    } catch (e) {
      throw Exception('Error inesperado: ${e.toString()}');
    }
  }
}
