import 'package:equatable/equatable.dart';
import '../../domain/entities/series.dart';

abstract class SeriesState extends Equatable {
  const SeriesState();

  @override
  List<Object?> get props => [];
}

class SeriesInitial extends SeriesState {}

class SeriesLoading extends SeriesState {}

class SeriesLoaded extends SeriesState {
  final List<Series> seriesList;

  const SeriesLoaded(this.seriesList);

  @override
  List<Object?> get props => [seriesList];
}

class SeriesError extends SeriesState {
  final String message;

  const SeriesError(this.message);

  @override
  List<Object?> get props => [message];
}

class SeriesOperationSuccess extends SeriesState {
  final String message;

  const SeriesOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

