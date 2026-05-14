import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/chat_bloc.dart';
import 'chat_detail_page.dart';

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<ChatBloc>().add(FetchUserChats(authState.user.id));
    }

    return Column(
      children: [
        _buildHeader(context),
        Expanded(
          child: BlocBuilder<ChatBloc, ChatState>(
            builder: (context, state) {
              if (state is ChatLoading) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              } else if (state is ChatRoomsLoaded) {
                if (state.rooms.isEmpty) {
                  return const Center(
                    child: Text('No tienes chats activos.\n¡Únete a una partida!', 
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary)),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    if (authState is Authenticated) {
                      context.read<ChatBloc>().add(FetchUserChats(authState.user.id));
                    }
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: state.rooms.length,
                    itemBuilder: (context, index) {
                      final room = state.rooms[index];
                      return FadeInRight(
                        delay: Duration(milliseconds: 50 * index),
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatDetailPage(
                                  roomId: room['id'],
                                  roomName: room['roomName'] ?? 'Chat',
                                  matchId: room['matchId'],
                                  matchCreatorId: room['matchCreatorId'],
                                ),
                              ),
                            );
                          },
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=${room['id']}'),
                          ),
                          title: Text(
                            room['roomName'] ?? 'Gamer Partner',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          subtitle: const Text(
                            'Toca para ver los mensajes',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          trailing: const Text('Ahora', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ),
                      );
                    },
                  ),
                );
              } else if (state is ChatError) {
                return Center(child: Text('Error: ${state.message}', style: const TextStyle(color: Colors.red)));
              }
              return const SizedBox();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'CHATS',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24),
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  }

