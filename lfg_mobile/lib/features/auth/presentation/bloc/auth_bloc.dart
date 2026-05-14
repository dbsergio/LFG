import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../../../core/services/session_service.dart';

// --- Events ---
abstract class AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  LoginRequested(this.email, this.password);
}

class SignupRequested extends AuthEvent {
  final String username;
  final String email;
  final String password;
  SignupRequested(this.username, this.email, this.password);
}

class LogoutRequested extends AuthEvent {}

class UpdateAuthUser extends AuthEvent {
  final UserModel user;
  UpdateAuthUser(this.user);
}

class AppStarted extends AuthEvent {}

// --- States ---
abstract class AuthState {}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class Authenticated extends AuthState {
  final UserModel user;
  Authenticated(this.user);
}
class Unauthenticated extends AuthState {}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;
  final SessionService sessionService = SessionService();

  AuthBloc(this.repository) : super(AuthInitial()) {
    on<AppStarted>((event, emit) async {
      final user = await sessionService.getUser();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    });

    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final data = await repository.login(event.email, event.password);
        print(">>> [LOGIN] Datos recibidos: $data");
        final user = UserModel.fromJson(data['user']);
        await sessionService.saveUser(user);
        emit(Authenticated(user));
      } catch (e) {
        print(">>> [LOGIN] Error: $e");
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<SignupRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final data = await repository.signup(event.username, event.email, event.password);
        print(">>> [SIGNUP] Datos recibidos: $data");
        final user = UserModel.fromJson(data['user']);
        await sessionService.saveUser(user);
        emit(Authenticated(user));
      } catch (e) {
        print(">>> [SIGNUP] Error: $e");
        emit(AuthError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<LogoutRequested>((event, emit) async {
      await sessionService.clearSession();
      emit(Unauthenticated());
    });

    on<UpdateAuthUser>((event, emit) {
      emit(Authenticated(event.user));
    });
  }
}
