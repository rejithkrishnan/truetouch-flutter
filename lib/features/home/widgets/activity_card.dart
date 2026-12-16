import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/module.dart';
import '../../../shared/widgets/breathing_widget.dart';
import '../../board_book/providers/board_book_providers.dart';

class ActivityCard extends ConsumerWidget {
  final Module module;

  const ActivityCard({super.key, required this.module});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBoardBook = module.id == 'board_book';
    final int? totalImages = isBoardBook
        ? ref.watch(allBoardBookCategoriesProvider).maybeWhen(
              data: (cats) => cats.fold<int>(0, (sum, c) => sum + c.items.length),
              orElse: () => null,
            )
        : null;

    return BreathingWidget(
      child: GestureDetector(
        onTap: () {
          context.push(module.route);
        },
        child: Container(
          decoration: cardDecoration,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  module.icon,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.extension_rounded,
                      size: 80,
                      color: AppColors.subtitleText,
                    ),
                  ),
                ),
                // Image contains the text baked into the thumbnail
                if (totalImages != null && totalImages > 0)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFCC4D),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.85),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.photo_library_rounded,
                            size: 14,
                            color: Color(0xFF4A2E00),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$totalImages',
                            style: const TextStyle(
                              fontFamily: 'Quicksand',
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF4A2E00),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
