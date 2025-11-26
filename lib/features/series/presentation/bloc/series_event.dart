import 'package:equatable/equatable.dart';
import '../../domain/entities/series.dart';

abstract class SeriesEvent extends Equatable {
  const SeriesEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllSeries extends SeriesEvent {}

class CreateSeries extends SeriesEvent {
  final Series series;

  const CreateSeries(this.series);

  @override
  List<Object?> get props => [series];
}

class UpdateSeries extends SeriesEvent {
  final Series series;

  const UpdateSeries(this.series);

  @override
  List<Object?> get props => [series];
}

class DeleteSeries extends SeriesEvent {
  final String id;

  const DeleteSeries(this.id);

  @override
  List<Object?> get props => [id];
}

class AddBookToSeries extends SeriesEvent {
  final String seriesId;
  final String bookId;

  const AddBookToSeries(this.seriesId, this.bookId);

  @override
  List<Object?> get props => [seriesId, bookId];
}

class RemoveBookFromSeries extends SeriesEvent {
  final String seriesId;
  final String bookId;

  const RemoveBookFromSeries(this.seriesId, this.bookId);

  @override
  List<Object?> get props => [seriesId, bookId];
}

class SearchSeries extends SeriesEvent {
  final String query;

  const SearchSeries(this.query);

  @override
  List<Object?> get props => [query];
}

