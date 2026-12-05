import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../config/app_config.dart';
import '../models/bank_item.dart';
import '../models/payment_order.dart';
import '../services/bank_launcher_service.dart';
import '../services/clipboard_service.dart';
import '../widgets/bank_selector_tile.dart';
import '../widgets/copyable_field_tile.dart';
import '../widgets/privacy_toggle_button.dart';
import 'receipt_confirmation_screen.dart';

class PaymentCheckoutScreen extends StatefulWidget {
  final PaymentOrder initialOrder;
  final bool initialHideSensitiveData;

  const PaymentCheckoutScreen({
    super.key,
    required this.initialOrder,
    required this.initialHideSensitiveData,
  });

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  late bool _hideSensitiveData;
  late List<BankItem> _banks;
  bool _loadingBanks = true;
  bool _launchingBank = false;

  final TextEditingController _referenceController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  String? _screenshotPath;

  @override
  void initState() {
    super.initState();
    _hideSensitiveData = widget.initialHideSensitiveData;
    _banks = AppConfig.banks;
    _checkInstalledBanks();
  }

  @override
  void dispose() {
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _checkInstalledBanks() async {
    final List<BankItem> refreshed =
        await BankLauncherService.refreshInstalledStatus(AppConfig.banks);
    if (!mounted) return;
    setState(() {
      _banks = refreshed;
      _loadingBanks = false;
    });
  }

  String get _formattedAmount => widget.initialOrder.amountBs.toStringAsFixed(2);

  String get _allPaymentSummary {
    return 'Banco: ${widget.initialOrder.bankCode} - ${widget.initialOrder.bankName}\n'
        'Telefono: ${widget.initialOrder.destinationPhone}\n'
        'Cedula/RIF: ${widget.initialOrder.destinationId}\n'
        'Monto: Bs. $_formattedAmount\n'
        'Concepto: ${widget.initialOrder.concept}';
  }

  Future<void> _copyAllData() async {
    await ClipboardService.copyText(_allPaymentSummary);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Todos los datos del pago copiados al portapapeles'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _onBankSelected(BankItem bank) async {
    if (!bank.isEnabledForTesting) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${bank.name} es solo visual en Fase 1. Usa Banco de Venezuela.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    setState(() {
      _launchingBank = true;
    });

    final bool opened = await BankLauncherService.openBankAppOrFallback(bank);

    if (!mounted) return;
    setState(() {
      _launchingBank = false;
    });

    if (!opened) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo abrir la app del banco. Abre BDV manualmente y pega la referencia al volver.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _pasteReferenceFromClipboard() async {
    final String? pasted = await ClipboardService.pasteText();
    if (!mounted) return;
    if (pasted == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('El portapapeles esta vacio o no contiene texto.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    setState(() {
      _referenceController.text = pasted;
    });
  }

  Future<void> _pickScreenshot() async {
    final XFile? file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;
    setState(() {
      _screenshotPath = file.path;
    });
  }

  void _confirmOrder() {
    final String reference = _referenceController.text.trim();
    if (reference.isEmpty && _screenshotPath == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Pega el numero de referencia o adjunta una captura opcional para continuar.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final PaymentOrder completedOrder = widget.initialOrder.copyWith(
      referenceNumber: reference.isEmpty ? null : reference,
      screenshotPath: _screenshotPath,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptConfirmationScreen(
          order: completedOrder,
          hideSensitiveData: _hideSensitiveData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final PaymentOrder order = widget.initialOrder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Completar Pago'),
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.flowType == PaymentFlowType.purchase
                            ? 'ORDEN DE COMPRA'
                            : 'PAGO MOVIL',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.concept,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Bs. $_formattedAmount',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '1. Copia los datos para pagar',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              TextButton.icon(
                onPressed: _copyAllData,
                icon: const Icon(Icons.copy_all_rounded, size: 18),
                label: const Text('Copiar todo'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          CopyableFieldTile(
            label: 'Banco destino',
            rawValue: '${order.bankCode} - ${order.bankName}',
            hideValue: false,
            icon: Icons.account_balance_rounded,
          ),
          CopyableFieldTile(
            label: 'Telefono destino',
            rawValue: order.destinationPhone,
            hideValue: _hideSensitiveData,
            icon: Icons.phone_android_rounded,
          ),
          CopyableFieldTile(
            label: 'Cedula / RIF',
            rawValue: order.destinationId,
            hideValue: _hideSensitiveData,
            icon: Icons.badge_outlined,
          ),
          CopyableFieldTile(
            label: 'Monto a transferir',
            rawValue: _formattedAmount,
            hideValue: false,
            icon: Icons.attach_money_rounded,
          ),
          const SizedBox(height: 14),
          const Text(
            '2. Selecciona y abre tu banco',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Se abrira la app bancaria en tu telefono para que entres con tu huella o clave normal.',
            style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          if (_loadingBanks || _launchingBank)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            ..._banks.map(
              (BankItem bank) => BankSelectorTile(
                bank: bank,
                onTap: () => _onBankSelected(bank),
              ),
            ),
          const SizedBox(height: 16),
          const Text(
            '3. Verifica con referencia o captura',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _referenceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Numero de operacion / referencia',
                    hintText: 'Ej. 0049182736',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: _pasteReferenceFromClipboard,
                icon: const Icon(Icons.content_paste_rounded, size: 18),
                label: const Text('Pegar'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickScreenshot,
            icon: const Icon(Icons.image_outlined),
            label: Text(
              _screenshotPath == null
                  ? 'Adjuntar captura de pantalla (opcional)'
                  : 'Cambiar captura adjunta',
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          if (_screenshotPath != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(_screenshotPath!),
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _confirmOrder,
              icon: const Icon(Icons.verified_rounded),
              label: const Text('Registrar y verificar comprobante'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}