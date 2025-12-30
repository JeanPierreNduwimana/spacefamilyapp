import 'package:flutter/material.dart';

class QuickActionItem extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;
  const QuickActionItem({
    super.key,
    required this.icon,
    required this.onTap,
    required this.background,
    required this.foreground,
  });

  @override
  State<QuickActionItem> createState() => _QuickActionItemState();
}

class _QuickActionItemState extends State<QuickActionItem> {
  Color _getBackground() {
    return widget.background;
  }

  Color _getForeground() {
    return widget.foreground;
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: _getBackground(),
          boxShadow: [
            BoxShadow(color: _getForeground().withAlpha(20), blurRadius: 4, spreadRadius: 2, offset: Offset(1, 2)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
            child: Icon(widget.icon, color: _getForeground(), size: 34),
          ),
        ),
      ),
    );
  }
}
