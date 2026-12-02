import 'dart:math';
import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../services/barcode_service.dart';
import '../utils/pantry_rules.dart';
import '../utils/presentation.dart';

class FoodFormScreen extends StatefulWidget {
  final PantryRules rules;
  final FoodItem? existingItem;
  final Future<void> Function(FoodItem) onSave;

  const FoodFormScreen({super.key, required this.rules,
    this.existingItem, required this.onSave});

  @override
  State<FoodFormScreen> createState() => _FoodFormScreenState();
}

class _FoodFormScreenState extends State<FoodFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _barcode = BarcodeService();
  late final TextEditingController _nameController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _numberController;
  DateTime? _expiry;
  String? _location;
  String? _unit;
  String? _lookupError;
  bool _lookingUp = false;
  bool _saving = false;

  bool get _editing => widget.existingItem != null;
  ExtraField get _field => widget.rules.extraField;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _barcodeController = TextEditingController(text: item?.barcode ?? '');
    _numberController = TextEditingController();
    _expiry = item?.expiry;

    if (item != null) {
      switch (_field) {
        case ExtraField.price:
          _numberController.text = item.extraValue.replaceFirst(' USD', '');
          break;
        case ExtraField.storageLocation:
          _location = item.extraValue;
          break;
        case ExtraField.quantityAndUnit:
          final parts = item.extraValue.split(' ');
          _numberController.text = parts.first;
          _unit = parts.last;
          break;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _numberController.dispose();
    super.dispose();
  }

  Future<void> _lookUp() async {
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) {
      setState(() => _lookupError = 'Enter a barcode first.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _lookingUp = true;
      _lookupError = null;
    });
    try {
      final name = await _barcode.lookup(barcode);
      if (!mounted) return;
      _nameController.text = name;
    } on ProductNotFound {
      if (mounted) setState(() => _lookupError = 'Product not found');
    } catch (_) {
      if (mounted) setState(() => _lookupError = 'No connection, try again');
    } finally {
      if (mounted) setState(() => _lookingUp = false);
    }
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = _editing ? DateTime(1900) : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry != null && !_expiry!.isBefore(first) ? _expiry! : today,
      firstDate: first,
      lastDate: DateTime(2100, 12, 31),
    );
    if (!mounted || picked == null) return;
    setState(() => _expiry = picked);
    field.didChange(picked);
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Product name is required.';
    if (name.length > 40) return 'Use at most 40 characters.';
    return null;
  }

  String? _validateDate(DateTime? value) {
    if (value == null) return 'Choose an expiration date.';
    if (!_editing && daysLeft(value, DateTime.now()) < 0) {
      return 'Expiration date cannot be in the past.';
    }
    return null;
  }

  String? _validatePrice(String? value) {
    final price = double.tryParse(value?.trim() ?? '');
    if (price == null || !price.isFinite || price < 0) {
      return 'Enter a valid price of 0 or more.';
    }
    return null;
  }

  String? _validateQuantity(String? value) {
    final text = value?.trim() ?? '';
    final quantity = int.tryParse(text);
    if (!RegExp(r'^\d+$').hasMatch(text) ||
        quantity == null || quantity <= 0) {
      return 'Enter a positive whole number.';
    }
    return null;
  }

  String _extraValue() {
    switch (_field) {
      case ExtraField.price:
        return '${double.parse(_numberController.text.trim()).toStringAsFixed(2)} USD';
      case ExtraField.storageLocation:
        return _location!;
      case ExtraField.quantityAndUnit:
        return '${int.parse(_numberController.text.trim())} $_unit';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final barcode = _barcodeController.text.trim();
    final id = widget.existingItem?.id ??
        '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 31)}';
    final item = FoodItem(
      id: id,
      name: _nameController.text.trim(),
      expiry: _expiry!,
      barcode: barcode.isEmpty ? null : barcode,
      extraValue: _extraValue(),
    );

    setState(() => _saving = true);
    try {
      await widget.onSave(item);
      if (mounted) Navigator.of(context).pop(item);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save item. Try again.')),
      );
    }
  }

  Widget _sectionTitle(IconData icon, String label) {
    return Row(children: [
      Icon(icon, color: sage, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Text(label, style: const TextStyle(
        fontSize: 17, fontWeight: FontWeight.bold, color: darkGreen,
      ))),
    ]);
  }

  Widget _extraField() {
    switch (_field) {
      case ExtraField.price:
        return TextFormField(
          controller: _numberController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Price (required)',
              prefixIcon: Icon(Icons.payments_outlined), suffixText: 'USD'),
          validator: _validatePrice,
        );
      case ExtraField.storageLocation:
        return DropdownButtonFormField<String>(
          // ignore: deprecated_member_use
          value: _location,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Storage location (required)',
              prefixIcon: Icon(Icons.kitchen_outlined)),
          items: ['Fridge', 'Freezer', 'Pantry'].map((location) =>
              DropdownMenuItem(value: location, child: Text(location))).toList(),
          onChanged: (value) => setState(() => _location = value),
          validator: (value) => value == null ? 'Choose a storage location.' : null,
        );
      case ExtraField.quantityAndUnit:
        return Column(children: [
          TextFormField(
            controller: _numberController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Quantity (required)',
                prefixIcon: Icon(Icons.numbers_outlined)),
            validator: _validateQuantity,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            // ignore: deprecated_member_use
            value: _unit,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Unit (required)'),
            items: ['pcs', 'kg', 'L'].map((unit) =>
                DropdownMenuItem(value: unit, child: Text(unit))).toList(),
            onChanged: (value) => setState(() => _unit = value),
            validator: (value) => value == null ? 'Choose a unit.' : null,
          ),
        ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _saving || _lookingUp;
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit food item' : 'Add food item')),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: _saving,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: mint,
                      borderRadius: BorderRadius.circular(18)),
                  child: const Text(
                    'A few details now can help you waste less food later.',
                    style: TextStyle(color: darkGreen, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(height: 22),
                _sectionTitle(Icons.qr_code, 'Barcode lookup'),
                const SizedBox(height: 10),
                const Text('Optional: enter a barcode to find the product name.',
                    style: TextStyle(color: muted)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _barcodeController,
                  enabled: !_lookingUp,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Barcode (optional)',
                    errorText: _lookupError,
                    prefixIcon: const Icon(Icons.qr_code_scanner),
                  ),
                  onChanged: (_) {
                    if (_lookupError != null) setState(() => _lookupError = null);
                  },
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : _lookUp,
                    icon: _lookingUp
                        ? const SizedBox(width: 18, height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.search),
                    label: Text(_lookingUp ? 'Looking up…' : 'Look up'),
                  ),
                ),
                const SizedBox(height: 22),
                _sectionTitle(Icons.restaurant_outlined, 'Product information'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  enabled: !_lookingUp,
                  decoration: const InputDecoration(labelText: 'Product name (required)'),
                  validator: _validateName,
                ),
                const SizedBox(height: 22),
                _sectionTitle(Icons.calendar_month_outlined, 'Expiration information'),
                const SizedBox(height: 12),
                FormField<DateTime>(
                  initialValue: _expiry,
                  validator: _validateDate,
                  builder: (field) => InkWell(
                    onTap: () => _pickDate(field),
                    borderRadius: BorderRadius.circular(16),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Expiration date (required)',
                        errorText: field.errorText,
                        prefixIcon: const Icon(Icons.event_outlined),
                        suffixIcon: const Icon(Icons.arrow_drop_down),
                      ),
                      child: Text(_expiry == null
                          ? 'Select a date' : formatDate(_expiry!)),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _sectionTitle(Icons.inventory_2_outlined, 'Additional information'),
                const SizedBox(height: 12),
                _extraField(),
                const SizedBox(height: 26),
                FilledButton.icon(
                  onPressed: busy ? null : _save,
                  icon: _saving ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(_editing ? Icons.check : Icons.add),
                  label: Text(_saving ? 'Saving…' : _editing ? 'Save changes' : 'Add'),
                ),
                const SizedBox(height: 8),
                TextButton(onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text('Cancel')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
