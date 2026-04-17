import 'package:flutter/material.dart';
import 'debug_log_panel.dart';

/// Scaffold qui ajoute le debug log panel en bas de l'écran (1/4).
/// Le contenu de l'écran occupe 3/4, le panel 1/4 (collapsible → 48px).
class DebugScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;

  const DebugScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      bottomNavigationBar: bottomNavigationBar,
      body: Column(
        children: [
          Expanded(child: body),
          const DebugLogPanel(),
        ],
      ),
    );
  }
}
