class BankItem {
  final String id;
  final String name;
  final String code;
  final String androidPackageName;
  final String fallbackUrl;
  final bool isEnabledForTesting;
  final bool isInstalled;

  const BankItem({
    required this.id,
    required this.name,
    required this.code,
    required this.androidPackageName,
    required this.fallbackUrl,
    required this.isEnabledForTesting,
    this.isInstalled = false,
  });

  BankItem copyWith({
    bool? isInstalled,
  }) {
    return BankItem(
      id: id,
      name: name,
      code: code,
      androidPackageName: androidPackageName,
      fallbackUrl: fallbackUrl,
      isEnabledForTesting: isEnabledForTesting,
      isInstalled: isInstalled ?? this.isInstalled,
    );
  }
}