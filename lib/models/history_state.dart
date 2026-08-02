import '../models/conversion_record.dart';

/// Immutable state for the History screen. Note there is no search field here
/// — that lives in HistoryViewModel, because a filter is transient UI state
/// rather than part of the stored data.
class HistoryState {
  final List<ConversionRecord> records;
  final bool isLoading;

  const HistoryState({this.records = const [], this.isLoading = false});

  // Derived rather than stored, so it cannot contradict `records`.
  bool get isEmpty => records.isEmpty;

  HistoryState copyWith({List<ConversionRecord>? records, bool? isLoading}) {
    return HistoryState(
      records: records ?? this.records,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
