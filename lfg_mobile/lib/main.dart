import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/network/api_client.dart';
import 'features/auth/presentation/pages/welcome_page.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/chat/data/repositories/chat_repository.dart';
import 'features/chat/presentation/bloc/chat_bloc.dart';
import 'features/matchmaking/data/repositories/matchmaking_repository.dart';
import 'features/matchmaking/presentation/bloc/matchmaking_bloc.dart';
import 'features/profile/data/repositories/profile_repository.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/matchmaking/presentation/pages/main_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  final apiClient = ApiClient();
  final matchmakingRepository = MatchmakingRepository(apiClient);
  final authRepository = AuthRepository(apiClient);
  final chatRepository = ChatRepository(apiClient);
  final profileRepository = ProfileRepository(apiClient);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: matchmakingRepository),
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: chatRepository),
        RepositoryProvider.value(value: profileRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(authRepository)..add(AppStarted()),
          ),
          BlocProvider(
            create: (context) => MatchmakingBloc(matchmakingRepository)..add(FetchMatchesEvent()),
          ),
          BlocProvider(
            create: (context) => ChatBloc(chatRepository),
          ),
          BlocProvider(
            create: (context) => ProfileBloc(
              repository: profileRepository,
              authBloc: context.read<AuthBloc>(),
            ),
          ),
        ],
        child: const LFGApp(),
      ),
    ),
  );
}

class LFGApp extends StatelessWidget {
  const LFGApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LFG Match',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is Authenticated) {
            return const MainScreen();
          }
          return const WelcomePage();
        },
      ),
    );
  }
}
