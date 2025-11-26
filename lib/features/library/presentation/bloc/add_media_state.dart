import 'package:equatable/equatable.dart';
import '../../domain/entities/media_item.dart';

abstract class AddMediaState extends Equatable {
  const AddMediaState();

  @override
  List<Object?> get props => [];
}

class AddMediaInitial extends AddMediaState {}

class AddMediaSearching extends AddMediaState {}

class AddMediaSearchResults extends AddMediaState {
  final List<MediaItem> results;

  const AddMediaSearchResults(this.results);

  @override
  List<Object?> get props => [results];
}

class AddMediaError extends AddMediaState {
  final String message;

  const AddMediaError(this.message);

  @override
  List<Object?> get props => [message];
}

