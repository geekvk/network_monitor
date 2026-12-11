// Wraps every monitor screen so the host app's theme, text style and icon theme never leak in.
// Use it at the root of each monitor route (or once around the monitor's own Navigator).

import 'package:flutter/material.dart';
import 'package:network_monitor/core/theme/theme.dart';


/// Applies the monitor theme to [child], replacing whatever theme the host app provides.
class NmThemeScope extends StatelessWidget {
  const NmThemeScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = NmTheme.dark;
    return Theme(
      data: theme,
      child: DefaultTextStyle(
        style: theme.textTheme.bodyMedium!,
        child: IconTheme(
          data: theme.iconTheme,
          child: ScaffoldMessenger(child: child), // own messenger so "Copied" snackbars stay inside the monitor
        ),
      ),
    );
  }
}