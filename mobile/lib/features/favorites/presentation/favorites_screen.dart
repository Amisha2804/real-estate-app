import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/property_card.dart';
import '../../property/application/property_providers.dart';
import '../../property/data/dummy_data.dart';
import '../../property/domain/property_model.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favIds = ref.watch(favoritesProvider);
    // Resolve favorite ids against the loaded catalogue (mock-friendly).
    final List<Property> items =
        kDummyProperties.where((p) => favIds.contains(p.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Homes')),
      body: items.isEmpty
          ? EmptyState(
              title: 'No saved homes yet',
              message: 'Tap the heart on any listing to save it here.',
              icon: Icons.favorite_border_rounded,
              action: PrimaryButton(
                label: 'Browse homes',
                expanded: false,
                onPressed: () => context.go('/main'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (_, i) => PropertyCard(
                property: items[i],
                onTap: () => context.push('/property/${items[i].slug}'),
              ),
            ),
    );
  }
}
