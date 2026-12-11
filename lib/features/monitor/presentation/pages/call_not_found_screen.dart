import 'package:flutter/material.dart';

import '../../../../core/theme/theme_scope.dart';
import '../widgets/nm_empty_state.dart';

/// Shown when the detail route is opened without a call, e.g. from a deep link
/// or after a web refresh, when there is nothing to look the call up from.
class CallNotFoundScreen extends StatelessWidget {
  const CallNotFoundScreen({super.key, this.callId});

  final String? callId;

  @override
  Widget build(BuildContext context) {
    return NmThemeScope(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: const Text('Call not found'),
        ),
        body: NmEmptyState(
          icon: Icons.search_off,
          title: 'Call not found',
          description: callId == null
              ? 'This request is no longer available.'
              : 'Request $callId is no longer available. It may have been cleared.',
        ),
      ),
    );
  }
}
