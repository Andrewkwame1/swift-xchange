import 'package:flutter/foundation.dart';
import '../models/history_state.dart';
import '../models/conversion_record.dart';
import '../repositories/conversion_repository.dart';

class HistoryViewModel extends ChangeNotifier {
  final ConversionRepository _conversionRepository;

  HistoryState _state = const HistoryState();
  String _searchQuery = '';
  bool _isSearching = false;

  HistoryState get state => _state;
  String get searchQuery => _searchQuery;
  bool get isSearching => _isSearching;

  List<ConversionRecord> get filteredRecords {
    if (_searchQuery.isEmpty) return _state.records;
    return _state.records
        .where(
          (r) =>
              r.fromCurrency.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              r.toCurrency.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              r.amount.toString().contains(_searchQuery),
        )
        .toList();
  }

  HistoryViewModel({required this._conversionRepository}) {
    loadHistory();
  }

  void loadHistory() {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    final records = _conversionRepository.getAll();
    _state = _state.copyWith(records: records, isLoading: false);
    notifyListeners();
  }

  void toggleSearch() {
    _isSearching = !_isSearching;
    if (!_isSearching) {
      _searchQuery = '';
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> deleteRecord(String id) async {
    await _conversionRepository.delete(id);
    final updated = _state.records.where((r) => r.id != id).toList();
    _state = _state.copyWith(records: updated);
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _conversionRepository.clearAll();
    _state = _state.copyWith(records: []);
    notifyListeners();
  }
}
