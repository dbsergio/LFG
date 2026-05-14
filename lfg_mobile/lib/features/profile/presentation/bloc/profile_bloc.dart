import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/profile_repository.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../matchmaking/data/models/match_model.dart';

// Events
abstract class ProfileEvent {}

class UpdateProfileRequested extends ProfileEvent {
  final UserModel user;
  UpdateProfileRequested(this.user);
}

class FetchMatchHistory extends ProfileEvent {
  final String userId;
  FetchMatchHistory(this.userId);
}

// States
abstract class ProfileState {}

class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}
class ProfileSuccess extends ProfileState {
  final UserModel user;
  ProfileSuccess(this.user);
}
class MatchHistoryLoaded extends ProfileState {
  final List<MatchModel> history;
  MatchHistoryLoaded(this.history);
}
class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}

// Bloc
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository repository;
  final AuthBloc authBloc;

  ProfileBloc({
    required this.repository,
    required this.authBloc,
  }) : super(ProfileInitial()) {
    on<UpdateProfileRequested>((event, emit) async {
      emit(ProfileLoading());
      try {
        final updatedUser = await repository.updateProfile(event.user.id, event.user);
        
        // Very important: update AuthBloc state so the global user is updated
        authBloc.add(UpdateAuthUser(updatedUser));
        
        emit(ProfileSuccess(updatedUser));
      } catch (e) {
        emit(ProfileError(e.toString()));
      }
    });

    on<FetchMatchHistory>((event, emit) async {
      emit(ProfileLoading());
      try {
        final history = await repository.getMatchHistory(event.userId);
        emit(MatchHistoryLoaded(history));
      } catch (e) {
        emit(ProfileError(e.toString()));
      }
    });
  }
}
