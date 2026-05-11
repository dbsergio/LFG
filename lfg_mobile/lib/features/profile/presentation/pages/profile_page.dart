import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/theme/app_colors.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildReputationSection(context),
                  const SizedBox(height: 32),
                  _buildTagsSection(context),
                  const SizedBox(height: 32),
                  _buildLinkedAccountsSection(context),
                  const SizedBox(height: 32),
                  _buildRecentGamesSection(context),
                  const SizedBox(height: 100), // Space for FAB or BottomNav
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppColors.background,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Cover Image / Gradient
            Container(
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
              ),
            ),
            // Glassmorphism effect overlay
            Container(
              color: Colors.black.withOpacity(0.3),
            ),
            // Profile Info
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                FadeInDown(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=slayerpro'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeInUp(
                  child: Text(
                    'SlayerPro_99',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28),
                  ),
                ),
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  child: const Text(
                    'Main Healer | Helldivers 2 enthusiast',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: Colors.white),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildReputationSection(BuildContext context) {
    return FadeInLeft(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('Honor', '4.9', Icons.star, Colors.amber),
            _buildStatSeparator(),
            _buildStatItem('Partidas', '124', Icons.gamepad_outlined, AppColors.primary),
            _buildStatSeparator(),
            _buildStatItem('Votos +', '89', Icons.thumb_up_alt_outlined, AppColors.accent),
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
    return Container(
      height: 40,
      width: 1,
      color: Colors.white10,
    );
  }

  Widget _buildTagsSection(BuildContext context) {
    final tags = ['Líder', 'Paciente', 'Micro On', 'Estratega', 'No Tóxico'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Personalidad Gamer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: tags.map((tag) => _ProfileTag(label: tag)).toList(),
        ),
      ],
    );
  }

  Widget _buildLinkedAccountsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Cuentas Vinculadas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        _buildAccountItem(FontAwesomeIcons.steam, 'Steam', 'slayer_99', const Color(0xFF171a21)),
        _buildAccountItem(FontAwesomeIcons.discord, 'Discord', 'slayerpro#1234', const Color(0xFF5865F2)),
        _buildAccountItem(FontAwesomeIcons.playstation, 'PSN', 'SlayerPro_ES', const Color(0xFF003087)),
      ],
    );
  }

  Widget _buildAccountItem(IconData icon, String platform, String username, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          FaIcon(icon, color: color, size: 20),
          const SizedBox(width: 16),
          Text(platform, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          const Spacer(),
          Text(username, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          const Icon(Icons.check_circle, color: AppColors.accent, size: 16),
        ],
      ),
    );
  }

  Widget _buildRecentGamesSection(BuildContext context) {
    final games = [
      {'name': 'Helldivers 2', 'rank': 'Almirante'},
      {'name': 'Valorant', 'rank': 'Platino III'},
      {'name': 'League of Legends', 'rank': 'Oro I'},
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Juegos y Rangos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        ...games.map((game) => Container(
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
              Text(game['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  game['rank']!,
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
        )),
      ],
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
      child: Text(
        label,
        style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }
}
