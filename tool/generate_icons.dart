// Icon pipeline entry point (`dart run tool/generate_icons.dart`, after tool/render_icons.sh); stages and
// masters: dev/ai/platform.md. Everything but the macOS subprocess also runs in `flutter test`.

// Dev CLI script (not app code): progress is deliberately printed to the
// console — a logging framework would be overkill here.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:image/image.dart' as img;

const masterPath = 'assets/icon/icon.png';
const webTargets = {
  'docs/assets/icon-32.png': 32,
  'docs/assets/icon-192.png': 192,
  'docs/assets/icon-512.png': 512,
  'docs/assets/icon.png': 1024,
};
const webAppleTouchPath = 'docs/assets/apple-touch-icon.png';
const webFaviconPath = 'docs/favicon.ico';
const webFaviconSizes = [16, 32, 48];
// Brand background (#0A0F0C, CORPORATE_DESIGN.md) behind the opaque apple-touch icon.
const _tileBackground = (r: 0x0A, g: 0x0F, b: 0x0C);
const linuxTargets = {'icons/icon-512.png': 512, 'icons/icon-192.png': 192};
const windowsIconPath = 'windows/runner/resources/app_icon.ico';
const windowsIconSizes = [16, 32, 48, 64, 128, 256];

Future<void> main() async {
  await _runFlutterLauncherIcons();
  print('==> Linux (Hicolor-Icons aus $masterPath)');
  for (final p in generateLinuxIcons()) {
    print('Geschrieben: $p');
  }
  print('==> Windows (Multi-Size-ICO aus $masterPath)');
  print('Geschrieben: ${generateWindowsIcon()}');
  print('==> Website (Favicons aus $masterPath)');
  for (final p in generateWebIcons()) {
    print('Geschrieben: $p');
  }
}

Future<void> _runFlutterLauncherIcons() async {
  print('==> macOS (flutter_launcher_icons)');
  final process = await Process.start('dart', ['run', 'flutter_launcher_icons'], mode: ProcessStartMode.inheritStdio);
  final code = await process.exitCode;
  if (code != 0) {
    stderr.writeln('flutter_launcher_icons ist mit Code $code fehlgeschlagen.');
    exit(code);
  }
}

/// Scales the master PNG to the Linux hicolor sizes and writes them. Pure
/// (reads [master], writes the [targets] paths); returns the written paths.
/// Throws if the master can't be decoded — no `exit()` so it's test-safe.
List<String> generateLinuxIcons({String master = masterPath, Map<String, int> targets = linuxTargets}) {
  final decoded = _decodeMaster(master);
  final written = <String>[];
  for (final entry in targets.entries) {
    File(entry.key).writeAsBytesSync(img.encodePng(_scaled(decoded, entry.value)));
    written.add(entry.key);
  }
  return written;
}

/// Writes the website's raster icons from the transparent master: PNG favicons/manifest icons ([targets]), a
/// multi-size `favicon.ico` for clients that ask for `/favicon.ico` blindly, and an apple-touch icon on the brand
/// background (iOS fills transparency with black). Pure like [generateLinuxIcons].
List<String> generateWebIcons({String master = masterPath, Map<String, int> targets = webTargets}) {
  final decoded = _decodeMaster(master);
  final written = <String>[];
  for (final entry in targets.entries) {
    File(entry.key).writeAsBytesSync(img.encodePng(_scaled(decoded, entry.value)));
    written.add(entry.key);
  }
  final touch = img.Image(width: 180, height: 180, numChannels: 4)
    ..clear(img.ColorRgba8(_tileBackground.r, _tileBackground.g, _tileBackground.b, 255));
  // The mark at ~2/3 of the tile, like the macOS icon, so iOS' corner rounding never clips it.
  img.compositeImage(touch, _scaled(decoded, 120), dstX: 30, dstY: 30);
  File(webAppleTouchPath).writeAsBytesSync(img.encodePng(touch));
  written.add(webAppleTouchPath);
  final ico = img.IcoEncoder().encodeImages([for (final size in webFaviconSizes) _scaled(decoded, size)]);
  File(webFaviconPath).writeAsBytesSync(ico);
  written.add(webFaviconPath);
  return written;
}

img.Image _decodeMaster(String master) {
  final decoded = img.decodePng(File(master).readAsBytesSync());
  if (decoded == null) throw StateError('Konnte $master nicht dekodieren.');
  return decoded;
}

img.Image _scaled(img.Image source, int size) =>
    img.copyResize(source, width: size, height: size, interpolation: img.Interpolation.average);

/// Builds a proper multi-resolution .ico ([sizes], 16..256px) from the master
/// and writes it to [out]; returns the written path. Pure like
/// [generateLinuxIcons]. `flutter_launcher_icons`' own Windows generator only
/// ever writes a single 256px frame (`WindowsIconGenerator._generateIcon`),
/// which Explorer/taskbar/Start-Menü for a shortcut/exe render blank instead
/// of downscaling — hence generating this ourselves instead of relying on
/// its Windows target (disabled in pubspec.yaml).
String generateWindowsIcon({
  String master = masterPath,
  String out = windowsIconPath,
  List<int> sizes = windowsIconSizes,
}) {
  final decoded = _decodeMaster(master);
  final frames = [for (final size in sizes) _scaled(decoded, size)];
  File(out).writeAsBytesSync(img.IcoEncoder().encodeImages(frames));
  return out;
}
