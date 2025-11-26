import 'package:equatable/equatable.dart';
import '../../domain/entities/quote.dart';

abstract class QuotesState extends Equatable {
  const QuotesState();

  @override
  List<Object?> get props => [];
}

class QuotesInitial extends QuotesState {}

class QuotesLoading extends QuotesState {}

class QuotesLoaded extends QuotesState {
  final List<Quote> quotes;

  const QuotesLoaded(this.quotes);

  @override
  List<Object?> get props => [quotes];
}

class QuoteCreated extends QuotesState {
  final Quote quote;

  const QuoteCreated(this.quote);

  @override
  List<Object?> get props => [quote];
}

class QuoteUpdated extends QuotesState {
  final Quote quote;

  const QuoteUpdated(this.quote);

  @override
  List<Object?> get props => [quote];
}

class QuoteDeleted extends QuotesState {}

class QuotesError extends QuotesState {
  final String message;

  const QuotesError(this.message);

  @override
  List<Object?> get props => [message];
}

