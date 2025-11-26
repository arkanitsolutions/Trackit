import 'package:equatable/equatable.dart';

abstract class ImportExportEvent extends Equatable {
  const ImportExportEvent();

  @override
  List<Object?> get props => [];
}

class ImportGoodreadsCsvEvent extends ImportExportEvent {
  final String filePath;

  const ImportGoodreadsCsvEvent(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class ExportToCsvEvent extends ImportExportEvent {
  const ExportToCsvEvent();
}

class ExportToJsonEvent extends ImportExportEvent {
  const ExportToJsonEvent();
}

class ImportFromJsonEvent extends ImportExportEvent {
  final String filePath;

  const ImportFromJsonEvent(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

