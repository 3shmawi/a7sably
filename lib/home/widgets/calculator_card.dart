import 'package:flutter/material.dart';
import '../../data/models/calculator_summary.dart';
import '../../utils/text_direction_helper.dart';

class CalculatorCard extends StatefulWidget {
  final CalculatorSummary calculator;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onFavoriteToggle;
  final int index;

  const CalculatorCard({
    super.key,
    required this.calculator,
    required this.onTap,
    required this.onLongPress,
    required this.onFavoriteToggle,
    this.index = 0,
  });

  @override
  State<CalculatorCard> createState() => _CalculatorCardState();
}

class _CalculatorCardState extends State<CalculatorCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Staggered animation delay
    final delay = Duration(milliseconds: 50 * widget.index);

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 400),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: FutureBuilder(
        future: Future.delayed(delay),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox.shrink();
          }

          final cardWidget = Card(
            elevation: 2,
            clipBehavior: Clip.antiAliasWithSaveLayer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: InkWell(
              onTap: () {
                _scaleController.forward().then((_) {
                  _scaleController.reverse();
                });
                widget.onTap();
              },
              onLongPress: widget.onLongPress,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Icon and Favorite
                    Row(
                      children: [
                        // Icon
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              widget.calculator.icon,
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        ),

                        const Spacer(),

                        // Favorite button
                        IconButton(
                          icon: Icon(
                            widget.calculator.isFavorite
                                ? Icons.star
                                : Icons.star_border,
                            color: widget.calculator.isFavorite
                                ? Colors.amber
                                : colorScheme.onSurfaceVariant,
                          ),
                          onPressed: widget.onFavoriteToggle,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Title
                    Text(
                      widget.calculator.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirectionHelper.getTextDirection(widget.calculator.title),
                    ),

                    const SizedBox(height: 4),

                    // Description
                    Text(
                      widget.calculator.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirectionHelper.getTextDirection(widget.calculator.description),
                    ),

                    const Spacer(),

                    // Footer: Chips and Meta
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        // Status chip
                        _Chip(
                          label: widget.calculator.status == 'published'
                              ? 'Published'
                              : 'Draft',
                          color: widget.calculator.status == 'published'
                              ? colorScheme.primary
                              : colorScheme.tertiary,
                        ),

                        // Version chip
                        _Chip(
                          label: widget.calculator.version,
                          color: colorScheme.secondary,
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Last used
                    Text(
                      widget.calculator.relativeTime,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

          return ScaleTransition(
            scale: _scaleAnimation,
            child: Hero(
              tag: 'calculator_${widget.calculator.id}',
              child: widget.calculator.isDefault
                  ? Banner(
                      message: 'Default',
                      location: BannerLocation.topEnd,
                      color: colorScheme.primary,
                      textStyle: TextStyle(
                        color: colorScheme.onPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      child: cardWidget,
                    )
                  : cardWidget,
            ),
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;

  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
