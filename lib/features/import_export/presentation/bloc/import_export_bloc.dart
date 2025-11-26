import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/export_to_csv_usecase.dart';
import '../../domain/usecases/export_to_json_usecase.dart';
import '../../domain/usecases/import_from_json_usecase.dart';
import '../../domain/usecases/import_goodreads_csv_usecase.dart';
import 'import_export_event.dart';
import 'import_export_state.dart';

@injectable
class ImportExportBloc extends Bloc<ImportExportEvent, ImportExportState> {
  final ImportGoodreadsCsvUseCase importGoodreadsCsvUseCase;
  final ExportToCsvUseCase exportToCsvUseCase;
  final ExportToJsonUseCase exportToJsonUseCase;
  final ImportFromJsonUseCase importFromJsonUseCase;

  ImportExportBloc(
    this.importGoodreadsCsvUseCase,
    this.exportToCsvUseCase,
    this.exportToJsonUseCase,
    this.importFromJsonUseCase,
  ) : super(const ImportExportInitial()) {
    on<ImportGoodreadsCsvEvent>(_onImportGoodreadsCsv);
    on<ExportToCsvEvent>(_onExportToCsv);
    on<ExportToJsonEvent>(_onExportToJson);
    on<ImportFromJsonEvent>(_onImportFromJson);
  }

  Future<void> _onImportGoodreadsCsv(
    ImportGoodreadsCsvEvent event,
    Emitter<ImportExportState> emit,
  ) async {
    emit(const ImportExportLoading());
    final result = await importGoodreadsCsvUseCase(event.filePath);
    result.fold(
      (failure) => emit(ImportExportError(failure.message)),
      (importResult) => emit(ImportSuccess(importResult)),
    );
  }

  Future<void> _onExportToCsv(
    ExportToCsvEvent event,
    Emitter<ImportExportState> emit,
  ) async {
    emit(const ImportExportLoading());
    final result = await exportToCsvUseCase();
    result.fold(
      (failure) => emit(ImportExportError(failure.message)),
      (filePath) => emit(ExportSuccess(filePath, 'Books exported to CSV successfully')),
    );
  }

  Future<void> _onExportToJson(
    ExportToJsonEvent event,
    Emitter<ImportExportState> emit,
  ) async {
    emit(const ImportExportLoading());
    final result = await exportToJsonUseCase();
    result.fold(
      (failure) => emit(ImportExportError(failure.message)),
      (filePath) => emit(ExportSuccess(filePath, 'Data backed up successfully')),
    );
  }

  Future<void> _onImportFromJson(
    ImportFromJsonEvent event,
    Emitter<ImportExportState> emit,
  ) async {
    emit(const ImportExportLoading());
    final result = await importFromJsonUseCase(event.filePath);
    result.fold(
      (failure) => emit(ImportExportError(failure.message)),
      (importResult) => emit(ImportSuccess(importResult)),
    );
  }
}

