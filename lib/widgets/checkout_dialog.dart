import 'package:flutter/material.dart';
import '../models/order.dart';
import '../state/pos_state.dart';

class CheckoutDialog extends StatefulWidget {
  final PosState state;

  const CheckoutDialog({super.key, required this.state});

  @override
  State<CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<CheckoutDialog> {
  PaymentMethod _method = PaymentMethod.cash;
  final TextEditingController _cashController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cashController.text = widget.state.total.ceil().toString();
  }

  @override
  void dispose() {
    _cashController.dispose();
    super.dispose();
  }

  double get _cashReceived => double.tryParse(_cashController.text) ?? 0;
  double get _change => _cashReceived - widget.state.total;

  @override
  Widget build(BuildContext context) {
    final total = widget.state.total;
    final canConfirm =
        _method != PaymentMethod.cash || _cashReceived >= total - 0.01;

    return AlertDialog(
      title: const Text('Checkout'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Due: ฿${total.toStringAsFixed(2)}',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SegmentedButton<PaymentMethod>(
              segments: const [
                ButtonSegment(
                  value: PaymentMethod.cash,
                  label: Text('Cash'),
                  icon: Icon(Icons.payments_outlined),
                ),
                ButtonSegment(
                  value: PaymentMethod.qrPromptPay,
                  label: Text('QR'),
                  icon: Icon(Icons.qr_code),
                ),
                ButtonSegment(
                  value: PaymentMethod.card,
                  label: Text('Card'),
                  icon: Icon(Icons.credit_card),
                ),
              ],
              selected: {_method},
              onSelectionChanged: (val) => setState(() => _method = val.first),
            ),
            if (_method == PaymentMethod.cash) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _cashController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Cash Received (฿)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [100, 500, 1000].map((amt) {
                  return ActionChip(
                    label: Text('฿$amt'),
                    onPressed: () {
                      _cashController.text = amt.toString();
                      setState(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                _change >= 0
                    ? 'Change: ฿${_change.toStringAsFixed(2)}'
                    : 'Insufficient cash',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _change >= 0 ? Colors.green.shade700 : Colors.red,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: canConfirm
              ? () {
                  final order = widget.state.completeOrder(
                    paymentMethod: _method,
                    cashReceived: _cashReceived,
                  );
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Order ${order.id} completed! Change: ฿${order.change.toStringAsFixed(2)}',
                      ),
                    ),
                  );
                }
              : null,
          child: const Text('Confirm Payment'),
        ),
      ],
    );
  }
}
