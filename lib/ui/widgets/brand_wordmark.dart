import 'package:material_ui/material_ui.dart';

/// Asset path of the gecko mark, rendered from `assets/icon/finanzgecko.svg` by `tool/render_icons.sh`.
const kBrandMarkAsset = 'assets/logo/finanzgecko-256.png';

/// Gecko mark + "FinanzGecko" — the brand wordmark of header and splash.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, required this.height, required this.style});

  /// Height of the mark; the text keeps its own [style] size.
  final double height;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The mark is always mint: logos are exempt from the *Text contrast rule (dev/ai/design-tokens.md).
        Image.asset(kBrandMarkAsset, height: height, filterQuality: FilterQuality.medium, excludeFromSemantics: true),
        SizedBox(width: height * 0.4),
        Text('FinanzGecko', style: style),
      ],
    );
  }
}
