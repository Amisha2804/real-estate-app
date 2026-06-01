import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/property_repository.dart';
import '../domain/property_model.dart';

/// Currently selected category slug on the home screen.
final selectedCategoryProvider = StateProvider<String>((ref) => 'all');

/// Free-text search query.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Sort option.
final sortProvider = StateProvider<String>((ref) => 'newest');

/// Featured carousel.
final featuredPropertiesProvider = FutureProvider<List<Property>>(
  (ref) => ref.watch(propertyRepositoryProvider).featured(),
);

/// Main listing, reactive to category / search / sort.
final propertyListProvider = FutureProvider<List<Property>>((ref) {
  final repo = ref.watch(propertyRepositoryProvider);
  final query = PropertyQuery(
    search: ref.watch(searchQueryProvider),
    category: ref.watch(selectedCategoryProvider),
    sort: ref.watch(sortProvider),
  );
  return repo.search(query);
});

/// Single property detail.
final propertyDetailProvider = FutureProvider.family<Property, String>(
  (ref, slugOrId) => ref.watch(propertyRepositoryProvider).getOne(slugOrId),
);

/// Locally-tracked favorite ids (synced to backend when not in mock mode).
class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier(this._repo) : super(<String>{});
  final PropertyRepository _repo;

  bool isFavorite(String id) => state.contains(id);

  Future<void> toggle(String id) async {
    final next = {...state};
    final willFavorite = !next.contains(id);
    if (willFavorite) {
      next.add(id);
    } else {
      next.remove(id);
    }
    state = next;
    await _repo.toggleFavorite(id, willFavorite);
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>(
  (ref) => FavoritesNotifier(ref.watch(propertyRepositoryProvider)),
);
