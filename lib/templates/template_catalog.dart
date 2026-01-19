import 'calculator_template.dart';

/// Catalog of built-in calculator templates
class TemplateCatalog {
  static const String categoryDaily = 'Daily';
  static const String categoryMoney = 'Money';
  static const String categoryHealth = 'Health';
  static const String categoryWork = 'Work';

  static const List<String> allCategories = [
    categoryDaily,
    categoryMoney,
    categoryHealth,
    categoryWork,
  ];

  static final List<CalculatorTemplate> templates = [
    // Daily calculators
    const CalculatorTemplate(
      templateId: 'transport_fare',
      title: 'حاسبة أجرة المواصلات',
      description: 'احسب العجز والزيادة في الأجرة وعدد الركاب',
      icon: '🚌',
      category: categoryDaily,
      jsonAssetPath: 'assets/forms/transport_fare_calc_v2.json',
    ),
    const CalculatorTemplate(
      templateId: 'average_calc',
      title: 'Average Calculator',
      description: 'Calculate the average of two numbers quickly',
      icon: '📊',
      category: categoryDaily,
      jsonAssetPath: 'assets/forms/average_calc.json',
    ),
    const CalculatorTemplate(
      templateId: 'breakfast_split',
      title: 'Breakfast Splitter',
      description: 'Split breakfast costs among friends fairly',
      icon: '🍳',
      category: categoryDaily,
      jsonAssetPath: 'assets/forms/average_calc.json',
    ),
    const CalculatorTemplate(
      templateId: 'tip_calc',
      title: 'Tip Calculator',
      description: 'Calculate tip amount and total with split options',
      icon: '🧾',
      category: categoryDaily,
      jsonAssetPath: 'assets/forms/average_calc.json',
    ),
    const CalculatorTemplate(
      templateId: 'fuel_cost_split',
      title: 'Fuel Cost Split',
      description: 'Split fuel costs for road trips based on distance',
      icon: '⛽',
      category: categoryDaily,
      jsonAssetPath: 'assets/forms/average_calc.json',
    ),

    // Money calculators
    const CalculatorTemplate(
      templateId: 'discount_calc',
      title: 'Discount Calculator',
      description: 'Calculate final price after discount percentage',
      icon: '🏷️',
      category: categoryMoney,
      jsonAssetPath: 'assets/forms/average_calc.json',
    ),
    const CalculatorTemplate(
      templateId: 'loan_eligibility',
      title: 'Loan Eligibility',
      description: 'Check if you qualify for a loan based on income and expenses',
      icon: '💰',
      category: categoryMoney,
      jsonAssetPath: 'assets/forms/average_calc.json',
    ),
    const CalculatorTemplate(
      templateId: 'savings_goal',
      title: 'Savings Goal Tracker',
      description: 'Track progress towards your savings target',
      icon: '🎯',
      category: categoryMoney,
      jsonAssetPath: 'assets/forms/average_calc.json',
    ),
    const CalculatorTemplate(
      templateId: 'currency_converter',
      title: 'Currency Converter',
      description: 'Convert between different currencies (static rates)',
      icon: '💱',
      category: categoryMoney,
      jsonAssetPath: 'assets/forms/average_calc.json',
    ),

    // Health calculators
    const CalculatorTemplate(
      templateId: 'bmi_calc',
      title: 'BMI Calculator',
      description: 'Calculate your Body Mass Index and health category',
      icon: '⚖️',
      category: categoryHealth,
      jsonAssetPath: 'assets/forms/average_calc.json',
    ),

    // Work calculators
    const CalculatorTemplate(
      templateId: 'work_hours',
      title: 'Work Hours Tracker',
      description: 'Calculate total work hours and overtime',
      icon: '⏰',
      category: categoryWork,
      jsonAssetPath: 'assets/forms/average_calc.json',
    ),
  ];

  /// Get templates by category
  static List<CalculatorTemplate> getByCategory(String category) {
    return templates.where((t) => t.category == category).toList();
  }

  /// Search templates by query
  static List<CalculatorTemplate> search(String query) {
    if (query.isEmpty) return templates;
    
    final lowerQuery = query.toLowerCase();
    return templates.where((t) {
      return t.title.toLowerCase().contains(lowerQuery) ||
          t.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Get template by ID
  static CalculatorTemplate? getById(String templateId) {
    try {
      return templates.firstWhere((t) => t.templateId == templateId);
    } catch (_) {
      return null;
    }
  }
}
