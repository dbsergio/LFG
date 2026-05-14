import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../matchmaking/data/models/match_model.dart';
import 'edit_profile_page.dart';
import 'match_history_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is Authenticated) {
          final user = state.user;
          return Scaffold(
            body: CustomScrollView(
              slivers: [
                _buildAppBar(context, user),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildReputationSection(context, user),
                        const SizedBox(height: 32),
                        _buildTagsSection(context, user.personalityTags),
                        const SizedBox(height: 32),
                        _buildLinkedAccountsSection(context, user.socialAccounts),
                        const SizedBox(height: 32),
                        _buildRecentGamesSection(context, user.gameRanks),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return const Center(child: Text('Inicia sesión para ver tu perfil', style: TextStyle(color: Colors.white)));
      },
    );
  }

  Widget _buildAppBar(BuildContext context, UserModel user) {
    String username = user.username;
    String bio = user.bio;
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.background,
      actions: [
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.white70),
          onPressed: () => _showLogoutDialog(context),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
            Container(color: Colors.black.withOpacity(0.3)),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Stack(
                  children: [
                    FadeInDown(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=$username'),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => EditProfilePage(user: user)),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                          child: const Icon(Icons.edit, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FadeInUp(
                  child: Text(username, style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28)),
                ),
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  child: Text(bio, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReputationSection(BuildContext context, UserModel user) {
    final honor = user.honor;
    return FadeInLeft(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Honor', honor.toString(), Icons.star, Colors.amber),
                _buildStatSeparator(),
                _buildStatItem('Partidas', user.matchesPlayed.toString(), Icons.gamepad_outlined, AppColors.primary),
                _buildStatSeparator(),
                _buildStatItem('Votos +', user.positiveVotes.toString(), Icons.thumb_up_alt_outlined, AppColors.accent),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.white10),
            TextButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MatchHistoryPage())),
              icon: const Icon(Icons.history, color: AppColors.accent, size: 18),
              label: const Text('Ver Historial de Partidas', style: TextStyle(color: AppColors.accent)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildStatSeparator() {
    return Container(height: 40, width: 1, color: Colors.white10);
  }

  Widget _buildTagsSection(BuildContext context, List<String> tags) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Personalidad Gamer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        if (tags.isEmpty) const Text('Sin etiquetas aún', style: TextStyle(color: AppColors.textSecondary)),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: tags.map((tag) => _ProfileTag(label: tag)).toList(),
        ),
      ],
    );
  }

  Widget _buildLinkedAccountsSection(BuildContext context, Map<String, String> accounts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Cuentas Vinculadas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        if (accounts.isEmpty) const Text('Sin cuentas vinculadas', style: TextStyle(color: AppColors.textSecondary)),
        ...accounts.entries.map((e) => _buildAccountItem(_getIconForPlatform(e.key), e.key, e.value, _getColorForPlatform(e.key))),
      ],
    );
  }

  Object _getIconForPlatform(String platform) {
    switch (platform.toLowerCase()) {
      case 'steam': return FontAwesomeIcons.steam;
      case 'discord': return FontAwesomeIcons.discord;
      case 'psn': return FontAwesomeIcons.playstation;
      case 'xbox': return FontAwesomeIcons.xbox;
      default: return Icons.account_circle_outlined;
    }
  }

  Color _getColorForPlatform(String platform) {
    switch (platform.toLowerCase()) {
      case 'steam': return const Color(0xFF171a21);
      case 'discord': return const Color(0xFF5865F2);
      case 'psn': return const Color(0xFF003087);
      case 'xbox': return const Color(0xFF107C10);
      default: return Colors.grey;
    }
  }

  Widget _buildAccountItem(dynamic icon, String platform, String username, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          FaIcon(icon, color: color, size: 20),
          const SizedBox(width: 16),
          Text(platform.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          const Spacer(),
          Text(username, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          const Icon(Icons.check_circle, color: AppColors.accent, size: 16),
        ],
      ),
    );
  }

  Widget _buildRecentGamesSection(BuildContext context, Map<String, String> games) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Juegos y Rangos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        if (games.isEmpty) const Text('No hay rangos registrados', style: TextStyle(color: AppColors.textSecondary)),
        ...games.entries.map((e) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(e.key, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(e.value, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
        )),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('¿Cerrar sesión?', style: TextStyle(color: Colors.white)),
        content: const Text('¿Estás seguro de que quieres salir de LFG?',
          style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCELAR', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthBloc>().add(LogoutRequested());
            },
            child: const Text('SALIR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _ProfileTag extends StatelessWidget {
  final String label;
  const _ProfileTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
      ),
      child: Text(label, style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }
}
