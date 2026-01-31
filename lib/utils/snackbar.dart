import 'package:flutter/material.dart';

enum SnackBarType { success, danger, warning, info }

class SnackBarActionConfig {
  final String label;
  final VoidCallback onPressed;
  final Color? color;

  SnackBarActionConfig({
    required this.label,
    required this.onPressed,
    this.color,
  });
}

class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    required SnackBarType type,
    String? title,
    List<SnackBarActionConfig>? customActions,
    Duration duration = const Duration(seconds: 4),
  }) {
    // Tentukan Warna dan Ikon berdasarkan tipe
    Color bgColor;
    IconData icon;
    String defaultTitle;

    switch (type) {
      case SnackBarType.success:
        bgColor = Colors.green.shade700;
        icon = Icons.check_circle_outline;
        defaultTitle = 'Success';
        break;
      case SnackBarType.danger:
        bgColor = Colors.red.shade800;
        icon = Icons.error_outline;
        defaultTitle = 'Error';
        break;
      case SnackBarType.warning:
        bgColor = Colors.orange.shade900;
        icon = Icons.warning_amber_rounded;
        defaultTitle = 'Warning';
        break;
      case SnackBarType.info:
        bgColor = Colors.blueGrey.shade800;
        icon = Icons.info_outline;
        defaultTitle = 'Information';
        break;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: duration,
        behavior: SnackBarBehavior.floating,
        backgroundColor: bgColor,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title ?? defaultTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        message,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Jika ada custom actions (tombol)
            if (customActions != null && customActions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: customActions.map((action) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: TextButton(
                      onPressed: () {
                        action.onPressed();
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: action.color ?? Colors.white24,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(action.label),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// EXAMPLE USAGE:

// AppSnackBar.show(
//   context,
//   type: SnackBarType.success,
//   message: 'Transaction saved successfully!',
// );

// AppSnackBar.show(
//   context,
//   type: SnackBarType.warning,
//   title: 'Delete Account?',
//   message: 'This action cannot be undone.',
//   customActions: [
//     SnackBarActionConfig(
//       label: 'CANCEL',
//       onPressed: () => print('Cancelled'),
//     ),
//     SnackBarActionConfig(
//       label: 'DELETE',
//       color: Colors.red.shade400,
//       onPressed: () => print('Deleted'),
//     ),
//   ],
// );
