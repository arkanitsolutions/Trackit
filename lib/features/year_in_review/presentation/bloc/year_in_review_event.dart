import 'package:equatable/equatable.dart';

abstract class YearInReviewEvent extends Equatable {
  const YearInReviewEvent();

  @override
  List<Object?> get props => [];
}

class LoadYearInReviewEvent extends YearInReviewEvent {
  final int year;

  const LoadYearInReviewEvent(this.year);

  @override
  List<Object?> get props => [year];
}

class RefreshYearInReviewEvent extends YearInReviewEvent {
  final int year;

  const RefreshYearInReviewEvent(this.year);

  @override
  List<Object?> get props => [year];
}

class LoadAvailableYearsEvent extends YearInReviewEvent {
  const LoadAvailableYearsEvent();
}

