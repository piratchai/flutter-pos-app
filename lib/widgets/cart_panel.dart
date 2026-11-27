import 'package:flutter/material.dart';
import '../state/pos_state.dart';
import 'checkout_dialog.dart';

class CartPanel extends StatelessWidget {
  final PosState state;

  const CartPanel({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final cart = state.cart;

    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Current Order (${state.totalItemsInCart})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (cart.isNotEmpty)
                  TextButton.icon(
                    onPressed: state.clearCart,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Clear'),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: cart.isEmpty
                ? const Center(
                    child: Text(
                      'Tap products to add to order',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: cart.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return ListTile(
                        dense: true,
                        title: Text(
                          item.product.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '฿${item.product.price.toStringAsFixed(0)} x ${item.quantity}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () =>
                                  state.updateQuantity(item.product.id, -1),
                            ),
                            Text(
                              '${item.quantity}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () =>
                                  state.updateQuantity(item.product.id, 1),
                            ),
                            SizedBox(
                              width: 56,
                              child: Text(
                                '฿${item.subtotal.toStringAsFixed(0)}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SummaryRow('Subtotal', state.subtotal),
                const SizedBox(height: 4),
                _SummaryRow('VAT (7%)', state.tax),
                const SizedBox(height: 8),
                _SummaryRow('Total', state.total, isTotal: true),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: cart.isEmpty
                        ? null
                        : () => showDialog(
                              context: context,
                              builder: (_) => CheckoutDialog(state: state),
                            ),
                    icon: const Icon(Icons.payment),
                    label: Text(
                      'Charge ฿${state.total.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isTotal;

  const _SummaryRow(this.label, this.amount, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    final style = isTotal
        ? Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyMedium;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text('฿${amount.toStringAsFixed(2)}', style: style),
      ],
    );
  }
}
