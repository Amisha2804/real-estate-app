import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';

class EmiCalculatorScreen extends StatefulWidget {
  const EmiCalculatorScreen({super.key, this.initialAmount});
  final num? initialAmount;

  @override
  State<EmiCalculatorScreen> createState() => _EmiCalculatorScreenState();
}

class _EmiCalculatorScreenState extends State<EmiCalculatorScreen> {
  late double _amount =
      (widget.initialAmount ?? 5000000).toDouble().clamp(500000.0, 100000000.0).toDouble();
  double _rate = 8.5;
  double _months = 240;

  ({double emi, double totalInterest, double totalPayment}) get _result {
    final r = _rate / 12 / 100;
    final n = _months;
    final emi = r == 0 ? _amount / n : _amount * r * math.pow(1 + r, n) / (math.pow(1 + r, n) - 1);
    final total = emi * n;
    return (emi: emi, totalInterest: total - _amount, totalPayment: total);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final res = _result;
    final principalShare = _amount / res.totalPayment;

    return Scaffold(
      appBar: AppBar(title: const Text('EMI Calculator')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Text('Monthly EMI', style: TextStyle(color: Colors.white.withOpacity(.85))),
                const SizedBox(height: 6),
                Text(Formatters.price(res.emi),
                    style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _stat('Principal', Formatters.price(_amount)),
                    _stat('Interest', Formatters.price(res.totalInterest)),
                    _stat('Total', Formatters.price(res.totalPayment)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: principalShare,
              minHeight: 14,
              backgroundColor: AppColors.accent.withOpacity(.3),
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _legend(AppColors.primary, 'Principal ${(principalShare * 100).toStringAsFixed(0)}%'),
              _legend(AppColors.accent, 'Interest ${((1 - principalShare) * 100).toStringAsFixed(0)}%'),
            ],
          ),
          const SizedBox(height: 24),
          _slider(theme, 'Loan Amount', Formatters.price(_amount), _amount, 500000, 100000000,
              (v) => setState(() => _amount = v)),
          _slider(theme, 'Interest Rate', '${_rate.toStringAsFixed(1)}%', _rate, 5, 18,
              (v) => setState(() => _rate = v)),
          _slider(theme, 'Tenure', '${(_months / 12).toStringAsFixed(0)} years', _months, 12, 360,
              (v) => setState(() => _months = v)),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Column(
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(.8), fontSize: 11)),
        ],
      );

  Widget _legend(Color color, String label) => Row(
        children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      );

  Widget _slider(ThemeData theme, String label, String value, double current, double min, double max,
      ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.titleMedium),
              Text(value, style: theme.textTheme.titleMedium?.copyWith(color: AppColors.primary)),
            ],
          ),
          Slider(value: current, min: min, max: max, onChanged: onChanged),
        ],
      ),
    );
  }
}
