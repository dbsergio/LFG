import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../matchmaking/data/models/match_model.dart';

class ProfileRepository {
  final ApiClient apiClient;

  ProfileRepository(this.apiClient);

  Future<UserModel> updateProfile(String userId, UserModel user) async {
    try {
      final response = await apiClient.dio.put(
        '/usuarios/$userId',
        data: user.toJson(),
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Error al actualizar el perfil');
    }
  }

  Future<UserModel> getMe() async {
    try {
      final response = await apiClient.dio.get('/usuarios/me');
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Error al obtener datos del usuario');
    }
  }

  Future<List<MatchModel>> getMatchHistory(String userId) async {
    try {
      final response = await apiClient.dio.get('/matches/user/$userId');
      return (response.data as List).map((m) => MatchModel.fromJson(m)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Error al obtener historial');
    }
  }

  Future<void> voteUser(String targetUserId, double value) async {
    try {
      await apiClient.dio.post(
        '/usuarios/$targetUserId/voto',
        data: {'value': value},
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Error al enviar voto');
    }
  }
}
