import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/grocery_cubit.dart';
import '../cubit/grocery_state.dart';
import 'item_form_screen.dart';

class GroceryListScreen extends StatelessWidget {
  const GroceryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Grocery List')),
      body: BlocBuilder<GroceryCubit, GroceryState>(
        builder: (context, state) => switch (state) {
          GroceryLoading() => const Center(child: CircularProgressIndicator()),
          GroceryEmpty() => const Center(child: Text('No items yet')),
          GroceryError(:final message) => Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(message),
                ElevatedButton(
                  onPressed: () => context.read<GroceryCubit>().load(),
                  child: const Text('Retry'),
                ),
              ]),
            ),
          GroceryLoaded(:final items) => ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                return Padding(
                  padding: const EdgeInsets.all(8), 
                  child: ListTile(
                    leading: Checkbox(
                      key: Key('bought_${item.id}'),
                      value: item.bought,
                      onChanged: (_) => context.read<GroceryCubit>().toggleBought(item),
                    ),
                    title: Text(item.name,
                        style: TextStyle(
                            decoration: item.bought ? TextDecoration.lineThrough : null)),
                    subtitle: Text('${item.quantity} • ${item.category}'),
                    onTap: () => _openForm(context, item: item),
                    trailing: IconButton(
                      key: Key('delete_${item.id}'),
                      icon: const Icon(Icons.delete),
                      onPressed: () => context.read<GroceryCubit>().delete(item),
                    ),
                  ),
                );
              },
            ),
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openForm(BuildContext context, {item}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<GroceryCubit>(),
          child: ItemFormScreen(item: item),
        ),
      ),
    );
  }
}