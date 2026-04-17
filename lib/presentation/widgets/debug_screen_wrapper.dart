import 'package:flutter/material.dart';
import 'debug_log_panel.dart';

/// Wrap any screen with this to add a debug log panel at the bottom.
/// Only renders in debug mode.
class DebugScreenWrapper extends StatelessWidget {
  final Widget child;

  const DebugScreenWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DebugLogPanel(),
        ),
      ],
    );
  }
}
