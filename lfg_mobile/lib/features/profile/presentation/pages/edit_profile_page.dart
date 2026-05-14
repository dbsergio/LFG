import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/user_model.dart';
import '../bloc/profile_bloc.dart';

class EditProfilePage extends StatefulWidget {
  final UserModel user;

  const EditProfilePage({super.key, required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _bioController;
  late List<String> _tags;
  late Map<String, String> _socialAccounts;

  @override
  void initState() {
    super.initState();
    _bioController = TextEditingController(text: widget.user.bio);
    _tags = List<String>.from(widget.user.personalityTags);
    _socialAccounts = Map<String, String>.from(widget.user.socialAccounts);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Perfil actualizado'), backgroundColor: AppColors.accent),
          );
          Navigator.pop(context);
        } else if (state is ProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Editar Perfil'),
          actions: [
            IconButton(
              icon: const Icon(Icons.check, color: AppColors.accent),
              onPressed: _saveProfile,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Sobre mí'),
              const SizedBox(height: 12),
              TextField(
                controller: _bioController,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Cuéntale al mundo quién eres...',
                  hintStyle: const TextStyle(color: Colors.white24),
                  fillColor: AppColors.surface,
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('Etiquetas'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ..._tags.map((tag) => Chip(
                    label: Text(tag, style: const TextStyle(color: Colors.white)),
                    backgroundColor: AppColors.primary.withOpacity(0.3),
                    onDeleted: () => setState(() => _tags.remove(tag)),
                  )),
                  ActionChip(
                    label: const Icon(Icons.add, size: 20, color: Colors.white),
                    backgroundColor: Colors.white10,
                    onPressed: _showAddTagDialog,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('Redes Sociales'),
              const SizedBox(height: 12),
              _buildSocialInput('Discord', Icons.discord),
              const SizedBox(height: 12),
              _buildSocialInput('Steam', Icons.games),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white));
  }

  Widget _buildSocialInput(String platform, IconData icon) {
    return TextField(
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: platform,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        prefixIcon: Icon(icon, color: AppColors.primary),
        fillColor: AppColors.surface,
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      onChanged: (value) => _socialAccounts[platform] = value,
      controller: TextEditingController(text: _socialAccounts[platform]),
    );
  }

  void _showAddTagDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva Etiqueta'),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'Ej: Chill, Tryhard...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() => _tags.add(controller.text));
                Navigator.pop(context);
              }
            },
            child: const Text('Añadir'),
          ),
        ],
      ),
    );
  }

  void _saveProfile() {
    final updatedUser = widget.user.copyWith(
      bio: _bioController.text,
      personalityTags: _tags,
      socialAccounts: _socialAccounts,
    );
    context.read<ProfileBloc>().add(UpdateProfileRequested(updatedUser));
  }
}
