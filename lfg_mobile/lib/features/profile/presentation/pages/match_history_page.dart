import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../matchmaking/data/models/match_model.dart';
import '../bloc/profile_bloc.dart';
import '../../data/repositories/profile_repository.dart';

class MatchHistoryPage extends StatefulWidget {
  const MatchHistoryPage({super.key});

  @override
  State<MatchHistoryPage> createState() => _MatchHistoryPageState();
}

class _MatchHistoryPageState extends State<MatchHistoryPage> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<ProfileBloc>().add(FetchMatchHistory(authState.user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Historial de Partidas'),
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.accent));
          } else if (state is MatchHistoryLoaded) {
            print(">>> [DART] Partidas recibidas: ${state.history.length}");
            for (var m in state.history) {
              print(">>> [DART] Partida: ${m.game}, Status: ${m.status}");
            }
            final history = state.history.where((m) => m.status.toUpperCase() == 'FINISHED').toList();
            if (history.isEmpty) {
              return _buildEmptyState();
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) => _MatchHistoryCard(match: history[index]),
            );
          } else if (state is ProfileError) {
            return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text('No tienes partidas finalizadas', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Las partidas aparecerán aquí una vez que el creador las marque como terminadas.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchHistoryCard extends StatelessWidget {
  final MatchModel match;

  const _MatchHistoryCard({required this.match});

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(match.game, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                Text('Terminada', style: TextStyle(color: AppColors.accent.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text(match.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const Divider(height: 32, color: Colors.white10),
            const Text('Compañeros de equipo:', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildParticipantsList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildParticipantsList(BuildContext context) {
    final currentUserId = (context.read<AuthBloc>().state as Authenticated).user.id;
    final otherParticipants = match.participantIds.where((id) => id != currentUserId).toList();

    if (otherParticipants.isEmpty) {
      return const Text('Jugaste solo', style: TextStyle(color: Colors.white38, fontSize: 12));
    }

    return Column(
      children: otherParticipants.map((id) => _ParticipantVoteTile(userId: id, matchId: match.id!)).toList(),
    );
  }
}

class _ParticipantVoteTile extends StatefulWidget {
  final String userId;
  final String matchId;

  const _ParticipantVoteTile({required this.userId, required this.matchId});

  @override
  State<_ParticipantVoteTile> createState() => _ParticipantVoteTileState();
}

class _ParticipantVoteTileState extends State<_ParticipantVoteTile> {
  bool _voted = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          CircleAvatar(radius: 14, backgroundImage: NetworkImage('https://i.pravatar.cc/100?u=${widget.userId}')),
          const SizedBox(width: 12),
          Text('Gamer ${widget.userId.substring(widget.userId.length - 4)}', style: const TextStyle(color: Colors.white, fontSize: 14)),
          const Spacer(),
          if (!_voted) ...[
            IconButton(
              icon: const Icon(Icons.thumb_up_alt_outlined, color: AppColors.accent, size: 20),
              onPressed: () => _vote(0.1),
            ),
            IconButton(
              icon: const Icon(Icons.thumb_down_alt_outlined, color: Colors.redAccent, size: 20),
              onPressed: () => _vote(-0.2),
            ),
          ] else
            const Text('Votado', style: TextStyle(color: Colors.white24, fontSize: 12)),
        ],
      ),
    );
  }

  void _vote(double value) async {
    try {
      await context.read<ProfileRepository>().voteUser(widget.userId, value);
      setState(() => _voted = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Voto enviado con éxito')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    }
  }
}
