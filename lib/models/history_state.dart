import '../models/conversion_record.dart';

class HistoryState {
  final List<ConversionRecord> records;
  final bool isLoading;

  const HistoryState({
    this.records = const [],
    this.isLoading = false,
  });

  bool get isEmpty => records.isEmpty;

  HistoryState copyWith({
    List<ConversionRecord>? records,
    bool? isLoading,
  }) {
    return HistoryState(
      records: records ?? this.records,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
