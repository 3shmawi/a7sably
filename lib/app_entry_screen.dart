import 'package:flutter/material.dart';
import 'data/mock_calculator_repository.dart';
import 'home/home_screen.dart';
import 'onboarding/suggestions_empty_state_screen.dart';
import 'ui/screens/form_runner_screen.dart';

/// Entry screen that decides whether to launch default calculator or home screen
class AppEntryScreen extends StatefulWidget {
  const AppEntryScreen({super.key});

  @override
  State<AppEntryScreen> createState() => _AppEntryScreenState();
}

class _AppEntryScreenState extends State<AppEntryScreen> {
  final _repository = MockCalculatorRepository();
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkDefaultCalculator();
  }

  Future<void> _checkDefaultCalculator() async {
    try {
      // Check if user has any calculators
      final allCalculators = await _repository.getAll();

      if (!mounted) return;

      if (allCalculators.isEmpty) {
        // Empty library - show suggestions screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const SuggestionsEmptyStateScreen(),
          ),
        );
        return;
      }

      // User has calculators - check for default
      final defaultCalc = await _repository.getDefault();

      if (!mounted) return;

      if (defaultCalc != null) {
        // Navigate to default calculator's FormRunnerScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => FormRunnerScreen(
              assetPath: defaultCalc.jsonAssetPath,
              titleOverride: defaultCalc.title,
            ),
          ),
        );
      } else {
        // No default calculator, navigate to HomeScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_errorMessage != null) {
      // Error state - show error and retry button
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _errorMessage = null;
                    });
                    _checkDefaultCalculator();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Loading state
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo/icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.calculate,
                size: 48,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            
            // App name
            Text(
              'A7sably',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            
            Text(
              'Calculator Library',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 48),
            
            // Loading indicator
            CircularProgressIndicator(
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            
            Text(
              'Loading...',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
