import 'package:flutter/material.dart';
import 'screens/order_history_screen.dart';
import 'state/pos_state.dart';
import 'widgets/cart_panel.dart';
import 'widgets/product_grid.dart';

void main() {
  runApp(const PosApp());
}

class PosApp extends StatelessWidget {
  const PosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const PosHomeScreen(),
    );
  }
}

class PosHomeScreen extends StatefulWidget {
  const PosHomeScreen({super.key});

  @override
  State<PosHomeScreen> createState() => _PosHomeScreenState();
}

class _PosHomeScreenState extends State<PosHomeScreen> {
  final PosState _state = PosState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final isWide = MediaQuery.of(context).size.width >= 760;

        return Scaffold(
          appBar: AppBar(
            title: const Text('OpenBot POS'),
            actions: [
              IconButton(
                tooltip: 'Order History',
                icon: const Icon(Icons.receipt_long),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderHistoryScreen(state: _state),
                    ),
                  );
                },
              ),
            ],
          ),
          body: isWide
              ? Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: ProductGrid(state: _state),
                    ),
                    const VerticalDivider(width: 1),
                    SizedBox(
                      width: 360,
                      child: CartPanel(state: _state),
                    ),
                  ],
                )
              : ProductGrid(state: _state),
          floatingActionButton: isWide
              ? null
              : FloatingActionButton.extended(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => SizedBox(
                        height: MediaQuery.of(context).size.height * 0.75,
                        child: CartPanel(state: _state),
                      ),
                    );
                  },
                  icon: const Icon(Icons.shopping_cart),
                  label: Text(
                    '${_state.totalItemsInCart} • ฿${_state.total.toStringAsFixed(0)}',
                  ),
                ),
        );
      },
    );
  }
}
