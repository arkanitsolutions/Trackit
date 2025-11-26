import 'package:equatable/equatable.dart';

class ImportResult extends Equatable {
  final int totalRecords;
  final int successfulImports;
  final int failedImports;
  final List<String> errors;

  const ImportResult({
    required this.totalRecords,
    required this.successfulImports,
    required this.failedImports,
    required this.errors,
  });

  bool get hasErrors => errors.isNotEmpty;
  bool get isFullySuccessful => failedImports == 0;

  @override
  List<Object?> get props => [totalRecords, successfulImports, failedImports, errors];
}

