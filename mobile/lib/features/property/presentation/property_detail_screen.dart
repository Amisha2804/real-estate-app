import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/primary_button.dart';
import '../../chat/data/chat_repository.dart';
import '../../savings/presentation/create_goal_screen.dart';
import '../application/property_providers.dart';
import '../domain/property_model.dart';

class PropertyDetailScreen extends ConsumerStatefulWidget {
  const PropertyDetailScreen({super.key, required this.slug});
  final String slug;

  @override
  ConsumerState<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends ConsumerState<PropertyDetailScreen> {
  final _pageController = PageController();
  int _imageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(propertyDetailProvider(widget.slug));
    return Scaffold(
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load: $e')),
        data: (p) => _content(context, p),
      ),
      bottomNavigationBar: async.maybeWhen(
        data: (p) => _bottomBar(context, p),
        orElse: () => null,
      ),
    );
  }

  Widget _content(BuildContext context, Property p) {
    final theme = Theme.of(context);
    final isFav = ref.watch(favoritesProvider).contains(p.id);
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 320,
          pinned: true,
          leading: _circleButton(Icons.arrow_back_rounded, () => context.pop()),
          actions: [
            _circleButton(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              () => ref.read(favoritesProvider.notifier).toggle(p.id),
              color: isFav ? AppColors.error : null,
            ),
            _circleButton(Icons.share_outlined, () {}),
            const SizedBox(width: 8),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: _gallery(p),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _pill(p.isRent ? 'For Rent' : 'For Sale',
                        p.isRent ? AppColors.info : AppColors.primary),
                    const SizedBox(width: 8),
                    _pill(p.typeLabel, AppColors.accent),
                  ],
                ),
                const SizedBox(height: 16),
                Text(p.title, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18, color: AppColors.textTertiary),
                    const SizedBox(width: 4),
                    Expanded(child: Text('${p.locationLabel}, ${p.state}', style: theme.textTheme.bodyMedium)),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  p.isRent
                      ? Formatters.rent(p.price, currency: p.currency)
                      : Formatters.price(p.price, currency: p.currency),
                  style: theme.textTheme.headlineLarge?.copyWith(color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 20),
                _specsCard(theme, p),
                const SizedBox(height: 24),
                Text('Overview', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(p.description, style: theme.textTheme.bodyMedium),
                if (p.amenities.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text('Amenities', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: p.amenities.map((a) => _amenityChip(theme, a)).toList(),
                  ),
                ],
                const SizedBox(height: 24),
                Text('Location', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                _mapPlaceholder(theme, p),
                const SizedBox(height: 24),
                if (p.agent != null) _agentCard(theme, p),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.push('/emi', extra: p.price),
                        icon: const Icon(Icons.calculate_outlined),
                        label: const Text('EMI'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.push(
                          Routes.savingsCreate,
                          extra: GoalSeed(propertyId: p.id, propertyTitle: p.title, propertyPrice: p.price),
                        ),
                        icon: const Icon(Icons.savings_outlined),
                        label: const Text('Save for this'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _gallery(Property p) {
    final images = p.images.isEmpty ? [''] : p.images;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          onPageChanged: (i) => setState(() => _imageIndex = i),
          itemCount: images.length,
          itemBuilder: (_, i) => AppNetworkImage(url: images[i], fit: BoxFit.cover),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.imageScrim),
        ),
        Positioned(
          bottom: 14,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              images.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 7,
                width: _imageIndex == i ? 22 : 7,
                decoration: BoxDecoration(
                  color: _imageIndex == i ? Colors.white : Colors.white54,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: Colors.white.withOpacity(.9),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 22, color: color ?? AppColors.textPrimary),
          ),
        ),
      ),
    );
  }

  Widget _pill(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(30)),
        child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
      );

  Widget _specsCard(ThemeData theme, Property p) {
    final specs = <List<dynamic>>[
      if (p.bedrooms != null) [Icons.bed_outlined, '${p.bedrooms}', 'Bedrooms'],
      if (p.bathrooms != null) [Icons.bathtub_outlined, '${p.bathrooms}', 'Bathrooms'],
      [Icons.square_foot_outlined, p.areaSqft.toStringAsFixed(0), 'Sq.ft'],
      if (p.furnishing != null)
        [Icons.chair_outlined, p.furnishing!.split('_').first[0] + p.furnishing!.split('_').first.substring(1).toLowerCase(), 'Furnish'],
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final s in specs)
            Column(
              children: [
                Icon(s[0] as IconData, color: AppColors.primary, size: 24),
                const SizedBox(height: 6),
                Text(s[1] as String, style: theme.textTheme.titleMedium),
                Text(s[2] as String, style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _amenityChip(ThemeData theme, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      );

  Widget _mapPlaceholder(ThemeData theme, Property p) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [AppColors.primarySoft, theme.cardColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Stack(
        children: [
          const Center(child: Icon(Icons.map_outlined, size: 48, color: AppColors.primary)),
          Positioned(
            left: 14,
            bottom: 14,
            child: Row(
              children: [
                const Icon(Icons.place_rounded, color: AppColors.error),
                const SizedBox(width: 6),
                Text(p.locationLabel, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
          // Plug Google Maps (google_maps_flutter) here with p.latitude/p.longitude.
        ],
      ),
    );
  }

  Widget _agentCard(ThemeData theme, Property property) {
    final agent = property.agent!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AppNetworkImage(url: agent.avatarUrl ?? '', width: 52, height: 52),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(agent.fullName, style: theme.textTheme.titleMedium),
                    if (agent.isVerified) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified_rounded, size: 16, color: AppColors.primary),
                    ],
                  ],
                ),
                Text(agent.agencyName ?? 'Independent agent', style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          _roundAction(Icons.call_rounded, AppColors.primary, null),
          const SizedBox(width: 8),
          _roundAction(Icons.chat_bubble_outline_rounded, AppColors.info, () => _openChat(property)),
        ],
      ),
    );
  }

  Widget _roundAction(IconData icon, Color color, VoidCallback? onTap) => Material(
        color: color.withOpacity(.12),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Icon(icon, color: color, size: 20),
          ),
        ),
      );

  Future<void> _openChat(Property p) async {
    if (p.agent == null) return;
    try {
      final convoId = await ref
          .read(chatRepositoryProvider)
          .startConversation(p.agent!.id, propertyId: p.id);
      if (!mounted) return;
      context.push('${Routes.chatThread}/$convoId', extra: p.agent!.fullName);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not start chat')),
        );
      }
    }
  }

  Widget _bottomBar(BuildContext context, Property p) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _showVisitSheet(context, p),
              icon: const Icon(Icons.event_available_outlined),
              label: const Text('Schedule Visit'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: PrimaryButton(
              label: 'Contact',
              icon: Icons.chat_bubble_outline_rounded,
              onPressed: () => _openChat(p),
            ),
          ),
        ],
      ),
    );
  }

  void _showVisitSheet(BuildContext context, Property p) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Schedule a visit', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Pick a slot and the agent will confirm.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              children: ['Today 5 PM', 'Tomorrow 11 AM', 'Sat 4 PM']
                  .map((s) => ChoiceChip(label: Text(s), selected: false, onSelected: (_) {}))
                  .toList(),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Request Visit',
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Visit requested! The agent will confirm shortly.')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
