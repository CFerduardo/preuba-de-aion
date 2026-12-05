import 'dart:io';
import 'package:flutter/material.dart';
import '../models/payment_order.dart';

class ReceiptConfirmationScreen extends StatelessWidget {
  final PaymentOrder order;
  final bool hideSensitiveData;

  const ReceiptConfirmationScreen({
    super.key,
    required this.order,
    required this.hideSensitiveData,
  });

  String get _phoneDisplay {
    if (!hideSensitiveData || order.destinationPhone.length < 4) {
      return order.destinationPhone;
    }
    return '04XX-XXX-${order.destinationPhone.substring(order.destinationPhone.length - 4)}';
  }

  String get _idDisplay {
    if (!hideSensitiveData || order.destinationId.length < 3) {
      return order.destinationId;
    }
    return 'V-•••••${order.destinationId.substring(order.destinationId.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comprobante en Aion'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 52,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Comprobante registrado',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bs. ${order.amountBs.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _DetailRow(label: 'Orden', value: order.id),
                  _DetailRow(label: 'Concepto', value: order.concept),
                  _DetailRow(
                    label: 'Banco',
                    value: '${order.bankCode} - ${order.bankName}',
                  ),
                  _DetailRow(label: 'Telefono', value: _phoneDisplay),
                  _DetailRow(label: 'Cedula / RIF', value: _idDisplay),
                  _DetailRow(
                    label: 'Referencia',
                    value: order.referenceNumber ?? 'No ingresada (solo captura)',
                  ),
                ],
              ),
            ),
          ),
          if (order.screenshotPath != null) ...[
            const SizedBox(height: 14),
            const Text(
              'Captura adjunta',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                File(order.screenshotPath!),
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
              },
              child: const Text('Volver al inicio de Aion'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}