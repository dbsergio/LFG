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
    } catch (e) {
      rethrow;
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
      throw Exception('Failed to create match');
    } catch (e) {
      rethrow;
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
      throw Exception('Failed to join match');
    } catch (e) {
      rethrow;
    }
  }
}
