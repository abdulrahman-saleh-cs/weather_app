import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// Set this to `true` to get the iOS look on EVERY device (handy to see the iOS
/// widgets on an Android emulator). Keep it `false` for the normal behaviour:
/// iOS look on iPhones, Material look on Android.
const bool kForceIosStyle = false;

/// `true` when the iOS look should be used on this device.
bool useIosStyle(BuildContext context) =>
    kForceIosStyle || Theme.of(context).platform == TargetPlatform.iOS;

/// The icon of a "back" button. It points the way the language reads: to the
/// left in English and to the right in Arabic. iPhones get the iOS chevron,
/// Android gets [material] (the arrow by default) and, in Arabic, [materialRtl].
///
/// The direction is chosen here, from the app's text direction, and the icon is
/// told not to flip itself again (`textDirection: ltr`), so it is right on every
/// device whatever the icon's own "mirror in right-to-left" flag says.
class AdaptiveBackIcon extends StatelessWidget {
  const AdaptiveBackIcon({
    super.key,
    this.color,
    this.size,
    this.material = Icons.arrow_back_rounded,
    this.materialRtl = Icons.arrow_forward_rounded,
  });

  final Color? color;
  final double? size;
  final IconData material;
  final IconData materialRtl;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final IconData icon = useIosStyle(context)
        ? (rtl ? CupertinoIcons.chevron_forward : CupertinoIcons.chevron_back)
        : (rtl ? materialRtl : material);
    return Icon(icon, color: color, size: size, textDirection: TextDirection.ltr);
  }
}

/// The ">" of a row that opens another screen: it points to the right in
/// English and to the left in Arabic (chosen here, like [AdaptiveBackIcon]).
class AdaptiveForwardIcon extends StatelessWidget {
  const AdaptiveForwardIcon({super.key, this.color, this.size});

  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Icon(
      rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
      color: color,
      size: size,
      textDirection: TextDirection.ltr,
    );
  }
}

/// A loading indicator (not a skeleton): the iOS spinner on iPhones and the
/// Material circle on Android.
class AdaptiveSpinner extends StatelessWidget {
  const AdaptiveSpinner({
    super.key,
    this.color = Colors.white,
    this.size,
    this.strokeWidth = 4,
  });

  final Color color;

  /// Width and height. When `null`, the platform's usual size is used.
  final double? size;

  /// Thickness of the Material circle (ignored by the iOS spinner).
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    if (useIosStyle(context)) {
      return CupertinoActivityIndicator(
        color: color,
        radius: (size ?? 28) / 2,
      );
    }
    final indicator = CircularProgressIndicator(
      color: color,
      strokeWidth: strokeWidth,
    );
    if (size == null) return indicator;
    return SizedBox(width: size, height: size, child: indicator);
  }
}

/// A short message. On iPhones it is a small alert with an OK button (iOS has
/// no snack bars); on Android it is the usual floating snack bar.
void showAdaptiveMessage(
  BuildContext context,
  String message, {
  String? title,
  Color snackBarColor = const Color(0xFF1F2447),
}) {
  if (useIosStyle(context)) {
    showCupertinoDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: title == null ? null : Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogContext.l10n.ok),
          ),
        ],
      ),
    );
    return;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: snackBarColor,
      ),
    );
}
