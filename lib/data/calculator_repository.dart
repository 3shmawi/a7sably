import 'models/calculator_summary.dart';
import 'models/run_session_summary.dart';
import '../templates/calculator_template.dart';

/// Repository interface for calculator operations
abstract class CalculatorRepository {
  /// Get all calculators
  Future<List<CalculatorSummary>> getAll();

  /// Get a calculator by ID
  Future<CalculatorSummary?> getById(String id);

  /// Get the default calculator (if any)
  Future<CalculatorSummary?> getDefault();

  /// Set a calculator as default (unsets previous default)
  Future<void> setDefault(String id);

  /// Add calculator from template
  /// If setAsDefault is true, sets this as the default calculator
  Future<CalculatorSummary> addFromTemplate(
    CalculatorTemplate template, {
    bool setAsDefault = false,
  });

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

  /// Add calculator from inline JSON
  /// [jsonInline] - The JSON string content
  /// [iconName] - Icon name for the calculator
  /// [setAsDefault] - Whether to set as default calculator
  Future<CalculatorSummary> addInlineCalculator({
    required String jsonInline,
    required String iconName,
    bool setAsDefault = false,
  });

  /// Get the JSON content for a calculator (either from asset or inline)
  Future<String> getJsonById(String id);

  // --- History Methods ---

  /// Watch run sessions for a specific calculator (ordered by createdAt DESC)
  Stream<List<RunSessionSummary>> watchRunsForCalculator(String calculatorId);

  /// Get a specific run session by ID
  Future<RunSessionSummary?> getRunById(String runId);

  /// Delete a single run session
  Future<void> deleteRun(String runId);

  /// Clear all run sessions for a specific calculator
  Future<void> clearRunsForCalculator(String calculatorId);
}
