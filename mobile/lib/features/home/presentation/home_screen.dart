import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/property_card.dart';
import '../../../core/widgets/skeletons.dart';
import '../../auth/application/auth_controller.dart';
import '../../property/application/property_providers.dart';
import '../../property/data/dummy_data.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authControllerProvider).user;
    final selectedCat = ref.watch(selectedCategoryProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(featuredPropertiesProvider);
            ref.invalidate(propertyListProvider);
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _header(context, user?.fullName ?? 'there', user?.avatarUrl)),
              SliverToBoxAdapter(child: _searchBar(context, ref)),
              SliverToBoxAdapter(child: _promoBanner(context)),
              SliverToBoxAdapter(child: _categories(context, ref, selectedCat)),
              SliverToBoxAdapter(child: _featured(context, ref)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recommended', style: theme.textTheme.titleLarge),
                      Text('Sorted by ${ref.watch(sortProvider) == 'newest' ? 'newest' : 'price'}',
                          style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
              _listings(context, ref),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String name, String? avatar) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AppNetworkImage(url: avatar ?? '', width: 46, height: 46),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hello, ${name.split(' ').first} 👋', style: theme.textTheme.bodyMedium),
                Text('Find your dream home', style: theme.textTheme.titleLarge),
              ],
            ),
          ),
          _iconButton(context, Icons.notifications_none_rounded, badge: true),
        ],
      ),
    );
  }

  Widget _iconButton(BuildContext context, IconData icon, {bool badge = false}) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Icon(icon, size: 22),
        ),
        if (badge)
          const Positioned(
            right: 8,
            top: 8,
            child: CircleAvatar(radius: 4, backgroundColor: AppColors.error),
          ),
      ],
    );
  }

  Widget _searchBar(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onSubmitted: (v) => ref.read(searchQueryProvider.notifier).state = v,
              decoration: const InputDecoration(
                hintText: 'Search city, locality or project',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _showSortSheet(context, ref),
              child: const Padding(
                padding: EdgeInsets.all(15),
                child: Icon(Icons.tune_rounded, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSortSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        final options = {
          'newest': 'Newest first',
          'price_asc': 'Price: Low to High',
          'price_desc': 'Price: High to Low',
          'popular': 'Most viewed',
        };
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Sort by', style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
              for (final entry in options.entries)
                ListTile(
                  title: Text(entry.value),
                  trailing: ref.watch(sortProvider) == entry.key
                      ? const Icon(Icons.check_rounded, color: AppColors.primary)
                      : null,
                  onTap: () {
                    ref.read(sortProvider.notifier).state = entry.key;
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _promoBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Zero brokerage',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('Save big on your next home this season.',
                    style: TextStyle(color: Colors.white.withOpacity(.9), fontSize: 13)),
              ],
            ),
          ),
          const Icon(Icons.celebration_rounded, color: Colors.white, size: 44),
        ],
      ),
    );
  }

  Widget _categories(BuildContext context, WidgetRef ref, String selected) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: kCategories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) {
            final c = kCategories[i];
            final active = c.slug == selected;
            return GestureDetector(
              onTap: () => ref.read(selectedCategoryProvider.notifier).state = c.slug,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                      color: active ? AppColors.primary : Theme.of(context).dividerColor),
                ),
                child: Text('${c.emoji}  ${c.label}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                    )),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _featured(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredPropertiesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Text('Featured', style: Theme.of(context).textTheme.titleLarge),
        ),
        SizedBox(
          height: 296,
          child: featured.when(
            loading: () => ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: const [
                SizedBox(width: 280, child: PropertyCardSkeleton()),
              ],
            ),
            error: (_, __) => const SizedBox.shrink(),
            data: (items) => ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (_, i) => PropertyCard(
                property: items[i],
                width: 280,
                compact: true,
                onTap: () => context.push('/property/${items[i].slug}'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _listings(BuildContext context, WidgetRef ref) {
    final list = ref.watch(propertyListProvider);
    return list.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: PropertyListSkeleton()),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: EmptyState(title: 'Could not load', message: '$e', icon: Icons.cloud_off_rounded),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const SliverToBoxAdapter(
            child: EmptyState(title: 'No properties found', message: 'Try adjusting your filters.'),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (_, i) => PropertyCard(
              property: items[i],
              onTap: () => context.push('/property/${items[i].slug}'),
            ),
          ),
        );
      },
    );
  }
}
