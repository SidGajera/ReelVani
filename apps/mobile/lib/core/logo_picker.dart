import 'dart:typed_data';
import 'package:crypto/crypto.dart';

enum LogoSource { gallery, camera }

class PickedLogo {
  const PickedLogo({
    required this.bytes,
    required this.mime,
    required this.filename,
    required this.dominantHex,
    this.croppedSquare = true,
  });

  final Uint8List bytes;
  final String mime;
  final String filename;
  final String dominantHex;
  final bool croppedSquare;

  String get sha256Hex => sha256.convert(bytes).toString();
}

/// Abstract logo picker + square cropper service.
/// Widget tests inject a fake; production wires platform gallery/camera plugins.
abstract interface class LogoPickerService {
  Future<PickedLogo?> pickAndCropSquare(LogoSource source);
}

/// Default safe fallback until native image_picker/cropper plugins are configured for release builds.
/// Returns null gracefully rather than throwing MissingPluginException.
class UnconfiguredLogoPickerService implements LogoPickerService {
  const UnconfiguredLogoPickerService();

  @override
  Future<PickedLogo?> pickAndCropSquare(LogoSource source) async => null;
}
