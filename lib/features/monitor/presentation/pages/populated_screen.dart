import 'package:flutter/material.dart';
import 'package:network_monitor/core/routes/app_router.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/token.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/theme_scope.dart';
import '../viewmodels/monitor_view_model.dart';
import '../widgets/nm_call_card.dart';
import '../widgets/nm_empty_state.dart';
import '../widgets/nm_filter_chips.dart';
import '../widgets/nm_search_field.dart';
import '../widgets/nm_stats_card.dart';

/// Monitor list. All state lives in [MonitorViewModel]; this widget only draws it.
class PopulatedScreen extends StatefulWidget {
  const PopulatedScreen({super.key});

  @override
  State<PopulatedScreen> createState() => _PopulatedScreenState();
}

class _PopulatedScreenState extends State<PopulatedScreen> {
  final TextEditingController _searchController = TextEditingController();

  /// Context below NmThemeScope's ScaffoldMessenger; this State's own context sits above it.
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAll(MonitorViewModel vm) {
    vm.clearAll();
    _searchController.clear();
    ScaffoldMessenger.of(_scaffoldKey.currentContext!).showSnackBar(
      const SnackBar(content: Text('Cleared captured requests')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    final textTheme = Theme.of(context).textTheme;
    final vm = context.watch<MonitorViewModel>();
    final isEmptyMonitor = vm.isEmpty;
    final filteredCalls = vm.filteredCalls;

    return NmThemeScope(
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Network Monitor', style: textTheme.titleLarge),
              Text(
                vm.subtitle,
                style: textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Clear all requests',
              icon: const Icon(Icons.delete_outline),
              onPressed: isEmptyMonitor ? null : () => _clearAll(vm),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: NmSpacing.screenH,
                child: Column(
                  children: [
                    const SizedBox(height: NmSpacing.s8),
                    NmStatsCard(
                      total: vm.totalCount,
                      success: vm.successCount,
                      failed: vm.failedCount,
                      pending: vm.pendingCount,
                    ),
                    if (!isEmptyMonitor) ...[
                      const SizedBox(height: NmSpacing.s12),
                      NmSearchField(
                        controller: _searchController,
                        onChanged: vm.search,
                      ),
                    ],
                  ],
                ),
              ),
              if (isEmptyMonitor)
                const Expanded(
                  child: NmEmptyState(
                    title: 'No requests yet',
                    description: 'API calls made through Dio will show up here as they happen.',
                    snippet: 'dio.interceptors.add(NetworkMonitor.interceptor)',
                  ),
                )
              else ...[
                const SizedBox(height: NmSpacing.s12),
                NmFilterChips(
                  selected: vm.selectedFilter,
                  counts: vm.chipCounts,
                  onSelected: vm.selectFilter,
                ),
                const SizedBox(height: NmSpacing.s12),
                Expanded(
                  child: filteredCalls.isEmpty
                      ? Center(
                    child: Text(
                      'No matching requests',
                      style: textTheme.bodyMedium?.copyWith(color: nm.textMuted),
                    ),
                  )
                      : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      NmSpacing.screen,
                      0,
                      NmSpacing.screen,
                      NmSpacing.s24,
                    ),
                    itemCount: filteredCalls.length,
                    separatorBuilder: (_, _) => const SizedBox(height: NmSpacing.s12),
                    itemBuilder: (context, index) {
                      final call = filteredCalls[index];
                      return NmCallCard(
                        call: call,
                        onTap: () => context.openService(call),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
