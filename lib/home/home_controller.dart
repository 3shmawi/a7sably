import 'package:flutter/foundation.dart';
import '../data/calculator_repository.dart';
import '../data/models/calculator_summary.dart';

enum SortMode {
  recent,
  alphabetical,
  favorites,
}

class HomeController extends ChangeNotifier {
  final CalculatorRepository _repository;

  List<CalculatorSummary> _all = [];
  String _query = '';
  SortMode _sortMode = SortMode.recent;
  bool _isLoading = false;

  HomeController(this._repository);

  List<CalculatorSummary> get all => _all;
  String get query => _query;
  SortMode get sortMode => _sortMode;
  bool get isLoading => _isLoading;

  List<CalculatorSummary> get filtered {
    // Create a mutable copy first
    var result = List<CalculatorSummary>.from(_all);

    // Filter by search query
    if (_query.isNotEmpty) {
      final lowerQuery = _query.toLowerCase();
      result = result.where((calc) {
        return calc.title.toLowerCase().contains(lowerQuery) ||
            calc.description.toLowerCase().contains(lowerQuery);
      }).toList();
    }

    // Sort
    switch (_sortMode) {
      case SortMode.recent:
        result.sort((a, b) => b.lastUsedAt.compareTo(a.lastUsedAt));
        break;
      case SortMode.alphabetical:
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SortMode.favorites:
        result.sort((a, b) {
          if (a.isFavorite == b.isFavorite) {
            return b.lastUsedAt.compareTo(a.lastUsedAt);
          }
          return a.isFavorite ? -1 : 1;
        });
        break;
    }

    return result;
  }

  Future<void> loadCalculators() async {
    _isLoading = true;
    notifyListeners();

    try {
      _all = await _repository.getAll();
    } catch (e) {
      debugPrint('Error loading calculators: $e');
      _all = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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
      await loadCalculators();
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
    }
  }

  Future<void> delete(String id) async {
    try {
      await _repository.delete(id);
      await loadCalculators();
    } catch (e) {
      debugPrint('Error deleting calculator: $e');
    }
  }

  Future<void> duplicate(String id) async {
    try {
      await _repository.duplicate(id);
      await loadCalculators();
    } catch (e) {
      debugPrint('Error duplicating calculator: $e');
    }
  }

  Future<void> updateLastUsed(String id) async {
    try {
      final calc = _all.firstWhere((c) => c.id == id);
      await _repository.update(calc.copyWith(lastUsedAt: DateTime.now()));
    } catch (e) {
      debugPrint('Error updating last used: $e');
    }
  }

  Future<void> setDefault(String id) async {
    try {
      await _repository.setDefault(id);
      await loadCalculators();
    } catch (e) {
      debugPrint('Error setting default: $e');
    }
  }

  Future<void> removeDefault(String id) async {
    try {
      final calc = _all.firstWhere((c) => c.id == id);
      await _repository.update(calc.copyWith(isDefault: false));
      await loadCalculators();
    } catch (e) {
      debugPrint('Error removing default: $e');
    }
  }
}
