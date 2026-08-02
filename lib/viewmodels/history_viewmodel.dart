import 'package:flutter/foundation.dart';
import '../models/history_state.dart';
import '../models/conversion_record.dart';
import '../repositories/conversion_repository.dart';

/// Drives the History screen. Search state is kept separate from [HistoryState]
/// because it is transient UI concern — clearing a search must not touch the
/// stored records, and a filter should never be persisted.
class HistoryViewModel extends ChangeNotifier {
  final ConversionRepository _conversionRepository;

  HistoryState _state = const HistoryState();
  String _searchQuery = '';
  bool _isSearching = false;

  HistoryState get state => _state;
  String get searchQuery => _searchQuery;
  bool get isSearching => _isSearching;

  // Filtering is derived on read rather than stored, so the full record list
  // stays intact and clearing the query needs no reload from disk.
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

  // Re-invoked by MainNavigation each time the History tab is selected, so a
  // conversion saved on the Converter screen appears without the two screens
  // needing any direct reference to each other.
  void loadHistory() {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    final records = _conversionRepository.getAll();
    _state = _state.copyWith(records: records, isLoading: false);
    notifyListeners();
  }

  // Closing the search bar also clears the query, otherwise reopening it
  // would silently re-apply a filter the user had visually dismissed.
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

  // Removes from the in-memory list as well as disk, rather than reloading
  // everything. The swipe animation has already removed the row visually, so
  // a full reload here would cause a visible flicker.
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
