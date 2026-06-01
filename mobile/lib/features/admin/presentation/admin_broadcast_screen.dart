import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/admin_repository.dart';

class AdminBroadcastScreen extends ConsumerStatefulWidget {
  const AdminBroadcastScreen({super.key});

  @override
  ConsumerState<AdminBroadcastScreen> createState() => _AdminBroadcastScreenState();
}

class _AdminBroadcastScreenState extends ConsumerState<AdminBroadcastScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _segment = 'ALL';
  bool _sending = false;

  static const _segments = {'ALL': 'Everyone', 'USER': 'Buyers', 'AGENT': 'Agents'};

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await ref.read(adminRepositoryProvider).broadcast(
            title: _title.text.trim(),
            body: _body.text.trim(),
            role: _segment == 'ALL' ? null : _segment,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Notification sent to ${_segments[_segment]}')),
      );
      _title.clear();
      _body.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Push Broadcast')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Send a push notification', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text('Reaches every registered device for the chosen audience.', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),
            AppTextField(controller: _title, label: 'Title', hint: 'e.g. New homes just listed!', validator: (v) => Validators.required(v, 'Title')),
            const SizedBox(height: 16),
            AppTextField(controller: _body, label: 'Message', hint: 'Write your announcement…', validator: (v) => Validators.required(v, 'Message')),
            const SizedBox(height: 20),
            Text('Audience', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: _segments.entries
                  .map((e) => ChoiceChip(
                        label: Text(e.value),
                        selected: _segment == e.key,
                        onSelected: (_) => setState(() => _segment = e.key),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 28),
            PrimaryButton(label: 'Send Notification', icon: Icons.campaign_rounded, loading: _sending, onPressed: _send),
          ],
        ),
      ),
    );
  }
}
