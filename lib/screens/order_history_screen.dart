import 'package:flutter/material.dart';
import '../state/pos_state.dart';

class OrderHistoryScreen extends StatelessWidget {
  final PosState state;

  const OrderHistoryScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final orders = state.orders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Orders: ${orders.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  'Today Sales: ฿${state.todaySales.toStringAsFixed(2)}',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? const Center(child: Text('No completed orders yet'))
                : ListView.separated(
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return ExpansionTile(
                        title: Text(
                          '${order.id} • ฿${order.total.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${order.paymentMethod.name.toUpperCase()} • ${order.items.length} items',
                        ),
                        children: order.items
                            .map(
                              (item) => ListTile(
                                dense: true,
                                title: Text(item.product.name),
                                trailing: Text(
                                  '${item.quantity} x ฿${item.product.price.toStringAsFixed(0)}',
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
