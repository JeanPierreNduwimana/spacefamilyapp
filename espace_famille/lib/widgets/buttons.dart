import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class LoadingController extends ValueNotifier<bool> {
  LoadingController({bool initialLoading = false}) : super(initialLoading);

  void startLoading() => value = true;

  void stopLoading() => value = false;
}

///********************************************************************/////
/// MAIN BUTTON
/// *******************************************************************////

class MainButton extends StatelessWidget {
  final Future<void> Function()? onPressed;
  final String buttonLabel;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final Widget? icon;
  final IconAlignment iconAlignment;
  final bool mainButton;
  final bool bordered;
  final double? elevation;
  final LoadingController? loadingController;
  final bool? isLoading;

  const MainButton({
    super.key,
    this.buttonLabel = '',
    this.onPressed,
    this.foregroundColor,
    this.backgroundColor,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.mainButton = true,
    this.bordered = false,
    this.elevation,
    this.loadingController,
    this.isLoading,
  });

  bool _resolveLoadingState(bool controllerValue) {
    return (isLoading ?? false) || controllerValue;
  }

  final Color _primaryColor = Color(0xFF008DA8);
  final Color _secondaryColor = Colors.white;

  Color _getBackgroundColor() {
    if (backgroundColor != null) {
      return backgroundColor!;
    }

    if (mainButton) {
      return _primaryColor;
    } else {
      return _secondaryColor;
    }
  }

  Color _getForegroundColor() {
    if (foregroundColor != null) {
      return foregroundColor!;
    }

    if (mainButton) {
      return _secondaryColor;
    } else {
      return _primaryColor;
    }
  }

  Widget _buildButton(BuildContext context, bool isBusy) {
    return Flexible(
      child: ElevatedButton.icon(
        onPressed: onPressed == null || isBusy ? null : () async => onPressed!.call(),
        style: ElevatedButton.styleFrom(
          backgroundColor: _getBackgroundColor(),
          foregroundColor: _getForegroundColor(),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          elevation: elevation,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: bordered ? BorderSide(color: _getForegroundColor().withOpacity(0.4)) : BorderSide.none,
          ),
        ),
        icon: isBusy ? SizedBox.shrink() : SizedBox(height: 20, child: icon),
        iconAlignment: iconAlignment,
        label: Builder(
          builder: (context) {
            if (isBusy) {
              return SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: _getForegroundColor(), strokeWidth: 2.5),
              );
            } else {
              return Text(buttonLabel);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loadingController != null) {
      return ValueListenableBuilder<bool>(
        valueListenable: loadingController!,
        builder: (context, controllerValue, _) {
          final isBusy = _resolveLoadingState(controllerValue);
          return _buildButton(context, isBusy);
        },
      );
    }

    final isBusy = _resolveLoadingState(false);
    return _buildButton(context, isBusy);
  }
}

///********************************************************************/////
/// SMALL ICON BUTTON
/// *******************************************************************////

class SmallButton extends StatelessWidget {
  final void Function()? onPressed;
  final Future<void> Function()? onPressedAsync;
  final IconData iconData;
  final double elevation;
  final ShapeBorder shape;
  final double size;
  final double? iconSize;
  final bool secondaryButton;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final LoadingController? loadingController;
  final bool? isLoading;

  const SmallButton({
    super.key,
    this.onPressed,
    this.onPressedAsync,
    required this.iconData,
    this.elevation = 2,
    this.shape = const CircleBorder(),
    this.size = 36,
    this.iconSize,
    this.secondaryButton = false,
    this.backgroundColor,
    this.foregroundColor,
    this.loadingController,
    this.isLoading,
  });

  bool _resolveLoadingState(bool controllerValue) {
    return (isLoading ?? false) || controllerValue;
  }

  Color _getbackgroundColor() {
    if (backgroundColor != null) {
      return backgroundColor!;
    }

    if (secondaryButton) {
      return Colors.white;
    } else {
      return Colors.redAccent;
    }
  }

  Color _getforegroundColor() {
    if (foregroundColor != null) {
      return foregroundColor!;
    }

    if (secondaryButton) {
      return Colors.redAccent;
    } else {
      return Colors.white;
    }
  }

  Widget _buildButton(BuildContext context, bool isBusy) {
    return RawMaterialButton(
      onPressed: isBusy
          ? null
          : onPressedAsync != null
              ? () async => onPressedAsync!.call()
              : onPressed,
      elevation: elevation,
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      shape: shape,
      fillColor: _getbackgroundColor(),
      child: isBusy
          ? WidgetService().loadingCircle(size: size / 2)
          : Icon(iconData, color: _getforegroundColor(), size: iconSize),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loadingController != null) {
      return ValueListenableBuilder<bool>(
        valueListenable: loadingController!,
        builder: (context, controllerValue, _) {
          final isBusy = _resolveLoadingState(controllerValue);
          return _buildButton(context, isBusy);
        },
      );
    }

    final isBusy = _resolveLoadingState(false);
    return _buildButton(context, isBusy);
  }
}

///********************************************************************/////
/// SMALL TEXT BUTTON
/// *******************************************************************////

class SmallTextButton extends StatefulWidget {
  final void Function() onPressed;
  final String label;
  final bool bold;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const SmallTextButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.bold = true,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  State<SmallTextButton> createState() => _SmallTextButtonState();
}

class _SmallTextButtonState extends State<SmallTextButton> {
  bool _useStyle = false;

  @override
  Widget build(BuildContext context) {
    _useStyle = (widget.backgroundColor != null || widget.foregroundColor != null);

    return TextButton(
      onPressed: widget.onPressed,
      style: _useStyle
          ? ElevatedButton.styleFrom(
              backgroundColor: widget.backgroundColor,
              foregroundColor: widget.foregroundColor,
              side: widget.backgroundColor == null ? BorderSide(color: widget.foregroundColor!) : null,
            )
          : null,
      child: Text(
        widget.label,
        style: TextStyle(
          color: widget.foregroundColor ?? Colors.black,
          fontSize: 16,
          fontWeight: widget.bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
