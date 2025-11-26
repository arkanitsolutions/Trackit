import 'package:equatable/equatable.dart';

abstract class RecommendationsEvent extends Equatable {
  const RecommendationsEvent();

  @override
  List<Object?> get props => [];
}

class LoadRecommendations extends RecommendationsEvent {
  final int limit;

  const LoadRecommendations({this.limit = 10});

  @override
  List<Object?> get props => [limit];
}

