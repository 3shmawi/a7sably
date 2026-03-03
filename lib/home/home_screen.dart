import 'package:flutter/material.dart';
import '../db/database_provider.dart';
import '../history/calculator_history_screen.dart';
import '../onboarding/suggestions_empty_state_screen.dart';
import '../ui/screens/form_runner_screen.dart';
import '../../config/schema_gen_config.dart';
import 'add_calculator/add_calculator_screen.dart';
import 'add_calculator/generate_calculator_screen.dart';
import 'home_controller.dart';
import 'widgets/calculator_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = HomeController(DatabaseProvider().repository);
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('A7sably'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              _showAboutDialog(context);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<dynamic>>(
          stream: _controller.calculatorsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final calculators = snapshot.data ?? [];

            return Column(
              children: [
                const SizedBox(height: 10),
                // Search bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search calculators...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _controller.setQuery('');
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
                      _controller.setQuery(value);
                    },
                  ),
                ),

                // Sort/Filter Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(
                        '${calculators.length} calculators',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      PopupMenuButton<SortMode>(
                        icon: const Icon(Icons.sort),
                        onSelected: (mode) {
                          _controller.setSortMode(mode);
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: SortMode.recent,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 20,
                                  color: _controller.sortMode == SortMode.recent
                                      ? colorScheme.primary
                                      : colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Recent',
                                  style: TextStyle(
                                    color:
                                        _controller.sortMode == SortMode.recent
                                            ? colorScheme.primary
                                            : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: SortMode.alphabetical,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.sort_by_alpha,
                                  size: 20,
                                  color: _controller.sortMode ==
                                          SortMode.alphabetical
                                      ? colorScheme.primary
                                      : colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'A-Z',
                                  style: TextStyle(
                                    color: _controller.sortMode ==
                                            SortMode.alphabetical
                                        ? colorScheme.primary
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: SortMode.favorites,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  size: 20,
                                  color:
                                      _controller.sortMode == SortMode.favorites
                                          ? colorScheme.primary
                                          : colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Favorites',
                                  style: TextStyle(
                                    color: _controller.sortMode ==
                                            SortMode.favorites
                                        ? colorScheme.primary
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
 

                // Grid
                Expanded(
                  child: calculators.isEmpty
                      ? _buildEmptyState(context)
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            // Determine column count based on width
                            int crossAxisCount = 2;
                            if (constraints.maxWidth > 900) {
                              crossAxisCount = 4;
                            } else if (constraints.maxWidth > 600) {
                              crossAxisCount = 3;
                            }

                            return AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: GridView.builder(
                                key: ValueKey(_controller.query +
                                    _controller.sortMode.toString()),
                                padding: const EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 100),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: .67,
                                ),
                                itemCount: calculators.length,
                                itemBuilder: (context, index) {
                                  final calc = calculators[index];
                                  return CalculatorCard(
                                    calculator: calc,
                                    index: index,
                                    onTap: () => _openCalculator(calc),
                                    onLongPress: () =>
                                        _showActionsSheet(context, calc),
                                    onFavoriteToggle: () =>
                                        _controller.toggleFavorite(calc.id),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCalculatorActions,
        icon: const Icon(Icons.add),
        label: const Text('Add Calculator'),
      ),
    );
  }

  void _openCalculator(dynamic calculator) async {
    // Update last used time
    await _controller.updateLastUsed(calculator.id);

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormRunnerScreen(
          calculatorId: calculator.id,
        ),
      ),
    );
  }

  void _showActionsSheet(BuildContext context, dynamic calculator) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              // History action
              ListTile(
                leading: Icon(
                  Icons.history,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('History'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CalculatorHistoryScreen(
                        calculatorId: calculator.id,
                        calculatorTitle: calculator.title,
                      ),
                    ),
                  );
                },
              ),
              // Default actions
              if (!calculator.isDefault)
                ListTile(
                  leading: Icon(
                    Icons.home,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text('Set as Default'),
                  onTap: () {
                    Navigator.pop(context);
                    _controller.setDefault(calculator.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${calculator.title} set as default'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              if (calculator.isDefault)
                ListTile(
                  leading: Icon(
                    Icons.home_outlined,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  title: const Text('Remove Default'),
                  onTap: () {
                    Navigator.pop(context);
                    _controller.removeDefault(calculator.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Default removed'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              // Favorite action
              ListTile(
                leading: Icon(
                  calculator.isFavorite ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                ),
                title: Text(
                    calculator.isFavorite ? 'Unfavorite' : 'Add to Favorites'),
                onTap: () {
                  Navigator.pop(context);
                  _controller.toggleFavorite(calculator.id);
                },
              ),
              // Duplicate action
              ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('Duplicate'),
                onTap: () {
                  Navigator.pop(context);
                  _controller.duplicate(calculator.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Calculator duplicated'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              // Delete action
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmation(context, calculator);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, calculator) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Calculator'),
        content: Text('Are you sure you want to delete "${calculator.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _controller.delete(calculator.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Calculator deleted'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddCalculatorActions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Icon(
                  Icons.code,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('Add Calculator (JSON)'),
                subtitle: const Text('Paste and validate calculator JSON'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddCalculatorScreen(),
                    ),
                  );
                },
              ),
              if (SchemaGenConfig.isEnabled)
                ListTile(
                  leading: Icon(
                    Icons.auto_awesome,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text('Generate with AI'),
                  subtitle: const Text('Describe the calculator and get JSON'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GenerateCalculatorScreen(),
                      ),
                    );
                  },
                ),
              ListTile(
                leading: Icon(
                  Icons.grid_view,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                title: const Text('Browse Templates'),
                subtitle: const Text('Choose from pre-made calculators'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SuggestionsEmptyStateScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.calculate_outlined,
                size: 56,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No calculators yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Get started by adding a calculator from our templates',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SuggestionsEmptyStateScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Browse Templates'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'A7sably',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.calculate, size: 48),
      children: [
        const Text(
          'A dynamic form runner and calculator builder.\n\n'
          'Built with Flutter and Material 3.',
        ),
      ],
    );
  }
}
