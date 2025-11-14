import 'package:flutter/material.dart';

class MainButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final String buttonText;
  final Color? foreGroundColor;
  final Color? backGroundColor;
  final Widget? icon;
  final IconAlignment iconAlignment;
  final bool mainButton;
  final bool bordered;
  final double? elevation;
  const MainButton({
    super.key,
    required this.buttonText,
    this.onPressed,
    this.foreGroundColor,
    this.backGroundColor,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.mainButton = true,
    this.bordered = false,
    this.elevation,
  });

  @override
  State<MainButton> createState() => _MainButtonState();
}

class _MainButtonState extends State<MainButton> {
  bool _loadingStateTrigger = false;

  final Color _primaryColor = Color(0xFF008DA8);
  final Color _secondaryColor = Colors.white;

  Color _getBackgroundColor() {
    if (widget.backGroundColor != null) {
      return widget.backGroundColor!;
    }

    if (widget.mainButton) {
      return _primaryColor;
    } else {
      return _secondaryColor;
    }
  }

  Color _getForegroundColor() {
    if (widget.foreGroundColor != null) {
      return widget.foreGroundColor!;
    }

    if (widget.mainButton) {
      return _secondaryColor;
    } else {
      return _primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () async {
        if (!_loadingStateTrigger) {
          setState(() {
            _loadingStateTrigger = true;
          });

          // await Future.delayed(Duration(seconds: 4));

          if (widget.onPressed != null) {
            widget.onPressed!();
          }
          setState(() {
            _loadingStateTrigger = false;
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
          side: widget.bordered
              ? BorderSide(color: _primaryColor.withOpacity(0.4))
              : BorderSide.none,
        ),
      ),
      icon: SizedBox(height: 20, child: widget.icon),
      iconAlignment: widget.iconAlignment,
      label: Builder(
        builder: (context) {
          if (_loadingStateTrigger) {
            return const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            );
          } else {
            return Text(widget.buttonText);
          }
        },
      ),
    );
  }
}
