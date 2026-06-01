import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

class AdminBannersScreen extends ConsumerWidget {
  const AdminBannersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminBannersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Banners & Ads')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateSheet(context, ref),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Banner'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(adminBannersProvider),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(title: 'Could not load banners', message: '$e'),
          data: (banners) {
            if (banners.isEmpty) {
              return const EmptyState(title: 'No banners', icon: Icons.view_carousel_outlined);
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
              itemCount: banners.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _bannerCard(context, ref, banners[i]),
            );
          },
        ),
      ),
    );
  }

  void _openCreateSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const _BannerForm(),
      ),
    );
  }

  Widget _bannerCard(BuildContext context, WidgetRef ref, BannerModel b) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: 3 / 1, child: AppNetworkImage(url: b.imageUrl, width: double.infinity)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.title, style: theme.textTheme.titleMedium),
                      Text(b.position.replaceAll('_', ' '), style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                Switch(
                  value: b.isActive,
                  activeColor: AppColors.success,
                  onChanged: (v) async {
                    await ref.read(adminRepositoryProvider).toggleBanner(b.id, v);
                    ref.invalidate(adminBannersProvider);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerForm extends ConsumerStatefulWidget {
  const _BannerForm();

  @override
  ConsumerState<_BannerForm> createState() => _BannerFormState();
}

class _BannerFormState extends ConsumerState<_BannerForm> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  String _position = 'HOME_TOP';
  XFile? _image;
  bool _saving = false;

  static const _positions = ['HOME_TOP', 'HOME_MIDDLE', 'SEARCH', 'DETAIL'];

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final files = await ref.read(mediaServiceProvider).pickImages(multiple: false);
    if (files.isNotEmpty) setState(() => _image = files.first);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pick a banner image')));
      return;
    }
    setState(() => _saving = true);
    try {
      final media = ref.read(mediaServiceProvider);
      final url = await media.uploadSingle(_image!);
      await ref.read(adminRepositoryProvider).createBanner(
            title: _title.text.trim(),
            imageUrl: url,
            position: _position,
          );
      ref.invalidate(adminBannersProvider);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Banner created')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New banner', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _pick,
              child: Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.dividerColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: _image == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined, size: 30, color: AppColors.primary),
                          SizedBox(height: 6),
                          Text('Pick banner image'),
                        ],
                      )
                    : FutureBuilder<Uint8List>(
                        future: _image!.readAsBytes(),
                        builder: (_, snap) => snap.hasData
                            ? Image.memory(snap.data!, fit: BoxFit.cover, width: double.infinity)
                            : const Center(child: CircularProgressIndicator()),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            AppTextField(controller: _title, label: 'Title', validator: (v) => Validators.required(v, 'Title')),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _position,
              decoration: const InputDecoration(labelText: 'Position'),
              items: _positions
                  .map((p) => DropdownMenuItem(value: p, child: Text(p.replaceAll('_', ' '))))
                  .toList(),
              onChanged: (v) => setState(() => _position = v ?? 'HOME_TOP'),
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Create Banner', loading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
