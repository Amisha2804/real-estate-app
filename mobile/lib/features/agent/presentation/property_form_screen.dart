import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../property/domain/property_model.dart';
import '../application/agent_providers.dart';
import '../data/agent_repository.dart';

/// Add or edit a property. Pass an existing [Property] via `extra` to edit.
class PropertyFormScreen extends ConsumerStatefulWidget {
  const PropertyFormScreen({super.key, this.existing});
  final Property? existing;

  @override
  ConsumerState<PropertyFormScreen> createState() => _PropertyFormScreenState();
}

class _PropertyFormScreenState extends ConsumerState<PropertyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _description = TextEditingController(text: widget.existing?.description);
  late final _price = TextEditingController(text: widget.existing?.price.toString());
  late final _area = TextEditingController(text: widget.existing?.areaSqft.toStringAsFixed(0));
  late final _bedrooms = TextEditingController(text: widget.existing?.bedrooms?.toString());
  late final _bathrooms = TextEditingController(text: widget.existing?.bathrooms?.toString());
  late final _city = TextEditingController(text: widget.existing?.city);
  late final _locality = TextEditingController(text: widget.existing?.locality);
  late final _state = TextEditingController(text: widget.existing?.state);
  late final _address = TextEditingController();

  String _listingType = 'SALE';
  String _propertyType = 'APARTMENT';
  bool _submitting = false;
  final List<XFile> _picked = [];

  static const _propertyTypes = [
    'APARTMENT', 'VILLA', 'INDEPENDENT_HOUSE', 'PLOT', 'COMMERCIAL', 'OFFICE',
    'SHOP', 'PENTHOUSE', 'STUDIO', 'FARMHOUSE',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _listingType = widget.existing!.listingType;
      _propertyType = widget.existing!.propertyType;
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _price, _area, _bedrooms, _bathrooms, _city, _locality, _state, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final body = <String, dynamic>{
      'title': _title.text.trim(),
      'description': _description.text.trim(),
      'listingType': _listingType,
      'propertyType': _propertyType,
      'price': num.tryParse(_price.text) ?? 0,
      'areaSqft': num.tryParse(_area.text) ?? 0,
      'addressLine': _address.text.trim().isEmpty ? _locality.text.trim() : _address.text.trim(),
      'city': _city.text.trim(),
      'state': _state.text.trim(),
      if (_locality.text.trim().isNotEmpty) 'locality': _locality.text.trim(),
      if (_bedrooms.text.trim().isNotEmpty) 'bedrooms': int.tryParse(_bedrooms.text),
      if (_bathrooms.text.trim().isNotEmpty) 'bathrooms': int.tryParse(_bathrooms.text),
    };

    final repo = ref.read(agentRepositoryProvider);
    final media = ref.read(mediaServiceProvider);
    try {
      if (widget.existing == null) {
        final id = await repo.createProperty(body);
        if (id != null && _picked.isNotEmpty) {
          await media.uploadToProperty(id, _picked);
        }
      } else {
        await repo.updateProperty(widget.existing!.id, body);
        if (_picked.isNotEmpty) {
          await media.uploadToProperty(widget.existing!.id, _picked);
        }
      }
      ref.invalidate(agentListingsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved! Submitted for review.')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Property' : 'Add Property')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _segmented(theme),
            const SizedBox(height: 18),
            _typeDropdown(theme),
            const SizedBox(height: 18),
            AppTextField(controller: _title, label: 'Title', hint: 'e.g. 3 BHK Apartment in Bandra', validator: (v) => Validators.required(v, 'Title')),
            const SizedBox(height: 16),
            AppTextField(controller: _description, label: 'Description', hint: 'Describe the property…', validator: (v) => Validators.required(v, 'Description')),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: AppTextField(controller: _price, label: 'Price (₹)', keyboardType: TextInputType.number, validator: (v) => Validators.required(v, 'Price'))),
                const SizedBox(width: 14),
                Expanded(child: AppTextField(controller: _area, label: 'Area (sq.ft)', keyboardType: TextInputType.number, validator: (v) => Validators.required(v, 'Area'))),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: AppTextField(controller: _bedrooms, label: 'Bedrooms', keyboardType: TextInputType.number)),
                const SizedBox(width: 14),
                Expanded(child: AppTextField(controller: _bathrooms, label: 'Bathrooms', keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(controller: _address, label: 'Address', hint: 'Street / building'),
            const SizedBox(height: 16),
            AppTextField(controller: _locality, label: 'Locality', hint: 'e.g. Bandra West'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: AppTextField(controller: _city, label: 'City', validator: (v) => Validators.required(v, 'City'))),
                const SizedBox(width: 14),
                Expanded(child: AppTextField(controller: _state, label: 'State', validator: (v) => Validators.required(v, 'State'))),
              ],
            ),
            const SizedBox(height: 16),
            _imagePlaceholder(theme),
            const SizedBox(height: 24),
            PrimaryButton(
              label: isEdit ? 'Save Changes' : 'Submit for Review',
              loading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _segmented(ThemeData theme) {
    Widget chip(String value, String label) {
      final active = _listingType == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _listingType = value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: active ? AppColors.primary : theme.dividerColor),
            ),
            child: Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700, color: active ? Colors.white : theme.textTheme.bodyMedium?.color)),
          ),
        ),
      );
    }

    return Row(children: [chip('SALE', 'For Sale'), const SizedBox(width: 12), chip('RENT', 'For Rent')]);
  }

  Widget _typeDropdown(ThemeData theme) {
    return DropdownButtonFormField<String>(
      value: _propertyType,
      decoration: const InputDecoration(labelText: 'Property type'),
      items: _propertyTypes
          .map((t) => DropdownMenuItem(
              value: t,
              child: Text(t.split('_').map((w) => '${w[0]}${w.substring(1).toLowerCase()}').join(' '))))
          .toList(),
      onChanged: (v) => setState(() => _propertyType = v ?? 'APARTMENT'),
    );
  }

  Future<void> _pickImages() async {
    final files = await ref.read(mediaServiceProvider).pickImages();
    if (files.isNotEmpty) setState(() => _picked.addAll(files));
  }

  Widget _imagePlaceholder(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text('Photos', style: theme.textTheme.titleMedium),
        ),
        if (_picked.isEmpty)
          DottedPlaceholder(onTap: _pickImages)
        else
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _picked.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                if (i == _picked.length) {
                  return _addTile(theme);
                }
                return _thumb(theme, _picked[i], i);
              },
            ),
          ),
      ],
    );
  }

  Widget _addTile(ThemeData theme) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _pickImages,
        child: Container(
          width: 92,
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.dividerColor),
          ),
          child: const Icon(Icons.add_rounded, color: AppColors.primary),
        ),
      );

  Widget _thumb(ThemeData theme, XFile file, int index) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: FutureBuilder<Uint8List>(
            future: file.readAsBytes(),
            builder: (_, snap) => snap.hasData
                ? Image.memory(snap.data!, width: 92, height: 92, fit: BoxFit.cover)
                : Container(width: 92, height: 92, color: theme.dividerColor),
          ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: GestureDetector(
            onTap: () => setState(() => _picked.removeAt(index)),
            child: const CircleAvatar(
              radius: 11,
              backgroundColor: Colors.black54,
              child: Icon(Icons.close_rounded, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class DottedPlaceholder extends StatelessWidget {
  const DottedPlaceholder({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined, size: 32, color: AppColors.primary),
            SizedBox(height: 8),
            Text('Add photos', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
