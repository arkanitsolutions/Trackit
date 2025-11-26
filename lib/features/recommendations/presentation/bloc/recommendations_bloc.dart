import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/get_recommendations_usecase.dart';
import 'recommendations_event.dart';
import 'recommendations_state.dart';

@injectable
class RecommendationsBloc extends Bloc<RecommendationsEvent, RecommendationsState> {
  final GetRecommendationsUseCase getRecommendationsUseCase;

  RecommendationsBloc(this.getRecommendationsUseCase) : super(RecommendationsInitial()) {
    on<LoadRecommendations>(_onLoadRecommendations);
  }

  Future<void> _onLoadRecommendations(
    LoadRecommendations event,
    Emitter<RecommendationsState> emit,
  ) async {
    emit(RecommendationsLoading());

    final result = await getRecommendationsUseCase(limit: event.limit);

    result.fold(
      (failure) => emit(RecommendationsError(failure.message)),
      (recommendations) => emit(RecommendationsLoaded(recommendations)),
    );
  }
}

