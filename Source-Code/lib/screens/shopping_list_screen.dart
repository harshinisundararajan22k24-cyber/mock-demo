import 'package:material_ui/material_ui.dart';

class ShoppingItem {
  ShoppingItem({
    required this.name,
    required this.quantity,
    required this.price,
    this.purchased = false,
  });

  final String name;
  final int quantity;
  final double price;
  bool purchased;

  double get lineTotal => quantity * price;
}

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final List<ShoppingItem> _items = [
    ShoppingItem(
      name: 'Chicken & Brown Rice Kibble (2 kg)',
      quantity: 1,
      price: 14.50,
    ),
    ShoppingItem(
      name: 'Turkey & Vegetable Stew Cans',
      quantity: 4,
      price: 2.75,
    ),
    ShoppingItem(
      name: 'Salmon & Pea Indoor Kibble (1 kg)',
      quantity: 1,
      price: 11.00,
      purchased: true,
    ),
  ];

  double get _totalCost =>
      _items.fold(0, (sum, item) => sum + item.lineTotal);

  double get _remainingCost => _items
      .where((i) => !i.purchased)
      .fold(0, (sum, item) => sum + item.lineTotal);

  Future<void> _showAddItemDialog() async {
    final nameController = TextEditingController();
    final qtyController = TextEditingController(text: '1');
    final priceController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Shopping Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Food Name',
                hintText: 'e.g. Tuna in Broth Pouch',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: qtyController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Qty',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Price (\$)',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              final qty = int.tryParse(qtyController.text.trim()) ?? 1;
              final price = double.tryParse(priceController.text.trim()) ?? 0;
              if (name.isNotEmpty && qty > 0 && price >= 0) {
                setState(() {
                  _items.add(
                    ShoppingItem(name: name, quantity: qty, price: price),
                  );
                });
              }
              Navigator.of(context).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    nameController.dispose();
    qtyController.dispose();
    priceController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet Food Shopping List'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddItemDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Item'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Estimate',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '\$${_totalCost.toStringAsFixed(2)}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Remaining',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '\$${_remainingCost.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ..._items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: Checkbox(
                    value: item.purchased,
                    onChanged: (val) =>
                        setState(() => item.purchased = val ?? false),
                  ),
                  title: Text(
                    item.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration:
                          item.purchased ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text(
                    'Qty: ${item.quantity} × \$${item.price.toStringAsFixed(2)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '\$${item.lineTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            setState(() => _items.removeAt(index)),
                        icon: const Icon(Icons.delete_outline_rounded),
                        tooltip: 'Remove',
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
