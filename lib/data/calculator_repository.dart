import 'models/calculator_summary.dart';

/// Repository interface for calculator operations
abstract class CalculatorRepository {
  /// Get all calculators
  Future<List<CalculatorSummary>> getAll();

  /// Get a calculator by ID
  Future<CalculatorSummary?> getById(String id);

  /// Toggle favorite status
  Future<void> toggleFavorite(String id);

  /// Delete a calculator
  Future<void> delete(String id);

  /// Duplicate a calculator
  Future<CalculatorSummary> duplicate(String id);

  /// Create a new calculator
  Future<CalculatorSummary> create(CalculatorSummary calculator);

  /// Update a calculator
  Future<void> update(CalculatorSummary calculator);
}
