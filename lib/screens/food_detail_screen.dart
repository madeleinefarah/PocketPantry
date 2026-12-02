import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../utils/pantry_rules.dart';
import '../utils/presentation.dart';
import '../widgets/status_badge.dart';
import 'food_form_screen.dart';

class FoodDetailScreen extends StatefulWidget {
  final FoodItem item;
  final PantryRules rules;
  final Future<void> Function(FoodItem) onSave;
  final Future<void> Function(String) onDelete;

  const FoodDetailScreen({super.key, required this.item, required this.rules,
    required this.onSave, required this.onDelete});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> with WidgetsBindingObserver {
  late FoodItem _item = widget.item;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {});
    }
  }

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute(builder: (_) => FoodFormScreen(
        rules: widget.rules,
        existingItem: _item,
        onSave: widget.onSave,
      )),
    );
    if (updated != null && mounted) setState(() => _item = updated);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${_item.name}?'),
        content: const Text('This item will be removed from your pantry.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await widget.onDelete(_item.id);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete item. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = daysLeft(_item.expiry, DateTime.now());
    final status = expiryStatus(days, widget.rules.soonThreshold);
    return Scaffold(
      appBar: AppBar(title: const Text('Food details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: mint,
                  borderRadius: BorderRadius.circular(24)),
              child: Column(
                children: [
                  const Icon(Icons.restaurant_outlined, size: 60, color: sage),
                  const SizedBox(height: 16),
                  Text(_item.name, textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  StatusBadge(status: status),
                  const SizedBox(height: 10),
                  Text(remainingDaysText(days),
                      style: TextStyle(fontSize: 17, color: statusColor(status))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.white,
              child: Column(
                children: [
                  ListTile(leading: const Icon(Icons.event_outlined),
                      title: const Text('Expiration date'),
                      subtitle: Text(formatDate(_item.expiry))),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(leading: const Icon(Icons.inventory_2_outlined),
                      title: Text(fieldLabel(widget.rules.extraField)),
                      subtitle: Text(_item.extraValue)),
                  if (_item.barcode != null) ...[
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(leading: const Icon(Icons.qr_code),
                        title: const Text('Barcode'),
                        subtitle: Text(_item.barcode!)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(onPressed: _deleting ? null : _edit,
                icon: const Icon(Icons.edit_outlined), label: const Text('Edit')),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _deleting ? null : _delete,
              icon: const Icon(Icons.delete_outline),
              label: Text(_deleting ? 'Deleting…' : 'Delete'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFAD3838),
                minimumSize: const Size(0, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
