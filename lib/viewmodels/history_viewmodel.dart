import 'package:flutter/material.dart';
import '../models/history_state.dart';
import '../repositories/conversion_repository.dart';

class HistoryViewModel extends ChangeNotifier {
  final ConversionRepository _conversionRepository;

  HistoryState _state = const HistoryState();

  HistoryState get state => _state;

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
