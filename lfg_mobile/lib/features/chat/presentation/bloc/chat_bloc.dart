import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/chat_repository.dart';

// --- Events ---
abstract class ChatEvent {}

class FetchUserChats extends ChatEvent {
  final String userId;
  FetchUserChats(this.userId);
}

class FetchMessages extends ChatEvent {
  final String roomId;
  FetchMessages(this.roomId);
}

class SendMessageEvent extends ChatEvent {
  final String roomId;
  final String senderId;
  final String content;
  SendMessageEvent(this.roomId, this.senderId, this.content);
}

// --- States ---
abstract class ChatState {}

class ChatInitial extends ChatState {}
class ChatLoading extends ChatState {}
class ChatRoomsLoaded extends ChatState {
  final List<Map<String, dynamic>> rooms;
  ChatRoomsLoaded(this.rooms);
}
class MessagesLoaded extends ChatState {
  final List<Map<String, dynamic>> messages;
  MessagesLoaded(this.messages);
}
class ChatError extends ChatState {
  final String message;
  ChatError(this.message);
}

// --- Bloc ---
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository repository;

  ChatBloc(this.repository) : super(ChatInitial()) {
    on<FetchUserChats>((event, emit) async {
      emit(ChatLoading());
      try {
        final rooms = await repository.getUserChats(event.userId);
        emit(ChatRoomsLoaded(rooms));
      } catch (e) {
        emit(ChatError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<FetchMessages>((event, emit) async {
      emit(ChatLoading());
      try {
        final messages = await repository.getMessages(event.roomId);
        emit(MessagesLoaded(messages));
      } catch (e) {
        emit(ChatError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<SendMessageEvent>((event, emit) async {
      try {
        await repository.sendMessage(event.roomId, event.senderId, event.content);
        add(FetchMessages(event.roomId)); // Refresh messages
      } catch (e) {
        emit(ChatError(e.toString().replaceAll('Exception: ', '')));
      }
    });
  }
}
