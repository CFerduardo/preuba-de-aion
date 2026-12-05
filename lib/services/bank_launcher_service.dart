import 'dart:io';
import 'package:external_app_launcher/external_app_launcher.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/bank_item.dart';

class BankLauncherService {
  BankLauncherService._();

  static Future<bool> isBankAppInstalled(BankItem bank) async {
    if (!Platform.isAndroid || bank.androidPackageName.isEmpty) {
      return false;
    }

    try {
      final dynamic result = await LaunchApp.isAppInstalled(
        androidPackageName: bank.androidPackageName,
      );
      return result == true;
    } catch (_) {
      return false;
    }
  }

  static Future<List<BankItem>> refreshInstalledStatus(
    List<BankItem> banks,
  ) async {
    final List<BankItem> updated = <BankItem>[];
    for (final BankItem bank in banks) {
      final bool installed = await isBankAppInstalled(bank);
      updated.add(bank.copyWith(isInstalled: installed));
    }
    return updated;
  }

  static Future<bool> openBankAppOrFallback(BankItem bank) async {
    if (Platform.isAndroid && bank.androidPackageName.isNotEmpty) {
      try {
        final dynamic opened = await LaunchApp.openApp(
          androidPackageName: bank.androidPackageName,
          openStore: false,
        );
        if (opened == true || opened == 'app_opened') {
          return true;
        }
      } catch (_) {
        // Si falla la apertura directa, continuamos al respaldo web.
      }
    }

    return openFallbackUrl(bank.fallbackUrl);
  }

  static Future<bool> openFallbackUrl(String rawUrl) async {
    final String trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      return false;
    }

    final Uri? uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) {
      return false;
    }

    try {
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}