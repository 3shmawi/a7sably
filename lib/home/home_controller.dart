import 'package:flutter/foundation.dart';
import '../data/drift_calculator_repository.dart';
import '../data/models/calculator_summary.dart';

enum SortMode {
  recent,
  alphabetical,
  favorites,
}

class HomeController extends ChangeNotifier {
  final DriftCalculatorRepository _repository;

  String _query = '';
  SortMode _sortMode = SortMode.recent;

  HomeController(this._repository);

  String get query => _query;
  SortMode get sortMode => _sortMode;
  
  String get _sortModeString {
    switch (_sortMode) {
      case SortMode.recent:
        return 'recent';
      case SortMode.alphabetical:
        return 'alphabetical';
      case SortMode.favorites:
        return 'favorites';
    }
  }
  
  Stream<List<CalculatorSummary>> get calculatorsStream {
    return _repository.watchCalculators(
      query: _query.isEmpty ? null : _query,
      sortMode: _sortModeString,
    );
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setSortMode(SortMode mode) {
    _sortMode = mode;
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    try {
      await _repository.toggleFavorite(id);
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
    }
  }

  Future<void> delete(String id) async {
    try {
      await _repository.delete(id);
    } catch (e) {
      debugPrint('Error deleting calculator: $e');
    }
  }

  Future<void> duplicate(String id) async {
    try {
      await _repository.duplicate(id);
    } catch (e) {
      debugPrint('Error duplicating calculator: $e');
    }
  }

  Future<void> updateLastUsed(String id) async {
    try {
      await _repository.touchLastUsed(id);
    } catch (e) {
      debugPrint('Error updating last used: $e');
    }
  }

  Future<void> setDefault(String id) async {
    try {
      await _repository.setDefault(id);
    } catch (e) {
      debugPrint('Error setting default: $e');
    }
  }

  Future<void> removeDefault(String id) async {
    try {
      await _repository.clearDefault();
    } catch (e) {
      debugPrint('Error removing default: $e');
    }
  }
}
