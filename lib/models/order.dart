import 'product.dart';

enum PaymentMethod { cash, qrPromptPay, card }

class PosOrder {
  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double tax;
  final double total;
  final PaymentMethod paymentMethod;
  final double cashReceived;
  final double change;
  final DateTime createdAt;

  PosOrder({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.paymentMethod,
    required this.cashReceived,
    required this.change,
    required this.createdAt,
  });
}
