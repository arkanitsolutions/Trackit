import 'package:equatable/equatable.dart';
import '../../domain/entities/recommendation.dart';

abstract class RecommendationsState extends Equatable {
  const RecommendationsState();

  @override
  List<Object?> get props => [];
}

class RecommendationsInitial extends RecommendationsState {}

class RecommendationsLoading extends RecommendationsState {}

class RecommendationsLoaded extends RecommendationsState {
  final List<Recommendation> recommendations;

  const RecommendationsLoaded(this.recommendations);

  @override
  List<Object?> get props => [recommendations];
}

class RecommendationsError extends RecommendationsState {
  final String message;

  const RecommendationsError(this.message);

  @override
  List<Object?> get props => [message];
}

