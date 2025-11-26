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

class MainButton extends StatefulWidget {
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
  });

  @override
  State<MainButton> createState() => _MainButtonState();
}

class _MainButtonState extends State<MainButton> {
  bool _loadingStateTrigger = false;
  final Color _primaryColor = Color(0xFF008DA8);
  final Color _secondaryColor = Colors.white;
  LoadingController? _loadingController;
  bool _sharedLoadingState = false;

  @override
  void initState() {
    super.initState();
    _syncLoadingController();
  }

  @override
  void didUpdateWidget(covariant MainButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loadingController != widget.loadingController) {
      _removeControllerListener(oldWidget.loadingController);
      _syncLoadingController();
    }
  }

  @override
  void dispose() {
    _removeControllerListener(_loadingController);
    super.dispose();
  }

  Color _getBackgroundColor() {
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
    if (widget.foregroundColor != null) {
      return widget.foregroundColor!;
    }

    if (widget.mainButton) {
      return _secondaryColor;
    } else {
      return _primaryColor;
    }
  }

  void _onControllerChanged() {
    final controllerValue = _loadingController?.value ?? false;
    if (controllerValue != _sharedLoadingState && mounted) {
      setState(() {
        _sharedLoadingState = controllerValue;
      });
    } else {
      _sharedLoadingState = controllerValue;
    }
  }

  void _syncLoadingController() {
    _loadingController = widget.loadingController;
    _sharedLoadingState = _loadingController?.value ?? false;
    _loadingController?.addListener(_onControllerChanged);
  }

  void _removeControllerListener(LoadingController? controller) {
    controller?.removeListener(_onControllerChanged);
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _loadingStateTrigger || _sharedLoadingState;

    return Flexible(
      child: ElevatedButton.icon(
        onPressed: widget.onPressed == null || isBusy
            ? null
            : () async {
                if (_loadingStateTrigger) return;

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  setState(() {
                    _loadingStateTrigger = true;
                  });
                });
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _loadingController?.startLoading();
                });

                try {
                  await widget.onPressed!();
                } finally {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _loadingController?.stopLoading();
                  });
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    setState(() {
                      _loadingStateTrigger = false;
                    });
                  });
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: _getBackgroundColor(),
          foregroundColor: _getForegroundColor(),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          elevation: widget.elevation,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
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
      ),
    );
  }
}

///********************************************************************/////
/// SMALL ICON BUTTON
/// *******************************************************************////

class SmallButton extends StatefulWidget {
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
  });

  @override
  State<SmallButton> createState() => _SmallButtonState();
}

class _SmallButtonState extends State<SmallButton> {
  bool _loadingStateTrigger = false;
  LoadingController? _loadingController;
  bool _sharedLoadingState = false;

  @override
  void initState() {
    super.initState();
    _syncLoadingController();
  }

  @override
  void didUpdateWidget(covariant SmallButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loadingController != widget.loadingController) {
      _removeControllerListener(oldWidget.loadingController);
      _syncLoadingController();
    }
  }

  @override
  void dispose() {
    _removeControllerListener(_loadingController);
    super.dispose();
  }

  Color _getbackgroundColor() {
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
    if (widget.foregroundColor != null) {
      return widget.foregroundColor!;
    }

    if (widget.secondaryButton) {
      return Colors.redAccent;
    } else {
      return Colors.white;
    }
  }

  void _onControllerChanged() {
    final controllerValue = _loadingController?.value ?? false;
    if (controllerValue != _sharedLoadingState && mounted) {
      setState(() {
        _sharedLoadingState = controllerValue;
      });
    } else {
      _sharedLoadingState = controllerValue;
    }
  }

  void _syncLoadingController() {
    _loadingController = widget.loadingController;
    _sharedLoadingState = _loadingController?.value ?? false;
    _loadingController?.addListener(_onControllerChanged);
  }

  void _removeControllerListener(LoadingController? controller) {
    controller?.removeListener(_onControllerChanged);
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _loadingStateTrigger || _sharedLoadingState;

    return RawMaterialButton(
      onPressed: isBusy
          ? null
          : widget.onPressedAsync != null
              ? () async {
                  if (_loadingStateTrigger) return;

                  if (!mounted) return; // if the widget not existent

                  setState(() {
                    _loadingStateTrigger = true;
                  });
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _loadingController?.startLoading();
                  });

                  try {
                    await widget.onPressedAsync!();
                  } finally {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _loadingController?.stopLoading();
                    });
                    if (mounted) {
                      // if the widget is still existent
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
