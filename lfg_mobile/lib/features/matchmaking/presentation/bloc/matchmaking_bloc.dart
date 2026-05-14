import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/match_model.dart';
import '../../data/repositories/matchmaking_repository.dart';

// --- Events ---
abstract class MatchmakingEvent {}

class FetchMatchesEvent extends MatchmakingEvent {
  final String? game;
  FetchMatchesEvent({this.game});
}

class CreateMatchEvent extends MatchmakingEvent {
  final MatchModel match;
  CreateMatchEvent(this.match);
}

class JoinMatchEvent extends MatchmakingEvent {
  final String matchId;
  final String userId;
  JoinMatchEvent(this.matchId, this.userId);
}

class FinishMatchEvent extends MatchmakingEvent {
  final String matchId;
  FinishMatchEvent(this.matchId);
}

class DeleteMatchEvent extends MatchmakingEvent {
  final String matchId;
  DeleteMatchEvent(this.matchId);
}

// --- States ---
abstract class MatchmakingState {}

class MatchmakingInitial extends MatchmakingState {}
class MatchmakingLoading extends MatchmakingState {}
class MatchmakingLoaded extends MatchmakingState {
  final List<MatchModel> matches;
  MatchmakingLoaded(this.matches);
}
class MatchmakingError extends MatchmakingState {
  final String message;
  MatchmakingError(this.message);
}

// --- Bloc ---
class MatchmakingBloc extends Bloc<MatchmakingEvent, MatchmakingState> {
  final MatchmakingRepository repository;

  MatchmakingBloc(this.repository) : super(MatchmakingInitial()) {
    on<FetchMatchesEvent>((event, emit) async {
      emit(MatchmakingLoading());
      try {
        final matches = await repository.getActiveMatches(game: event.game);
        emit(MatchmakingLoaded(matches));
      } catch (e) {
        emit(MatchmakingError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<CreateMatchEvent>((event, emit) async {
      try {
        await repository.createMatch(event.match);
        add(FetchMatchesEvent()); // Refresh list
      } catch (e) {
        emit(MatchmakingError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<JoinMatchEvent>((event, emit) async {
      try {
        await repository.joinMatch(event.matchId, event.userId);
        add(FetchMatchesEvent()); // Refresh list to show updated player count
      } catch (e) {
        emit(MatchmakingError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<FinishMatchEvent>((event, emit) async {
      try {
        await repository.finishMatch(event.matchId);
        add(FetchMatchesEvent()); // Refresh list
      } catch (e) {
        emit(MatchmakingError(e.toString().replaceAll('Exception: ', '')));
      }
    });

    on<DeleteMatchEvent>((event, emit) async {
      try {
        await repository.deleteMatch(event.matchId);
        add(FetchMatchesEvent()); // Refresh list
      } catch (e) {
        emit(MatchmakingError(e.toString().replaceAll('Exception: ', '')));
      }
    });
  }
}
