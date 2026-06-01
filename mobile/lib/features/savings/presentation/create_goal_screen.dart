import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/savings_repository.dart';

/// Args passed when starting a goal from a property ("Save for this home").
class GoalSeed {
  final String? propertyId;
  final String? propertyTitle;
  final num? propertyPrice;
  const GoalSeed({this.propertyId, this.propertyTitle, this.propertyPrice});
}

class CreateGoalScreen extends ConsumerStatefulWidget {
  const CreateGoalScreen({super.key, this.seed});
  final GoalSeed? seed;

  @override
  ConsumerState<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends ConsumerState<CreateGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.seed?.propertyTitle != null ? 'Down payment — ${widget.seed!.propertyTitle}' : '',
  );
  late final _target = TextEditingController(
    text: widget.seed?.propertyPrice != null ? '${(widget.seed!.propertyPrice! * 0.2).round()}' : '',
  );
  final _autoSave = TextEditingController(text: '10000');
  String _frequency = 'MONTHLY';
  bool _roundUp = true;
  DateTime _targetDate = DateTime.now().add(const Duration(days: 730));
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _autoSave.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now().add(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 15)),
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(savingsRepositoryProvider).createGoal(
            title: _title.text.trim(),
            targetAmount: num.tryParse(_target.text),
            propertyId: widget.seed?.propertyId,
            propertyTitle: widget.seed?.propertyTitle,
            propertyPrice: widget.seed?.propertyPrice,
            targetDate: _targetDate,
            autoSaveAmount: num.tryParse(_autoSave.text),
            autoSaveFrequency: _frequency,
            roundUpEnabled: _roundUp,
          );
      ref.invalidate(savingsSummaryProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Goal created 🐷')));
      context.pop();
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
    return Scaffold(
      appBar: AppBar(title: const Text('New savings goal')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (widget.seed?.propertyTitle != null)
              Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    const Icon(Icons.home_rounded, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Saving for: ${widget.seed!.propertyTitle}',
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryDark)),
                    ),
                  ],
                ),
              ),
            AppTextField(controller: _title, label: 'Goal name', hint: 'e.g. Dream home down payment', validator: (v) => Validators.required(v, 'Name')),
            const SizedBox(height: 16),
            AppTextField(
              controller: _target,
              label: 'Target amount (₹)',
              hint: 'e.g. 850000',
              keyboardType: TextInputType.number,
              validator: (v) => Validators.required(v, 'Target'),
            ),
            const SizedBox(height: 16),
            Text('Target date', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Text(Formatters.relativeTime(_targetDate) == 'just now'
                        ? '${_targetDate.day}/${_targetDate.month}/${_targetDate.year}'
                        : '${_targetDate.day}/${_targetDate.month}/${_targetDate.year}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Auto-save', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('Save a fixed amount automatically — Gullak style.', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _autoSave,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(prefixText: '₹ '),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    value: _frequency,
                    items: const [
                      DropdownMenuItem(value: 'DAILY', child: Text('Daily')),
                      DropdownMenuItem(value: 'WEEKLY', child: Text('Weekly')),
                      DropdownMenuItem(value: 'MONTHLY', child: Text('Monthly')),
                    ],
                    onChanged: (v) => setState(() => _frequency = v ?? 'MONTHLY'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
              title: const Text('Round-up savings'),
              subtitle: const Text('Round spare change into your goal'),
              value: _roundUp,
              onChanged: (v) => setState(() => _roundUp = v),
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Create Goal', loading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
