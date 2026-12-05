import '../models/bank_item.dart';
//import '../models/payment_order.dart';

class AppConfig {
  AppConfig._();

  // Datos reales de prueba para Banco de Venezuela (BDV)
  // Puedes cambiarlos segun pruebes en tu cuenta o con tu companero.
  static const String bdvBankCode = '0102';
  static const String bdvBankName = 'Banco de Venezuela';
  static const String bdvPackageName = 've.com.bdv.app';
  static const String bdvWebUrl = 'https://www.bancodevenezuela.com';
  static const String bdvDestinationPhone = '04120000000';
  static const String bdvDestinationId = 'V-12345678';

  // Productos de ejemplo para el modo "Comprar algo"
  static const List<DemoProduct> demoProducts = [
    DemoProduct(
      id: 'prod_1',
      title: 'Cafe de Especialidad (250g)',
      description: 'Producto de prueba para validar flujo de compra.',
      amountBs: 15.00,
    ),
    DemoProduct(
      id: 'prod_2',
      title: 'Licencia Mensual de Prueba',
      description: 'Compra de ejemplo con monto fijo en bolivares.',
      amountBs: 30.00,
    ),
    DemoProduct(
      id: 'prod_3',
      title: 'Suscripcion Demo Pro',
      description: 'Item de prueba para simular orden comercial.',
      amountBs: 50.00,
    ),
  ];

  // Lista de bancos: BDV activo para pruebas reales; otros solo visuales en Fase 1.
  static const List<BankItem> banks = [
    BankItem(
      id: 'bdv',
      name: bdvBankName,
      code: bdvBankCode,
      androidPackageName: bdvPackageName,
      fallbackUrl: bdvWebUrl,
      isEnabledForTesting: true,
    ),
    BankItem(
      id: 'banesco',
      name: 'Banesco',
      code: '0134',
      androidPackageName: 'com.banesco.banescolinea',
      fallbackUrl: 'https://www.banesco.com',
      isEnabledForTesting: false,
    ),
    BankItem(
      id: 'mercantil',
      name: 'Mercantil',
      code: '0105',
      androidPackageName: 've.com.mercantil.movil',
      fallbackUrl: 'https://www.mercantilbanco.com',
      isEnabledForTesting: false,
    ),
    BankItem(
      id: 'provincial',
      name: 'BBVA Provincial',
      code: '0108',
      androidPackageName: 'com.provincial.movil',
      fallbackUrl: 'https://www.provincial.com',
      isEnabledForTesting: false,
    ),
  ];
}

class DemoProduct {
  final String id;
  final String title;
  final String description;
  final double amountBs;

  const DemoProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.amountBs,
  });
}