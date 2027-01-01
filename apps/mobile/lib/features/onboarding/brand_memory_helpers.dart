import 'package:flutter/material.dart';
import 'package:reelvani_api/reelvani_api.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Parses a `#RRGGBB` hex string safely, returning [fallback] if invalid.
Color parseBrandHex(String? hex, {Color fallback = AppColors.ok}) {
  if (hex == null) return fallback;
  final clean = hex.trim().replaceFirst('#', '');
  if (clean.length != 6) return fallback;
  final val = int.tryParse(clean, radix: 16);
  if (val == null) return fallback;
  return Color(0xFF000000 | val);
}

String localizeCategory(AppLocalizations l10n, String canonical) {
  switch (canonical) {
    case 'Farm fresh':
      return l10n.catFarmFresh;
    case 'Home kitchen':
      return l10n.catHomeKitchen;
    case 'Flour mill':
      return l10n.catFlourMill;
    case 'Cold-pressed oil':
      return l10n.catColdPressedOil;
    case 'Wholesale grain':
      return l10n.catWholesaleGrain;
    default:
      return canonical;
  }
}

String localizeLanguage(AppLocalizations l10n, String code) {
  switch (code) {
    case 'hi':
      return l10n.langHi;
    case 'mr':
      return l10n.langMr;
    case 'en':
      return l10n.langEn;
    default:
      return l10n.langGu;
  }
}

String readMemoryString(BrandMemoryItem item, String field, {String fallback = ''}) {
  final raw = item.valueJson[field];
  if (raw == null) return fallback;
  final v = raw.value;
  if (v is String) return v;
  return v.toString();
}

String formatMemoryChipLabel(AppLocalizations l10n, BrandMemoryItem item) {
  if (item.key == 'tone') {
    final tone = readMemoryString(item, 'value');
    return switch (tone) {
      'friendly' => l10n.toneFriendly,
      'professional' => l10n.toneProfessional,
      _ => l10n.toneWarm,
    };
  }
  if (item.key == 'caption_style') {
    final preset = readMemoryString(item, 'preset');
    return switch (preset) {
      'warm_pill' => l10n.captionWarmPill,
      'crisp_card' => l10n.captionCrispCard,
      _ => l10n.captionCleanBottom,
    };
  }
  if (item.key == 'rule_never_blame_customers') {
    return l10n.ruleNeverBlameCustomers;
  }
  final text = readMemoryString(item, 'text');
  return text.isNotEmpty ? text : item.key;
}
