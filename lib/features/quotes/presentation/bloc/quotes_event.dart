import 'package:equatable/equatable.dart';
import '../../domain/entities/quote.dart';

abstract class QuotesEvent extends Equatable {
  const QuotesEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllQuotes extends QuotesEvent {}

class LoadQuotesByMediaId extends QuotesEvent {
  final String mediaId;

  const LoadQuotesByMediaId(this.mediaId);

  @override
  List<Object?> get props => [mediaId];
}

class LoadFavoriteQuotes extends QuotesEvent {}

class CreateQuote extends QuotesEvent {
  final Quote quote;

  const CreateQuote(this.quote);

  @override
  List<Object?> get props => [quote];
}

class UpdateQuote extends QuotesEvent {
  final Quote quote;

  const UpdateQuote(this.quote);

  @override
  List<Object?> get props => [quote];
}

class DeleteQuote extends QuotesEvent {
  final String id;

  const DeleteQuote(this.id);

  @override
  List<Object?> get props => [id];
}

class ToggleFavorite extends QuotesEvent {
  final Quote quote;

  const ToggleFavorite(this.quote);

  @override
  List<Object?> get props => [quote];
}

class SearchQuotes extends QuotesEvent {
  final String query;

  const SearchQuotes(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterByTag extends QuotesEvent {
  final String tag;

  const FilterByTag(this.tag);

  @override
  List<Object?> get props => [tag];
}

