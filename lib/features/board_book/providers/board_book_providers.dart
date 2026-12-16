import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../../data/models/category.dart';
import '../../../data/models/content_item.dart';

// Provides the flat, filtered, and shuffled category list for the Board Book.
// autoDispose ensures the shuffle is re-run fresh every time the screen is opened.
final boardBookCategoriesProvider = FutureProvider.autoDispose<List<Category>>((ref) async {
  final modules = await ref.watch(modulesProvider.future);
  final boardBookModule = modules.firstWhere(
    (m) => m.id == 'board_book',
    orElse: () => throw Exception('Board Book module not found'),
  );

  final contentRepo = ref.watch(contentRepositoryProvider);
  final allCategories = await contentRepo.loadContent(boardBookModule.dataPath);

  final settingsService = ref.watch(settingsServiceProvider);
  final childAge = ref.watch(childAgeProvider);
  final disabledList = settingsService.disabledCategories;
  final rejectedIds = settingsService.rejectedItemIds;
  final ageOverrides = settingsService.itemAgeOverrides;

  // Filter by Disabled categories, Parent Rejection & Child Age
  // We create new Category instances with shuffled item lists to ensure 
  // fresh state every time the provider is re-run (on every visit).
  final randomizedCategories = allCategories
      .where((c) => !disabledList.contains(c.id))
      .map((cat) {
        final ageFilteredItems = cat.items
            .where((it) {
              if (rejectedIds.contains(it.id)) return false;
              final effectiveAge = ageOverrides[it.id] ?? it.minAge;
              return effectiveAge <= childAge;
            })
            .map((it) {
              final effectiveAge = ageOverrides[it.id] ?? it.minAge;
              return it.copyWith(minAge: effectiveAge);
            })
            .toList();
        return Category(
          id: cat.id,
          name: cat.name,
          items: List<ContentItem>.from(ageFilteredItems)..shuffle(),
        );
      })
      .where((cat) => cat.items.isNotEmpty)
      .toList()
    ..shuffle();

  return randomizedCategories;
});

// Provides the user's preferred "cards per page" setting for the UI layout
final boardBookCardsPerPageProvider = Provider<int>((ref) {
  final settingsService = ref.watch(settingsServiceProvider);
  return settingsService.cardsPerPage;
});

// Provides the shuffle mode (randomizing objects across categories vs grouping)
final boardBookShuffleObjectsProvider = StateProvider<bool>((ref) {
  final settingsService = ref.watch(settingsServiceProvider);
  return settingsService.isShuffleObjectsEnabled;
});

// Provides ALL categories (unfiltered) with effective age overrides for management UI
final allBoardBookCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final modules = await ref.watch(modulesProvider.future);
  final boardBookModule = modules.firstWhere(
    (m) => m.id == 'board_book',
    orElse: () => throw Exception('Board Book module not found'),
  );
  final contentRepo = ref.watch(contentRepositoryProvider);
  final allCategories = await contentRepo.loadContent(boardBookModule.dataPath);
  final settingsService = ref.watch(settingsServiceProvider);
  final ageOverrides = settingsService.itemAgeOverrides;

  return allCategories.map((cat) {
    final updatedItems = cat.items.map((it) {
      final effectiveAge = ageOverrides[it.id] ?? it.minAge;
      return it.copyWith(minAge: effectiveAge);
    }).toList();
    return Category(
      id: cat.id,
      name: cat.name,
      items: updatedItems,
    );
  }).toList();
});

