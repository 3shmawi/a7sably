import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/mock_calculator_repository.dart';
import '../home/home_screen.dart';
import '../templates/calculator_template.dart';
import '../templates/template_catalog.dart';
import '../ui/screens/form_runner_screen.dart';
import 'widgets/category_chips.dart';
import 'widgets/template_card.dart';

class SuggestionsEmptyStateScreen extends StatefulWidget {
  const SuggestionsEmptyStateScreen({super.key});

  @override
  State<SuggestionsEmptyStateScreen> createState() =>
      _SuggestionsEmptyStateScreenState();
}

class _SuggestionsEmptyStateScreenState
    extends State<SuggestionsEmptyStateScreen> {
  final _repository = MockCalculatorRepository();
  final _searchController = TextEditingController();
  String? _selectedCategory;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CalculatorTemplate> get _filteredTemplates {
    var templates = TemplateCatalog.templates;

    // Filter by category
    if (_selectedCategory != null) {
      templates = templates
          .where((t) => t.category == _selectedCategory)
          .toList();
    }

    // Filter by search
    if (_searchQuery.isNotEmpty) {
      final lowerQuery = _searchQuery.toLowerCase();
      templates = templates.where((t) {
        return t.title.toLowerCase().contains(lowerQuery) ||
            t.description.toLowerCase().contains(lowerQuery);
      }).toList();
    }

    return templates;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Get Started'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _handleSkip,
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Hero illustration and title
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Illustration
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colorScheme.primaryContainer,
                          colorScheme.secondaryContainer,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Icon(
                      Icons.calculate_outlined,
                      size: 64,
                      color: colorScheme.primary,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .scale(delay: 200.ms, duration: 400.ms),

                  const SizedBox(height: 24),

                  // Title
                  Text(
                    'Start with a calculator',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 400.ms)
                      .slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 8),

                  // Subtitle
                  Text(
                    'Pick a template to get started. You can add more anytime.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  )
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 400.ms)
                      .slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 24),

                  // Features bullets
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _FeatureBullet(
                        icon: Icons.bookmark_outline,
                        label: 'Save calculators',
                        index: 0,
                      ),
                      _FeatureBullet(
                        icon: Icons.home_outlined,
                        label: 'Set a default',
                        index: 1,
                      ),
                      _FeatureBullet(
                        icon: Icons.flash_on_outlined,
                        label: 'Run anytime',
                        index: 2,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search calculators...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: colorScheme.surfaceContainerHighest,
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
            ).animate().fadeIn(delay: 500.ms, duration: 400.ms),

            const SizedBox(height: 16),

            // Category chips
            CategoryChips(
              categories: TemplateCatalog.allCategories,
              selectedCategory: _selectedCategory,
              onCategorySelected: (category) {
                setState(() => _selectedCategory = category);
              },
            ).animate().fadeIn(delay: 600.ms, duration: 400.ms),

            const SizedBox(height: 16),

            // Templates list
            Expanded(
              child: _filteredTemplates.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No calculators found',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      itemCount: _filteredTemplates.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final template = _filteredTemplates[index];
                        return TemplateCard(
                          template: template,
                          index: index,
                          onAdd: () => _handleAddTemplate(template),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAddTemplate(CalculatorTemplate template) async {
    // Add calculator from template
    // Set as default if this is the first one
    final allCalculators = await _repository.getAll();
    final setAsDefault = allCalculators.isEmpty;

    final calculator = await _repository.addFromTemplate(
      template,
      setAsDefault: setAsDefault,
    );

    if (!mounted) return;

    // Show success snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                setAsDefault
                    ? 'Added to your library and set as default'
                    : 'Added to your library',
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );

    // Navigate to the calculator
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => FormRunnerScreen(
          assetPath: calculator.jsonAssetPath,
          titleOverride: calculator.title,
        ),
      ),
    );
  }

  void _handleSkip() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HomeScreen(),
      ),
    );
  }
}

class _FeatureBullet extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;

  const _FeatureBullet({
    required this.icon,
    required this.label,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(
          delay: Duration(milliseconds: 500 + (index * 100)),
          duration: 400.ms,
        )
        .scale(
          delay: Duration(milliseconds: 500 + (index * 100)),
          duration: 300.ms,
        );
  }
}
