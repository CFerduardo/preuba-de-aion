import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/payment_order.dart';
import '../widgets/privacy_toggle_button.dart';
import 'payment_checkout_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hideSensitiveData = false;
  final TextEditingController _amountController =
      TextEditingController(text: '20.00');
  final TextEditingController _conceptController =
      TextEditingController(text: 'Pago movil de prueba');

  @override
  void dispose() {
    _amountController.dispose();
    _conceptController.dispose();
    super.dispose();
  }

  void _openCheckout(PaymentOrder order) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PaymentCheckoutScreen(
          initialOrder: order,
          initialHideSensitiveData: _hideSensitiveData,
        ),
      ),
    );
  }

  void _startPurchase(DemoProduct product) {
    final PaymentOrder order = PaymentOrder(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      flowType: PaymentFlowType.purchase,
      concept: product.title,
      amountBs: product.amountBs,
      bankCode: AppConfig.bdvBankCode,
      bankName: AppConfig.bdvBankName,
      destinationPhone: AppConfig.bdvDestinationPhone,
      destinationId: AppConfig.bdvDestinationId,
      createdAt: DateTime.now(),
    );
    _openCheckout(order);
  }

  void _startMobilePayment() {
    final String normalized =
        _amountController.text.trim().replaceAll(',', '.');
    final double? parsedAmount = double.tryParse(normalized);

    if (parsedAmount == null || parsedAmount <= 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Ingresa un monto valido mayor a 0 en Bs.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final String concept = _conceptController.text.trim().isEmpty
        ? 'Pago movil directo'
        : _conceptController.text.trim();

    final PaymentOrder order = PaymentOrder(
      id: 'PM-${DateTime.now().millisecondsSinceEpoch}',
      flowType: PaymentFlowType.mobilePayment,
      concept: concept,
      amountBs: parsedAmount,
      bankCode: AppConfig.bdvBankCode,
      bankName: AppConfig.bdvBankName,
      destinationPhone: AppConfig.bdvDestinationPhone,
      destinationId: AppConfig.bdvDestinationId,
      createdAt: DateTime.now(),
    );
    _openCheckout(order);
  }

  String _maskedPhone(String phone) {
    if (phone.length < 4) return '••••';
    return '04XX-XXX-${phone.substring(phone.length - 4)}';
  }

  String _maskedId(String id) {
    if (id.length < 3) return '••••';
    return 'V-•••••${id.substring(id.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.bolt_rounded),
            SizedBox(width: 8),
            Text(
              'Aion',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.4),
            ),
          ],
        ),
        actions: [
          PrivacyToggleButton(
            hideSensitiveData: _hideSensitiveData,
            onToggle: () {
              setState(() {
                _hideSensitiveData = !_hideSensitiveData;
              });
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primaryContainer,
                  colorScheme.secondaryContainer.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fase 1 • Prueba en BDV',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Compra o envia Pago Movil con salto rapido a tu banco',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Destino BDV: ${_hideSensitiveData ? _maskedPhone(AppConfig.bdvDestinationPhone) : AppConfig.bdvDestinationPhone} • ${_hideSensitiveData ? _maskedId(AppConfig.bdvDestinationId) : AppConfig.bdvDestinationId}',
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Hacer un Pago Movil directo',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Monto en Bolivares (Bs.)',
                      prefixIcon: Icon(Icons.payments_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _conceptController,
                    decoration: const InputDecoration(
                      labelText: 'Concepto o nota de prueba',
                      prefixIcon: Icon(Icons.edit_note_rounded),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _startMobilePayment,
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Continuar con Pago Movil'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'O compra un item de prueba',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...AppConfig.demoProducts.map((DemoProduct product) {
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              color: colorScheme.surfaceContainerLowest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primaryContainer,
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: colorScheme.primary,
                  ),
                ),
                title: Text(
                  product.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(product.description),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Bs. ${product.amountBs.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Comprar',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                onTap: () => _startPurchase(product),
              ),
            );
          }),
        ],
      ),
    );
  }
}