import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

import 'buttons_busy_gate.dart';

///********************************************************************/////
/// MAIN BUTTON
/// *******************************************************************////

class MainButton extends StatefulWidget {
  final ButtonsBusyGate busyGate;
  final Future<void> Function()? onPressed;
  final String buttonLabel;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final Widget? icon;
  final IconAlignment iconAlignment;
  final bool mainButton;
  final bool bordered;
  final double? elevation;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final double borderRadius;

  const MainButton({
    super.key,
    this.buttonLabel = '',
    required this.busyGate,
    this.onPressed,
    this.foregroundColor,
    this.backgroundColor,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.mainButton = true,
    this.bordered = false,
    this.elevation,
    this.padding,
    this.textStyle,
    this.borderRadius = 16,
  });

  @override
  State<MainButton> createState() => _MainButtonState();
}

class _MainButtonState extends State<MainButton> {
  bool _loadingStateTrigger = false;
  final Color _primaryColor = Colors.red; //Color(0xFF008DA8);
  final Color _secondaryColor = Colors.white;

  Color _getBackgroundColor() {
    if (widget.busyGate.busy && !_loadingStateTrigger) {
      return Colors.grey;
    }

    if (widget.backgroundColor != null) {
      return widget.backgroundColor!;
    }

    if (widget.mainButton) {
      return _primaryColor;
    } else {
      return _secondaryColor;
    }
  }

  Color _getForegroundColor() {
    if (widget.busyGate.busy && !_loadingStateTrigger) {
      return Colors.white;
    }
    if (widget.foregroundColor != null) {
      return widget.foregroundColor!;
    }

    if (widget.mainButton) {
      return _secondaryColor;
    } else {
      return _primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.busyGate,
      builder: (context, _) {
        final disabled = widget.busyGate.busy && !_loadingStateTrigger;
        return ElevatedButton.icon(
          onPressed: (widget.onPressed == null || disabled)
              ? null
              : () async {
                  if (_loadingStateTrigger) return;
                  if (!widget.busyGate.tryLock()) return;

                  setState(() => _loadingStateTrigger = true);

                  try {
                    await widget.onPressed!.call();
                  } catch (e, st) {
                    rethrow; // ou gère sans rethrow si tu préfères
                  } finally {
                    widget.busyGate.unlock();
                    if (mounted) {
                      setState(() => _loadingStateTrigger = false);
                    } else {
                      _loadingStateTrigger = false;
                    }
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: _getBackgroundColor(),
            foregroundColor: _getForegroundColor(),
            padding: widget.padding ?? const EdgeInsets.symmetric(vertical: 16),
            textStyle: widget.textStyle ?? const TextStyle(fontWeight: FontWeight.bold),
            elevation: widget.elevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              side: widget.bordered ? BorderSide(color: _getForegroundColor().withOpacity(0.4)) : BorderSide.none,
            ),
          ),
          icon: _loadingStateTrigger ? SizedBox.shrink() : SizedBox(height: 20, child: widget.icon),
          iconAlignment: widget.iconAlignment,
          label: Builder(
            builder: (context) {
              if (_loadingStateTrigger) {
                return SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(color: _getForegroundColor(), strokeWidth: 2.5),
                );
              } else {
                return Text(widget.buttonLabel);
              }
            },
          ),
        );
      },
    );
  }
}

///********************************************************************/////
/// SMALL ICON BUTTON
/// *******************************************************************////

class SmallButton extends StatefulWidget {
  final void Function()? onPressed;
  final Future<void> Function()? onPressedAsync;
  final ButtonsBusyGate busyGate;
  final IconData iconData;
  final double elevation;
  final ShapeBorder shape;
  final double size;
  final double? iconSize;
  final bool secondaryButton;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const SmallButton({
    super.key,
    this.onPressed,
    this.onPressedAsync,
    required this.busyGate,
    required this.iconData,
    this.elevation = 2,
    this.shape = const CircleBorder(),
    this.size = 36,
    this.iconSize,
    this.secondaryButton = false,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  State<SmallButton> createState() => _SmallButtonState();
}

class _SmallButtonState extends State<SmallButton> {
  bool _loadingStateTrigger = false;

  Color _getbackgroundColor() {
    if (widget.busyGate.busy && !_loadingStateTrigger) {
      return Colors.grey;
    }

    if (widget.backgroundColor != null) {
      return widget.backgroundColor!;
    }

    if (widget.secondaryButton) {
      return Colors.white;
    } else {
      return Colors.redAccent;
    }
  }

  Color _getforegroundColor() {
    if (widget.busyGate.busy && !_loadingStateTrigger) {
      return Colors.white;
    }

    if (widget.foregroundColor != null) {
      return widget.foregroundColor!;
    }

    if (widget.secondaryButton) {
      return Colors.redAccent;
    } else {
      return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.busyGate,
      builder: (context, _) {
        final disabled = widget.busyGate.busy && !_loadingStateTrigger;
        return RawMaterialButton(
          onPressed: (widget.onPressedAsync != null && !disabled)
              ? () async {
                  if (_loadingStateTrigger) return;
                  if (!widget.busyGate.tryLock()) return;

                  if (!mounted) return; // if the widget not existent

                  setState(() {
                    _loadingStateTrigger = true;
                  });

                  try {
                    await widget.onPressedAsync!();
                  } finally {
                    if (mounted) {
                      // if the widget is still existent
                      widget.busyGate.unlock();
                      setState(() {
                        _loadingStateTrigger = false;
                      });
                    }
                  }
                }
              : widget.onPressed,
          elevation: widget.elevation,
          constraints: BoxConstraints(minWidth: widget.size, minHeight: widget.size),
          shape: widget.shape,
          fillColor: _getbackgroundColor(),
          child: _loadingStateTrigger
              ? WidgetService().loadingCircle(size: widget.size / 2)
              : Icon(widget.iconData, color: _getforegroundColor(), size: widget.iconSize),
        );
      },
    );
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
