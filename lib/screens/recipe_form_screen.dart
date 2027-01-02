import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';

class _IngredientRow {
  final TextEditingController nameCtrl;
  final TextEditingController quantityCtrl;
  String unit;

  _IngredientRow({
    String name = '',
    String quantity = '',
    this.unit = 'g',
  })  : nameCtrl = TextEditingController(text: name),
        quantityCtrl = TextEditingController(text: quantity);

  void dispose() {
    nameCtrl.dispose();
    quantityCtrl.dispose();
  }
}

class RecipeFormScreen extends StatefulWidget {
  /// Ako je null -> dodavanje novog recepta (FR 5)
  /// Ako je proslijeđen -> izmjena postojećeg recepta (FR 6)
  final Recipe? recipe;

  const RecipeFormScreen({super.key, this.recipe});

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  static const List<String> _categories = [
    'doručak',
    'ručak',
    'večera',
    'desert',
  ];

  static const List<String> _units = [
    'g',
    'kg',
    'ml',
    'l',
    'kom',
    'kašika',
    'kašičica',
    'šolja',
  ];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _servingsCtrl;
  late final TextEditingController _prepTimeCtrl;
  late final TextEditingController _instructionsCtrl;
  late final TextEditingController _imageUrlCtrl;

  late String _selectedCategory;
  final List<_IngredientRow> _ingredientRows = [];

  bool get _isEditing => widget.recipe != null;

  @override
  void initState() {
    super.initState();
    final r = widget.recipe;

    _nameCtrl = TextEditingController(text: r?.name ?? '');
    _servingsCtrl = TextEditingController(text: r != null ? '${r.servings}' : '');
    _prepTimeCtrl = TextEditingController(text: r != null ? '${r.prepTime}' : '');
    _instructionsCtrl = TextEditingController(text: r?.instructions ?? '');
    _imageUrlCtrl = TextEditingController(text: r?.imageUrl ?? '');
    _selectedCategory = (r != null && _categories.contains(r.category))
        ? r.category
        : _categories.first;

    if (r != null && r.ingredients.isNotEmpty) {
      for (final ing in r.ingredients) {
        _ingredientRows.add(
          _IngredientRow(
            name: ing.name,
            quantity: ing.quantity.toString(),
            unit: _units.contains(ing.unit) ? ing.unit : _units.first,
          ),
        );
      }
    } else {
      // Bar jedan prazan red za početak
      _ingredientRows.add(_IngredientRow());
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _servingsCtrl.dispose();
    _prepTimeCtrl.dispose();
    _instructionsCtrl.dispose();
    _imageUrlCtrl.dispose();
    for (final row in _ingredientRows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addIngredientRow() {
    setState(() {
      _ingredientRows.add(_IngredientRow());
    });
  }

  void _removeIngredientRow(int index) {
    if (_ingredientRows.length <= 1) return;
    setState(() {
      _ingredientRows[index].dispose();
      _ingredientRows.removeAt(index);
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final ingredients = _ingredientRows.map((row) {
      final qtyText = row.quantityCtrl.text.trim().replaceAll(',', '.');
      return Ingredient(
        recipeId: widget.recipe?.id,
        name: row.nameCtrl.text.trim(),
        quantity: double.parse(qtyText),
        unit: row.unit,
      );
    }).toList();

    final imageUrl = _imageUrlCtrl.text.trim();

    final result = Recipe(
      id: widget.recipe?.id,
      name: _nameCtrl.text.trim(),
      category: _selectedCategory,
      servings: int.parse(_servingsCtrl.text.trim()),
      prepTime: int.parse(_prepTimeCtrl.text.trim()),
      instructions: _instructionsCtrl.text.trim(),
      isFavorite: widget.recipe?.isFavorite ?? false,
      imageUrl: imageUrl.isEmpty ? null : imageUrl,
      externalId: widget.recipe?.externalId,
      ingredients: ingredients,
    );

    // Vraća kreirani/izmijenjeni Recipe ekranu koji je otvorio formu
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Izmijeni recept' : 'Novi recept'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Sačuvaj'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Naziv recepta *',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Unesite naziv recepta' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategorija *',
                border: OutlineInputBorder(),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedCategory = v);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _servingsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Broj porcija *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Unesite broj > 0';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _prepTimeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Vrijeme (min) *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Unesite min > 0';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageUrlCtrl,
              decoration: const InputDecoration(
                labelText: 'URL slike (opciono)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sastojci',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: _addIngredientRow,
                  icon: const Icon(Icons.add),
                  label: const Text('Dodaj sastojak'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...List.generate(_ingredientRows.length, (index) {
              final row = _ingredientRows[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: TextFormField(
                        controller: row.nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Sastojak *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Obavezno'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: row.quantityCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Kol. *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final n = double.tryParse(
                            (v ?? '').trim().replaceAll(',', '.'),
                          );
                          if (n == null || n <= 0) return '> 0';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        initialValue: row.unit,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Jed.',
                          border: OutlineInputBorder(),
                        ),
                        items: _units
                            .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => row.unit = v);
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: _ingredientRows.length > 1
                          ? () => _removeIngredientRow(index)
                          : null,
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
            TextFormField(
              controller: _instructionsCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Uputstvo za pripremu *',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Unesite uputstvo za pripremu'
                  : null,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(_isEditing ? 'Sačuvaj izmjene' : 'Dodaj recept'),
            ),
          ],
        ),
      ),
    );
  }
}