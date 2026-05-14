import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/theme/app_colors.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/matchmaking_bloc.dart';
import '../../data/models/match_model.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class MatchmakingPage extends StatefulWidget {
  const MatchmakingPage({super.key});

  @override
  State<MatchmakingPage> createState() => _MatchmakingPageState();
}

class _MatchmakingPageState extends State<MatchmakingPage> {
  String _selectedCategory = 'Todo';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(context),
        _buildCategories(),
        Expanded(
          child: BlocBuilder<MatchmakingBloc, MatchmakingState>(
            builder: (context, state) {
              if (state is MatchmakingLoading) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              } else if (state is MatchmakingLoaded) {
                if (state.matches.isEmpty) {
                  return const Center(
                    child: Text('No hay partidas activas. ¡Crea la tuya!', 
                    style: TextStyle(color: AppColors.textSecondary)),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<MatchmakingBloc>().add(FetchMatchesEvent(game: _selectedCategory == 'Todo' ? null : _selectedCategory));
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: state.matches.length,
                    itemBuilder: (context, index) {
                      return FadeInUp(
                        delay: Duration(milliseconds: 50 * index),
                        child: _MatchCard(match: state.matches[index]),
                      );
                    },
                  ),
                );
              } else if (state is MatchmakingError) {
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LFG MATCH',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24),
              ),
              const Text(
                'Busca tu próxima partida',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => context.read<MatchmakingBloc>().add(FetchMatchesEvent(game: _selectedCategory == 'Todo' ? null : _selectedCategory)),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    final games = ['Todo', 'Valorant', 'League of Legends', 'Helldivers 2', 'Warzone'];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: games.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedCategory == games[index];
          return InkWell(
            onTap: () {
              setState(() {
                _selectedCategory = games[index];
              });
              final game = games[index] == 'Todo' ? null : games[index];
              context.read<MatchmakingBloc>().add(FetchMatchesEvent(game: game));
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(25),
                border: isSelected ? null : Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Center(
                child: Text(
                  games[index],
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final MatchModel match;
  const _MatchCard({required this.match});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=${match.creatorId}'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(match.game, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                    Text('Por Usuario ID: ${match.creatorId.substring(0, 5)}...', 
                         style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('${match.currentPlayers}/${match.maxPlayers}', 
                            style: const TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            match.description,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 8,
                children: match.tags.take(2).map((tag) => _Tag(label: tag, color: AppColors.secondary)).toList(),
              ),
              _buildActionButtons(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) return const SizedBox();

    final isCreator = match.creatorId == authState.user.id;
    final isJoined = match.participantIds.contains(authState.user.id);

    if (isCreator) {
      return Row(
        children: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _showDeleteDialog(context),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              // Navigar al chat si ya existe o a la lista de chats
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ve a la pestaña de Chats para gestionar tu partida')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary.withOpacity(0.2),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text('TU CHAT', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      );
    }

    if (isJoined) {
      return ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ya eres parte de este equipo. ¡Ve al chat!')),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white10,
        ),
        child: const Text('UNIDO', style: TextStyle(color: Colors.white38)),
      );
    }

    return ElevatedButton(
      onPressed: () {
        if (match.id != null) {
          context.read<MatchmakingBloc>().add(
            JoinMatchEvent(match.id!, authState.user.id),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Te has unido a la partida!')),
          );
        }
      },
      child: const Text('UNIRSE'),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('¿Borrar partida?', style: TextStyle(color: Colors.white)),
        content: const Text('Esta acción eliminará la partida y el chat asociado permanentemente.',
          style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCELAR', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              context.read<MatchmakingBloc>().add(DeleteMatchEvent(match.id!));
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Partida eliminada correctamente')),
              );
            },
            child: const Text('BORRAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
