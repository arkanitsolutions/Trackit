import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/get_all_challenges_usecase.dart';
import '../../domain/usecases/get_active_challenges_usecase.dart';
import '../../domain/usecases/create_challenge_usecase.dart';
import '../../domain/usecases/update_challenge_usecase.dart';
import '../../domain/usecases/delete_challenge_usecase.dart';
import '../../domain/repositories/i_challenge_repository.dart';
import 'challenges_event.dart';
import 'challenges_state.dart';

@injectable
class ChallengesBloc extends Bloc<ChallengesEvent, ChallengesState> {
  final GetAllChallengesUseCase _getAllChallengesUseCase;
  final GetActiveChallengesUseCase _getActiveChallengesUseCase;
  final CreateChallengeUseCase _createChallengeUseCase;
  final UpdateChallengeUseCase _updateChallengeUseCase;
  final DeleteChallengeUseCase _deleteChallengeUseCase;
  final IChallengeRepository _repository;

  ChallengesBloc(
    this._getAllChallengesUseCase,
    this._getActiveChallengesUseCase,
    this._createChallengeUseCase,
    this._updateChallengeUseCase,
    this._deleteChallengeUseCase,
    this._repository,
  ) : super(const ChallengesInitial()) {
    on<LoadChallengesEvent>(_onLoadChallenges);
    on<LoadActiveChallengesEvent>(_onLoadActiveChallenges);
    on<CreateChallengeEvent>(_onCreateChallenge);
    on<UpdateChallengeEvent>(_onUpdateChallenge);
    on<DeleteChallengeEvent>(_onDeleteChallenge);
    on<AddBookToChallengeEvent>(_onAddBookToChallenge);
  }

  Future<void> _onLoadChallenges(
    LoadChallengesEvent event,
    Emitter<ChallengesState> emit,
  ) async {
    emit(const ChallengesLoading());
    
    final result = await _getAllChallengesUseCase();
    
    result.fold(
      (failure) => emit(ChallengesError(failure.message)),
      (challenges) => emit(ChallengesLoaded(challenges)),
    );
  }

  Future<void> _onLoadActiveChallenges(
    LoadActiveChallengesEvent event,
    Emitter<ChallengesState> emit,
  ) async {
    emit(const ChallengesLoading());
    
    final result = await _getActiveChallengesUseCase();
    
    result.fold(
      (failure) => emit(ChallengesError(failure.message)),
      (challenges) => emit(ChallengesLoaded(challenges)),
    );
  }

  Future<void> _onCreateChallenge(
    CreateChallengeEvent event,
    Emitter<ChallengesState> emit,
  ) async {
    final result = await _createChallengeUseCase(event.challenge);
    
    await result.fold(
      (failure) async => emit(ChallengesError(failure.message)),
      (_) async {
        emit(const ChallengeCreated());
        // Reload challenges
        add(const LoadChallengesEvent());
      },
    );
  }

  Future<void> _onUpdateChallenge(
    UpdateChallengeEvent event,
    Emitter<ChallengesState> emit,
  ) async {
    final result = await _updateChallengeUseCase(event.challenge);
    
    await result.fold(
      (failure) async => emit(ChallengesError(failure.message)),
      (_) async {
        emit(const ChallengeUpdated());
        // Reload challenges
        add(const LoadChallengesEvent());
      },
    );
  }

  Future<void> _onDeleteChallenge(
    DeleteChallengeEvent event,
    Emitter<ChallengesState> emit,
  ) async {
    final result = await _deleteChallengeUseCase(event.challengeId);
    
    await result.fold(
      (failure) async => emit(ChallengesError(failure.message)),
      (_) async {
        emit(const ChallengeDeleted());
        // Reload challenges
        add(const LoadChallengesEvent());
      },
    );
  }

  Future<void> _onAddBookToChallenge(
    AddBookToChallengeEvent event,
    Emitter<ChallengesState> emit,
  ) async {
    final result = await _repository.addBookToChallenge(
      event.challengeId,
      event.bookId,
    );
    
    await result.fold(
      (failure) async => emit(ChallengesError(failure.message)),
      (_) async {
        // Reload challenges to reflect updated counts
        add(const LoadChallengesEvent());
      },
    );
  }
}

