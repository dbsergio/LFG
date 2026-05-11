import '../../../../core/network/api_client.dart';

class ChatRepository {
  final ApiClient apiClient;

  ChatRepository(this.apiClient);

  Future<List<Map<String, dynamic>>> getUserChats(String userId) async {
    try {
      final response = await apiClient.dio.get('/chats/user/$userId');
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getMessages(String roomId) async {
    try {
      final response = await apiClient.dio.get('/chats/$roomId/messages');
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> sendMessage(String roomId, String senderId, String content) async {
    try {
      final response = await apiClient.dio.post(
        '/chats/messages',
        data: {
          'chatRoomId': roomId,
          'senderId': senderId,
          'content': content,
        },
      );
      if (response.statusCode == 200) {
        return response.data;
      }
      throw Exception('Error al enviar mensaje');
    } catch (e) {
      rethrow;
    }
  }
}
