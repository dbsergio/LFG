import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/match_model.dart';
import '../bloc/matchmaking_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class CreateMatchPage extends StatefulWidget {
  const CreateMatchPage({super.key});

  @override
  State<CreateMatchPage> createState() => _CreateMatchPageState();
}

class _CreateMatchPageState extends State<CreateMatchPage> {
  final _formKey = GlobalKey<FormState>();
  String _selectedGame = 'Valorant';
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();
  int _maxPlayers = 5;

  final List<String> _games = ['Valorant', 'League of Legends', 'Helldivers 2', 'Warzone', 'Counter-Strike 2'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Anuncio LFG'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('¿A qué vamos a jugar?', style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedGame,
                dropdownColor: AppColors.surface,
                decoration: const InputDecoration(filled: true),
                items: _games.map((game) => DropdownMenuItem(value: game, child: Text(game))).toList(),
                onChanged: (val) => setState(() => _selectedGame = val!),
              ),
              const SizedBox(height: 24),
              const Text('Descripción de la partida', style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Ej: Busco gente chill para subir a Platino. Tengo micro.',
                ),
                validator: (val) => val == null || val.isEmpty ? 'Por favor escribe algo' : null,
              ),
              const SizedBox(height: 24),
              const Text('Etiquetas (separadas por comas)', style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tagsController,
                decoration: const InputDecoration(
                  hintText: 'Ej: Chill, Mic On, Tryhard',
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Máximo de jugadores:', style: TextStyle(color: AppColors.textSecondary)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: AppColors.primary),
                        onPressed: () => setState(() => _maxPlayers = _maxPlayers > 2 ? _maxPlayers - 1 : 2),
                      ),
                      Text('$_maxPlayers', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                        onPressed: () => setState(() => _maxPlayers = _maxPlayers < 10 ? _maxPlayers + 1 : 10),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 56)),
                child: const Text('PUBLICAR PARTIDA'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final tags = _tagsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      
      final authState = context.read<AuthBloc>().state;
      if (authState is! Authenticated) return;

      final newMatch = MatchModel(
        creatorId: authState.user.id,
        game: _selectedGame,
        description: _descriptionController.text,
        tags: tags,
        participantIds: [authState.user.id],
        maxPlayers: _maxPlayers,
        active: true,
      );

      context.read<MatchmakingBloc>().add(CreateMatchEvent(newMatch));
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Partida publicada con éxito!'),
          backgroundColor: AppColors.accent,
        ),
      );
    }
  }
}
