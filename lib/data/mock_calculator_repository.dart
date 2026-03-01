import 'calculator_repository.dart';
import 'models/calculator_summary.dart';
import 'models/run_session_summary.dart';
import '../templates/calculator_template.dart';

/// Mock repository for development
class MockCalculatorRepository implements CalculatorRepository {
  // Start with empty list for first-time experience
  // Set to _createMockData() for testing with populated data
  final List<CalculatorSummary> _calculators = [];

  @override
  Future<List<CalculatorSummary>> getAll() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_calculators);
  }

  @override
  Future<CalculatorSummary?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      return _calculators.firstWhere((calc) => calc.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<CalculatorSummary?> getDefault() async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      return _calculators.firstWhere((calc) => calc.isDefault);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> setDefault(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    
    // First, unset any existing default
    for (var i = 0; i < _calculators.length; i++) {
      if (_calculators[i].isDefault) {
        _calculators[i] = _calculators[i].copyWith(isDefault: false);
      }
    }
    
    // Then set the new default
    final index = _calculators.indexWhere((calc) => calc.id == id);
    if (index != -1) {
      _calculators[index] = _calculators[index].copyWith(isDefault: true);
    }
  }

  @override
  Future<CalculatorSummary> addFromTemplate(
    CalculatorTemplate template, {
    bool setAsDefault = false,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    
    final now = DateTime.now();
    final newCalculator = CalculatorSummary(
      id: '${template.templateId}_${now.millisecondsSinceEpoch}',
      title: template.title,
      description: template.description,
      icon: template.icon,
      isFavorite: false,
      isDefault: setAsDefault,
      jsonAssetPath: template.jsonAssetPath,
      createdAt: now,
      lastUsedAt: now,
      version: 'v1',
      status: 'published',
    );

    // If setting as default, unset any existing default
    if (setAsDefault) {
      for (var i = 0; i < _calculators.length; i++) {
        if (_calculators[i].isDefault) {
          _calculators[i] = _calculators[i].copyWith(isDefault: false);
        }
      }
    }

    _calculators.insert(0, newCalculator);
    return newCalculator;
  }

  @override
  Future<void> toggleFavorite(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _calculators.indexWhere((calc) => calc.id == id);
    if (index != -1) {
      _calculators[index] = _calculators[index].copyWith(
        isFavorite: !_calculators[index].isFavorite,
      );
    }
  }

  @override
  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _calculators.removeWhere((calc) => calc.id == id);
  }

  @override
  Future<CalculatorSummary> duplicate(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final original = await getById(id);
    if (original == null) {
      throw Exception('Calculator not found');
    }

    final duplicate = CalculatorSummary(
      id: '${original.id}_copy_${DateTime.now().millisecondsSinceEpoch}',
      title: '${original.title} (Copy)',
      description: original.description,
      icon: original.icon,
      isFavorite: false,
      isDefault: false,
      jsonAssetPath: original.jsonAssetPath,
      createdAt: DateTime.now(),
      lastUsedAt: DateTime.now(),
      version: original.version,
      status: 'draft',
    );

    _calculators.insert(0, duplicate);
    return duplicate;
  }

  @override
  Future<CalculatorSummary> create(CalculatorSummary calculator) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _calculators.insert(0, calculator);
    return calculator;
  }

  @override
  Future<void> update(CalculatorSummary calculator) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _calculators.indexWhere((calc) => calc.id == calculator.id);
    if (index != -1) {
      _calculators[index] = calculator;
    }
  }

  // Kept for reference if you want to populate with mock data for testing
  // ignore: unused_element
  static List<CalculatorSummary> _createMockData() {
    final now = DateTime.now();

    return [
      CalculatorSummary(
        id: 'avg_calc',
        title: 'Average Calculator',
        description: 'Calculate the average of two numbers quickly',
        icon: '📊',
        isFavorite: true,
        isDefault: false,
        jsonAssetPath: 'assets/forms/average_calc.json',
        createdAt: now.subtract(const Duration(days: 30)),
        lastUsedAt: now.subtract(const Duration(hours: 2)),
        version: 'v1',
        status: 'published',
      ),
      CalculatorSummary(
        id: 'transport_fare',
        title: 'حاسبة أجرة المواصلات',
        description: 'احسب العجز والزيادة في الأجرة وعدد الركاب',
        icon: '🚌',
        isFavorite: true,
        isDefault: true, // This is the default calculator
        jsonAssetPath: 'assets/forms/transport_fare_calc_v2.json',
        createdAt: now.subtract(const Duration(days: 7)),
        lastUsedAt: now.subtract(const Duration(minutes: 30)),
        version: 'v2',
        status: 'published',
      ),
      CalculatorSummary(
        id: 'breakfast_split',
        title: 'Breakfast Splitter',
        description: 'Split breakfast costs among friends fairly',
        icon: '🍳',
        isFavorite: false,
        isDefault: false,
        jsonAssetPath: 'assets/forms/average_calc.json', // Reuse for now
        createdAt: now.subtract(const Duration(days: 14)),
        lastUsedAt: now.subtract(const Duration(days: 1)),
        version: 'v1',
        status: 'published',
      ),
      CalculatorSummary(
        id: 'discount_calc',
        title: 'Discount Calculator',
        description: 'Calculate final price after discount percentage',
        icon: '🏷️',
        isFavorite: false,
        isDefault: false,
        jsonAssetPath: 'assets/forms/average_calc.json', // Reuse for now
        createdAt: now.subtract(const Duration(days: 21)),
        lastUsedAt: now.subtract(const Duration(days: 3)),
        version: 'v1',
        status: 'published',
      ),
      CalculatorSummary(
        id: 'loan_eligibility',
        title: 'Loan Eligibility',
        description: 'Check if you qualify for a loan based on income and expenses',
        icon: '💰',
        isFavorite: true,
        isDefault: false,
        jsonAssetPath: 'assets/forms/average_calc.json', // Reuse for now
        createdAt: now.subtract(const Duration(days: 45)),
        lastUsedAt: now.subtract(const Duration(days: 7)),
        version: 'v1',
        status: 'published',
      ),
      CalculatorSummary(
        id: 'bmi_calc',
        title: 'BMI Calculator',
        description: 'Calculate your Body Mass Index and health category',
        icon: '⚖️',
        isFavorite: false,
        isDefault: false,
        jsonAssetPath: 'assets/forms/average_calc.json', // Reuse for now
        createdAt: now.subtract(const Duration(days: 60)),
        lastUsedAt: now.subtract(const Duration(days: 15)),
        version: 'v1',
        status: 'published',
      ),
      CalculatorSummary(
        id: 'currency_converter',
        title: 'Currency Converter',
        description: 'Convert between different currencies (static rates)',
        icon: '💱',
        isFavorite: false,
        isDefault: false,
        jsonAssetPath: 'assets/forms/average_calc.json', // Reuse for now
        createdAt: now.subtract(const Duration(days: 90)),
        lastUsedAt: now.subtract(const Duration(days: 30)),
        version: 'v1',
        status: 'draft',
      ),
      CalculatorSummary(
        id: 'fuel_cost_split',
        title: 'Fuel Cost Split',
        description: 'Split fuel costs for road trips based on distance',
        icon: '⛽',
        isFavorite: false,
        isDefault: false,
        jsonAssetPath: 'assets/forms/average_calc.json', // Reuse for now
        createdAt: now.subtract(const Duration(days: 10)),
        lastUsedAt: now.subtract(const Duration(days: 5)),
        version: 'v1',
        status: 'published',
      ),
      CalculatorSummary(
        id: 'tip_calc',
        title: 'Tip Calculator',
        description: 'Calculate tip amount and total with split options',
        icon: '🧾',
        isFavorite: true,
        isDefault: false,
        jsonAssetPath: 'assets/forms/average_calc.json', // Reuse for now
        createdAt: now.subtract(const Duration(days: 5)),
        lastUsedAt: now.subtract(const Duration(hours: 6)),
        version: 'v1',
        status: 'published',
      ),
      CalculatorSummary(
        id: 'savings_goal',
        title: 'Savings Goal Tracker',
        description: 'Track progress towards your savings target',
        icon: '🎯',
        isFavorite: false,
        isDefault: false,
        jsonAssetPath: 'assets/forms/average_calc.json', // Reuse for now
        createdAt: now.subtract(const Duration(days: 2)),
        lastUsedAt: now.subtract(const Duration(hours: 12)),
        version: 'v1',
        status: 'draft',
      ),
    ];
  }

  @override
  Future<CalculatorSummary> addInlineCalculator({
    required String jsonInline,
    required String iconName,
    bool setAsDefault = false,
  }) async {
    // Mock implementation - not used in production
    throw UnimplementedError('Mock repository does not support inline calculators');
  }

  @override
  Future<String> getJsonById(String id) async {
    // Mock implementation - not used in production
    throw UnimplementedError('Mock repository does not support getJsonById');
  }

  // --- History Methods ---

  @override
  Stream<List<RunSessionSummary>> watchRunsForCalculator(String calculatorId) {
    // Mock implementation - returns empty stream
    return Stream.value([]);
  }

  @override
  Future<RunSessionSummary?> getRunById(String runId) async {
    // Mock implementation - returns null
    return null;
  }

  @override
  Future<void> deleteRun(String runId) async {
    // Mock implementation - does nothing
  }

  @override
  Future<void> clearRunsForCalculator(String calculatorId) async {
    // Mock implementation - does nothing
  }
}
