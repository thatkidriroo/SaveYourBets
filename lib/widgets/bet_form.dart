import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/bet.dart';
import '../providers/bet_provider.dart';
import '../theme/app_theme.dart';

class BetForm extends StatefulWidget {
  const BetForm({super.key});

  @override
  State<BetForm> createState() => _BetFormState();
}

class _BetFormState extends State<BetForm> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();
  late DateTime _selectedDate;
  final _descriptionController = TextEditingController();
  final _stakeController = TextEditingController();
  final _oddsController = TextEditingController();
  final _payoutController = TextEditingController();
  String? _selectedSport;
  final _sports = ['Football', 'Tennis', 'Formula 1'];
  BetResult _result = BetResult.pending;
  bool _autoPayout = true;

  @override
  void initState() {
    super.initState();
    final provider = context.read<BetProvider>();
    _selectedDate = provider.selectedDate;
    provider.addListener(_onDateChanged);
  }

  @override
  void dispose() {
    context.read<BetProvider>().removeListener(_onDateChanged);
    _descriptionController.dispose();
    _stakeController.dispose();
    _oddsController.dispose();
    _payoutController.dispose();
    super.dispose();
  }

  void _onDateChanged() {
    final provider = context.read<BetProvider>();
    if (provider.selectedDate != _selectedDate) {
      setState(() {
        _selectedDate = provider.selectedDate;
      });
    }
  }

  void _updateAutoPayout() {
    if (!_autoPayout) return;
    final stake = double.tryParse(_stakeController.text);
    final odds = double.tryParse(_oddsController.text);
    if (stake != null && odds != null) {
      _payoutController.text = (stake * odds).toStringAsFixed(2);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            datePickerTheme: DatePickerThemeData(
              backgroundColor: AppTheme.surface,
              headerBackgroundColor: AppTheme.surfaceLight,
              headerForegroundColor: AppTheme.textPrimary,
              dayForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) return Colors.black;
                return AppTheme.textPrimary;
              }),
              dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) return AppTheme.accent;
                return null;
              }),
              surfaceTintColor: Colors.transparent,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
      context.read<BetProvider>().setSelectedDate(picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<BetProvider>();
    final stake = double.parse(_stakeController.text);
    final odds = double.parse(_oddsController.text);
    final payout = double.parse(_payoutController.text);

    final bet = Bet(
      id: _uuid.v4(),
      date: _selectedDate,
      sport: _selectedSport ?? 'Other',
      description: _descriptionController.text.trim(),
      stake: stake,
      odds: odds,
      result: _result,
      payout: payout,
    );

    provider.addBet(bet);
    _clearForm();
  }

  void _clearForm() {
    _descriptionController.clear();
    _stakeController.clear();
    _oddsController.clear();
    _payoutController.clear();
    setState(() {
      _selectedSport = null;
      _result = BetResult.pending;
      _autoPayout = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, MMM d, yyyy').format(_selectedDate);
    final todayStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final isToday = todayStr == DateFormat('yyyy-MM-dd').format(DateTime.now());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.sports, color: AppTheme.accent, size: 20),
                  const SizedBox(width: 8),
                  Text('Log a Bet', style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(),
                  if (isToday)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('Today', style: TextStyle(
                        color: AppTheme.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      )),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today, size: 18),
                  ),
                  child: Text(dateStr, style: const TextStyle(color: AppTheme.textPrimary)),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: _selectedSport,
                decoration: const InputDecoration(
                  labelText: 'Sport / Event',
                  prefixIcon: Icon(Icons.sports_soccer, size: 18),
                ),
                items: _sports.map((s) => DropdownMenuItem(
                  value: s,
                  child: Text(s, style: const TextStyle(color: AppTheme.textPrimary)),
                )).toList(),
                onChanged: (v) => setState(() => _selectedSport = v),
                validator: (v) => v == null ? 'Select a sport' : null,
                dropdownColor: AppTheme.surface,
                iconEnabledColor: AppTheme.textSecondary,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Bet Description',
                  prefixIcon: Icon(Icons.description, size: 18),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stakeController,
                      decoration: const InputDecoration(
                        labelText: 'Stake (TZS)',
                        prefixIcon: Icon(Icons.attach_money, size: 18),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _updateAutoPayout(),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _oddsController,
                      decoration: const InputDecoration(
                        labelText: 'Odds',
                        prefixIcon: Icon(Icons.format_list_numbered, size: 18),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _updateAutoPayout(),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _payoutController,
                      decoration: const InputDecoration(
                        labelText: 'Payout (TZS)',
                        prefixIcon: Icon(Icons.payments, size: 18),
                      ),
                      keyboardType: TextInputType.number,
                      enabled: !_autoPayout,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _autoPayout = !_autoPayout;
                        if (_autoPayout) _updateAutoPayout();
                      });
                    },
                    child: Text(
                      _autoPayout ? 'Manual' : 'Auto',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('Result: ', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(width: 8),
                  ...BetResult.values.map((r) {
                    final selected = _result == r;
                    final color = AppTheme.resultColor(r);
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(r.label),
                        selected: selected,
                        selectedColor: color.withValues(alpha: 0.3),
                        backgroundColor: AppTheme.surfaceLight,
                        labelStyle: TextStyle(
                          color: selected ? color : AppTheme.textSecondary,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                        side: BorderSide(
                          color: selected ? color : AppTheme.border,
                          width: selected ? 1.5 : 1,
                        ),
                        onSelected: (_) => setState(() => _result = r),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Log Bet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
