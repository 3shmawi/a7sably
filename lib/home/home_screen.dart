import 'package:flutter/material.dart';
import '../data/mock_calculator_repository.dart';
import '../ui/screens/form_runner_screen.dart';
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
    _controller = HomeController(MockCalculatorRepository());
    _controller.loadCalculators();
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
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            if (_controller.isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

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
                        '${_controller.filtered.length} calculators',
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
                  child: _controller.filtered.isEmpty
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
                                itemCount: _controller.filtered.length,
                                itemBuilder: (context, index) {
                                  final calc = _controller.filtered[index];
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
        onPressed: _showNewCalculatorDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Calculator'),
      ),
    );
  }

  void _openCalculator(calculator) async {
    // Update last used time
    await _controller.updateLastUsed(calculator.id);

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormRunnerScreen(
          assetPath: calculator.jsonAssetPath,
          titleOverride: calculator.title,
        ),
      ),
    );
  }

  void _showActionsSheet(BuildContext context, calculator) {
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

  void _showNewCalculatorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Calculator'),
        content: const Text(
          'This feature is coming soon!\n\n'
          'In the next milestone, you\'ll be able to:\n'
          '• Create calculators using AI\n'
          '• Edit calculator JSON\n'
          '• Customize fields and logic',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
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
