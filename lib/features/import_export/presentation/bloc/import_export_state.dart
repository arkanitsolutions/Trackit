import 'package:equatable/equatable.dart';
import '../../domain/entities/import_result.dart';

abstract class ImportExportState extends Equatable {
  const ImportExportState();

  @override
  List<Object?> get props => [];
}

class ImportExportInitial extends ImportExportState {
  const ImportExportInitial();
}

class ImportExportLoading extends ImportExportState {
  const ImportExportLoading();
}

class ImportSuccess extends ImportExportState {
  final ImportResult result;

  const ImportSuccess(this.result);

  @override
  List<Object?> get props => [result];
}

class ExportSuccess extends ImportExportState {
  final String filePath;
  final String message;

  const ExportSuccess(this.filePath, this.message);

  @override
  List<Object?> get props => [filePath, message];
}

class ImportExportError extends ImportExportState {
  final String message;

  const ImportExportError(this.message);

  @override
  List<Object?> get props => [message];
}

