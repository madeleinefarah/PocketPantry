import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../services/storage_service.dart';
import '../utils/inventory_sort.dart';
import '../utils/pantry_rules.dart';
import '../utils/presentation.dart';
import '../widgets/status_badge.dart';
import 'food_detail_screen.dart';
import 'food_form_screen.dart';

class HomeScreen extends StatefulWidget {
  final PantryRules rules;
  const HomeScreen({super.key, required this.rules});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _storage = StorageService();
  List<FoodItem> _items = [];
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Recompute expiration labels when returning to the application.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {});
    }
  }

  Future<void> _load() async {
    try {
      final loaded = await _storage.loadProducts();
      sortInventory(loaded, widget.rules);
      if (!mounted) return;
      setState(() {
        _items = loaded;
        _loading = false;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  // Save a copy first so failed persistence cannot discard the old list.
  Future<void> _save(FoodItem item) async {
    final updated = List<FoodItem>.of(_items);
    final index = updated.indexWhere((existing) => existing.id == item.id);
    if (index < 0) {
      updated.add(item);
    } else {
      updated[index] = item;
    }
    sortInventory(updated, widget.rules);
    await _storage.saveProducts(updated);
    if (mounted) setState(() => _items = updated);
  }

  Future<void> _remove(String id) async {
    final updated = _items.where((item) => item.id != id).toList();
    sortInventory(updated, widget.rules);
    await _storage.saveProducts(updated);
    if (mounted) setState(() => _items = updated);
  }

  Future<void> _openAdd() async {
    await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute(
        builder: (_) => FoodFormScreen(rules: widget.rules, onSave: _save),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openDetail(FoodItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FoodDetailScreen(
          item: item,
          rules: widget.rules,
          onSave: _save,
          onDelete: _remove,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final threshold = widget.rules.soonThreshold;
    final counts = {for (final status in ExpiryStatus.values) status: 0};
    for (final item in _items) {
      final status = expiryStatus(daysLeft(item.expiry, today), threshold);
      counts[status] = counts[status]! + 1;
    }

    return Scaffold(
      appBar: AppBar(title: Text('PocketPantry (${_items.length})')),
      floatingActionButton: _loading || _loadFailed
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAdd,
              backgroundColor: sage,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Add food item'),
            ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadFailed
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load your pantry.'),
                        TextButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 104),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: mint,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Your fresh start',
                                      style: TextStyle(
                                        color: darkGreen,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      )),
                                  SizedBox(height: 6),
                                  Text('Keep track. Stay fresh. Waste less.',
                                      style: TextStyle(color: muted)),
                                ],
                              ),
                            ),
                            SizedBox(width: 10),
                            Icon(Icons.eco_outlined, color: sage, size: 52),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(child: _SummaryTile(status: ExpiryStatus.expired,
                              count: counts[ExpiryStatus.expired]!)),
                          const SizedBox(width: 8),
                          Expanded(child: _SummaryTile(status: ExpiryStatus.soon,
                              count: counts[ExpiryStatus.soon]!)),
                          const SizedBox(width: 8),
                          Expanded(child: _SummaryTile(status: ExpiryStatus.ok,
                              count: counts[ExpiryStatus.ok]!)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text('Your pantry',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(widget.rules.sortByExpiry
                          ? 'Sorted by expiration date'
                          : 'Sorted by name',
                          style: const TextStyle(color: muted)),
                      const SizedBox(height: 12),
                      if (_items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 42),
                          child: Column(
                            children: [
                              const Icon(Icons.kitchen_outlined, color: sage, size: 68),
                              const SizedBox(height: 16),
                              const Text('Your pantry is empty.',
                                  style: TextStyle(fontSize: 18,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              const Text('Add your first food item to get started.',
                                  textAlign: TextAlign.center),
                              const SizedBox(height: 16),
                              FilledButton.icon(onPressed: _openAdd,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add food item')),
                            ],
                          ),
                        ),
                      for (final item in _items)
                        _FoodCard(
                          item: item,
                          days: daysLeft(item.expiry, today),
                          status: expiryStatus(daysLeft(item.expiry, today), threshold),
                          onTap: () => _openDetail(item),
                        ),
                    ],
                  ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final ExpiryStatus status;
  final int count;
  const _SummaryTile({required this.status, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
      decoration: BoxDecoration(
        color: statusBackground(status),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text('$count', style: TextStyle(fontSize: 25,
              fontWeight: FontWeight.bold, color: statusColor(status))),
          Text(statusLabel(status), style: TextStyle(color: statusColor(status))),
        ],
      ),
    );
  }
}

class _FoodCard extends StatelessWidget {
  final FoodItem item;
  final int days;
  final ExpiryStatus status;
  final VoidCallback onTap;
  const _FoodCard({required this.item, required this.days,
    required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: mint, borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.restaurant_outlined, color: sage),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(item.extraValue, style: const TextStyle(color: muted)),
                    const SizedBox(height: 4),
                    Text(remainingDaysText(days),
                        style: TextStyle(color: statusColor(status))),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: status),
              const Icon(Icons.chevron_right, size: 20, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
