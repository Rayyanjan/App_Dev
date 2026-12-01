import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/grocery_cubit.dart';
import '../data/grocery_item.dart';

class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.item});
  final GroceryItem? item;
  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _qty = TextEditingController(text: '${widget.item?.quantity ?? 1}');
  late final _category = TextEditingController(text: widget.item?.category ?? 'General');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? 'Add item' : 'Edit item')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Name cannot be empty' : null,
            ),
            TextFormField(
              controller: _qty,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantity'),
              validator: (v) =>
                  (int.tryParse(v ?? '') ?? 0) < 1 ? 'Enter a quantity of 1 or more' : null,
            ),
            TextFormField(
              controller: _category,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final nav = Navigator.of(context);
                await context.read<GroceryCubit>().save(GroceryItem(
                      id: widget.item?.id,
                      name: _name.text.trim(),
                      quantity: int.parse(_qty.text),
                      category: _category.text.trim(),
                      bought: widget.item?.bought ?? false,
                    ));
                nav.pop();
              },
              child: const Text('Save'),
            ),
          ]),
        ),
      ),
    );
  }
}
