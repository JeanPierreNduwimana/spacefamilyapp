import 'package:flutter/material.dart';

class LoadingCircle extends StatelessWidget {
  final double? size;
  final Color? color;
  const LoadingCircle({super.key, this.size, this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size == null ? null : size! / 2,
        height: size == null ? null : size! / 2,
        child: CircularProgressIndicator(strokeWidth: 2, color: color ?? Colors.white),
      ),
    );
  }
}
