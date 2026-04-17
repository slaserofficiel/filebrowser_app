import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/debug_log_service.dart';

class DebugLogPanel extends StatefulWidget {
  const DebugLogPanel({super.key});

  @override
  State<DebugLogPanel> createState() => _DebugLogPanelState();
}

class _DebugLogPanelState extends State<DebugLogPanel> {
  final _scrollController = ScrollController();
  bool _expanded = true;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Color _levelColor(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return AppColors.textMuted;
      case LogLevel.info:
        return AppColors.primary;
      case LogLevel.warning:
        return AppColors.warning;
      case LogLevel.error:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final logs = DebugLogService.instance.entries;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: _expanded ? MediaQuery.of(context).size.height * 0.25 : 48,
      decoration: BoxDecoration(
        color: AppColors.surface.withAlpha(240),
        border: Border(top: BorderSide(color: AppColors.surfaceAlt, width: 1)),
      ),
      child: Column(
        children: [
          // Header
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: AppColors.surfaceAlt,
              child: Row(
                children: [
                  Icon(
                    _expanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.bug_report, color: AppColors.warning, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Logs (${logs.length})',
                    style: TextStyle(color: AppColors.text, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: AppColors.textMuted, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    onPressed: () {
                      DebugLogService.instance.clear();
                      setState(() {});
                    },
                    tooltip: 'Clear logs',
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: AppColors.textMuted, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    onPressed: () => DebugLogService.instance.setEnabled(false),
                    tooltip: 'Disable logs',
                  ),
                ],
              ),
            ),
          ),
          // Log list
          if (_expanded)
            Expanded(
              child: logs.isEmpty
                  ? Center(
                      child: Text(
                        'No logs yet...',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      itemCount: logs.length,
                      itemBuilder: (context, index) {
                        final log = logs[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Text(
                            log.formatted,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: _levelColor(log.level),
                              height: 1.4,
                            ),
                          ),
                        );
                      },
                    ),
            ),
        ],
      ),
    );
  }
}
