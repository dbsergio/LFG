import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../models/match_model.dart';

class MatchmakingRepository {
  final ApiClient apiClient;

  MatchmakingRepository(this.apiClient);

  Future<List<MatchModel>> getActiveMatches({String? game}) async {
    try {
      final response = await apiClient.dio.get(
        '/matches',
        queryParameters: game != null ? {'game': game} : null,
      );
      
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => MatchModel.fromJson(e))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('No autorizado. Por favor, inicia sesión de nuevo.');
      }
      throw Exception('Error al cargar partidas');
    } catch (e) {
      throw Exception('Error inesperado: ${e.toString()}');
    }
  }

  Future<MatchModel> createMatch(MatchModel match) async {
    try {
      final response = await apiClient.dio.post(
        '/matches',
        data: match.toJson(),
      );
      
      if (response.statusCode == 200) {
        return MatchModel.fromJson(response.data);
      }
      throw Exception('Error al crear la partida');
    } on DioException catch (e) {
      throw Exception(e.response?.data?['error'] ?? 'Error de conexión al servidor');
    } catch (e) {
      throw Exception('Error inesperado: ${e.toString()}');
    }
  }

  Future<MatchModel> joinMatch(String matchId, String userId) async {
    try {
      final response = await apiClient.dio.post(
        '/matches/$matchId/join',
        queryParameters: {'userId': userId},
      );
      
      if (response.statusCode == 200) {
        return MatchModel.fromJson(response.data);
      }
      throw Exception('Error al unirse a la partida');
    } on DioException catch (e) {
      throw Exception(e.response?.data?['error'] ?? 'Error de conexión al servidor');
    } catch (e) {
      throw Exception('Error inesperado: ${e.toString()}');
    }
  }

  Future<MatchModel> finishMatch(String matchId) async {
    try {
      final response = await apiClient.dio.put('/matches/$matchId/finish');
      if (response.statusCode == 200) {
        return MatchModel.fromJson(response.data);
      }
      throw Exception('Error al finalizar la partida');
    } on DioException catch (e) {
      throw Exception(e.response?.data?['error'] ?? 'Error de conexión');
    }
  }

  Future<void> deleteMatch(String matchId) async {
    try {
      await apiClient.dio.delete('/matches/$matchId');
    } on DioException catch (e) {
      throw Exception(e.response?.data?['error'] ?? 'Error al borrar la partida');
    }
  }
}
