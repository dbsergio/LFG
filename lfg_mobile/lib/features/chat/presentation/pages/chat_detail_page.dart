import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../matchmaking/presentation/bloc/matchmaking_bloc.dart';
import '../bloc/chat_bloc.dart';

class ChatDetailPage extends StatefulWidget {
  final String roomId;
  final String roomName;
  final String? matchId;
  final String? matchCreatorId;

  const ChatDetailPage({
    super.key, 
    required this.roomId,
    required this.roomName,
    this.matchId,
    this.matchCreatorId,
  });

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ChatBloc>().add(FetchMessages(widget.roomId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChatBloc, ChatState>(
              builder: (context, state) {
                if (state is ChatLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is MessagesLoaded) {
                  if (state.messages.isEmpty) {
                    return const Center(
                      child: Text('Di "Hola" para empezar la conversación',
                      style: TextStyle(color: AppColors.textSecondary)),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    reverse: false,
                    itemCount: state.messages.length,
                    itemBuilder: (context, index) {
                      final msg = state.messages[index];
                      final authState = context.read<AuthBloc>().state;
                      final isMe = authState is Authenticated && msg['senderId'] == authState.user.id;
                      
                      return _ChatMessageBubble(
                        text: msg['content'] ?? '',
                        isMe: isMe,
                      );
                    },
                  );
                } else if (state is ChatError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return const SizedBox();
              },
            ),
          ),
          _buildChatInput(context),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=${widget.roomId}'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.roomName, 
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Text('Chat de Partida', style: TextStyle(fontSize: 11, color: AppColors.accent)),
              ],
            ),
          ),
        ],
      ),
      actions: [
        _buildFinishButton(context),
      ],
    );
  }

  Widget _buildFinishButton(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated && 
        widget.matchCreatorId == authState.user.id && 
        widget.matchId != null) {
      return Padding(
        padding: const EdgeInsets.only(right: 8.0),
        child: TextButton(
          onPressed: () => _showFinishDialog(context),
          child: const Text('FINALIZAR', 
            style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      );
    }
    return const SizedBox();
  }

  void _showFinishDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('¿Finalizar partida?', style: TextStyle(color: Colors.white)),
        content: const Text('Esto cerrará el chat y permitirá que todos se voten en el historial.',
          style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCELAR', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: () {
              context.read<MatchmakingBloc>().add(FinishMatchEvent(widget.matchId!));
              Navigator.pop(dialogContext); // Close dialog
              Navigator.pop(context); // Close chat
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Partida finalizada. ¡Revisa tu historial para votar!'))
              );
            },
            child: const Text('FINALIZAR', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildChatInput(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Escribe un mensaje...',
                  hintStyle: const TextStyle(color: AppColors.textSecondary),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.send, color: AppColors.primary),
              onPressed: () {
                final authState = context.read<AuthBloc>().state;
                if (authState is Authenticated && _messageController.text.isNotEmpty) {
                  context.read<ChatBloc>().add(
                    SendMessageEvent(
                      widget.roomId,
                      authState.user.id,
                      _messageController.text,
                    ),
                  );
                  _messageController.clear();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  final String text;
  final bool isMe;

  const _ChatMessageBubble({required this.text, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 300),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: isMe ? AppColors.primary : AppColors.surface,
            gradient: isMe ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMe ? 16 : 0),
              bottomRight: Radius.circular(isMe ? 0 : 16),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
      ),
    );
  }
}
