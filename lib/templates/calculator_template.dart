/// Template for creating new calculator instances
class CalculatorTemplate {
  final String templateId;
  final String title;
  final String description;
  final String icon; // emoji
  final String category; // Daily, Money, Health, Work
  final String jsonAssetPath;

  const CalculatorTemplate({
    required this.templateId,
    required this.title,
    required this.description,
    required this.icon,
    required this.category,
    required this.jsonAssetPath,
  });
}
