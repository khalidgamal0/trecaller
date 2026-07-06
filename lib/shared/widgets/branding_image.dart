import 'package:flutter/material.dart';

import '../../core/config/app_assets.dart';
import '../../core/theme/app_colors.dart';

/// Flutter port of iOS `BrandingImageView`.
///
/// Automatically switches between the default logo and [AppAssets.darkLogo]
/// based on the active [Brightness] resolved from [BuildContext].
/// This makes every call site reactively theme-aware without any extra props.
class BrandingImage extends StatelessWidget {
  const BrandingImage({
    super.key,
    this.height = 50,
    this.width,
    this.tintColor,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.errorBuilder,
  });

  final double height;
  final double? width;

  /// Optional tint applied only when rendering the **light** logo.
  /// When dark mode is active the [AppAssets.darkLogo] is used as-is.
  final Color? tintColor;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final ImageErrorWidgetBuilder? errorBuilder;

  /// Returns `true` when the effective theme brightness is [Brightness.dark].
  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark(context);
    final assetPath = isDark ? AppAssets.darkLogo : AppAssets.homeBranding;

    final image = Image.asset(
      assetPath,
      height: height,
      width: width,
      fit: fit,
      alignment: alignment,
      errorBuilder: errorBuilder,
    );

    Widget result;

    // Apply tint only for the light logo; the dark logo is pre-styled.
    if (tintColor == null || isDark) {
      result = image;
    } else {
      result = ColorFiltered(
        colorFilter: ColorFilter.mode(tintColor!, BlendMode.srcIn),
        child: image,
      );
    }

    if (isDark) {
      result = Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: const LinearGradient(
            colors: AppColors.neonGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: result,
      );
    }

    return result;
  }
}
