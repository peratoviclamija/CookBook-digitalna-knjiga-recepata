
import 'package:flutter/material.dart';
import '../models/shopping_item.dart';
import '../services/database_helper.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  List<ShoppingItem> _items = [];
  bool _isLoading = true;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await DatabaseHelper.instance.getShoppingItems();

    if (!mounted) return;

    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  Future<void> _showAddDialog() async {
    final nameController = TextEditingController();
    final quantityController = TextEditingController(text: '1');
    final unitController = TextEditingController(text: 'kom');

    final result = await showDialog<ShoppingItem>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Dodaj namirnicu'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Naziv namirnice',
                ),
              ),
              TextField(
                controller: quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Količina',
                ),
              ),
              TextField(
                controller: unitController,
                decoration: const InputDecoration(
                  labelText: 'Jedinica (kom, kg, l...)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Odustani'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final quantity = double.tryParse(
                  quantityController.text.replaceAll(',', '.'),
                );
                final unit = unitController.text.trim();

                if (name.isEmpty ||
                    quantity == null ||
                    quantity <= 0 ||
                    unit.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Unesi ispravne podatke.'),
                    ),
                  );
                  return;
                }

                Navigator.pop(
                  context,
                  ShoppingItem(
                    name: name,
                    quantity: quantity,
                    unit: unit,
                  ),
                );
              },
              child: const Text('Dodaj'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    quantityController.dispose();
    unitController.dispose();

    if (result == null) return;

    await DatabaseHelper.instance.addShoppingItem(result);
    await _loadItems();
  }

  Future<void> _generateFromPlanner() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generisanje liste'),
        content: const Text(
          'Sastojci iz recepata u sedmičnom planeru bit će '
              'dodani na postojeću listu kupovine. '
              'Ako si već generisala listu, nemoj ponavljati ovu radnju '
              'jer se količine mogu ponovo sabrati.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Odustani'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Generiši'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isGenerating = true;
    });

    try {
      await DatabaseHelper.instance.generateShoppingListFromMealPlan();
      await _loadItems();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lista kupovine je uspješno generisana!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Greška pri generisanju liste: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  Future<void> _toggleBought(ShoppingItem item, bool value) async {
    if (item.id == null) return;

    await DatabaseHelper.instance.updateShoppingItem(
      item.copyWith(isBought: value),
    );

    await _loadItems();
  }

  Future<void> _deleteItem(ShoppingItem item) async {
    if (item.id == null) return;

    await DatabaseHelper.instance.deleteShoppingItem(item.id!);
    await _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    final boughtCount = _items.where((item) => item.isBought).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista kupovine'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shopping_cart_outlined,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pregled kupovine',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Kupljeno: $boughtCount od ${_items.length}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed:
                _isGenerating ? null : _generateFromPlanner,
                icon: _isGenerating
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.auto_awesome),
                label: Text(
                  _isGenerating
                      ? 'Generisanje...'
                      : 'Generiši listu iz planera',
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: _items.isEmpty
                ? const Center(
              child: Text(
                'Lista kupovine je prazna.\n'
                    'Dodaj namirnicu ili generiši listu iz planera.',
                textAlign: TextAlign.center,
              ),
            )
                : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];

                return ListTile(
                  leading: Checkbox(
                    value: item.isBought,
                    onChanged: (value) {
                      if (value != null) {
                        _toggleBought(item, value);
                      }
                    },
                  ),
                  title: Text(
                    item.name,
                    style: TextStyle(
                      decoration: item.isBought
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  subtitle: Text(
                    '${item.quantity} ${item.unit}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    onPressed: () => _deleteItem(item),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
