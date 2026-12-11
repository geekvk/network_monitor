import 'package:flutter/material.dart';
import 'package:network_monitor/core/routes/app_router.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/token.dart';

import '../../../../core/theme/theme_scope.dart';
import '../widgets/nm_call_card.dart';
import '../widgets/nm_captured_call.dart';
import '../widgets/nm_empty_state.dart';
import '../widgets/nm_filter_chips.dart';
import '../widgets/nm_search_field.dart';
import '../widgets/nm_stats_card.dart';

class PopulatedScreen extends StatefulWidget {
  const PopulatedScreen({
    super.key,
    this.initialCalls = _sampleCalls,
    this.totalCapturedOverride = 24,
  });

  final List<NmCapturedCall> initialCalls;
  final int? totalCapturedOverride;

  @override
  State<PopulatedScreen> createState() => _PopulatedScreenState();
}

class _PopulatedScreenState extends State<PopulatedScreen> {
  final TextEditingController _searchController = TextEditingController();

  /// Context below NmThemeScope's ScaffoldMessenger; this State's own context sits above it.
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late List<NmCapturedCall> _calls;
  NmFilterCategory _selectedFilter = NmFilterCategory.all;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _calls = List<NmCapturedCall>.of(widget.initialCalls);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAll() {
    setState(() {
      _calls.clear();
      _selectedFilter = NmFilterCategory.all;
      _searchController.clear();
      _query = '';
    });
    ScaffoldMessenger.of(_scaffoldKey.currentContext!).showSnackBar(
      const SnackBar(content: Text('Cleared captured requests')),
    );
  }

  bool _matchesCategory(NmCapturedCall call, NmFilterCategory category) {
    if (category == NmFilterCategory.all) return true;
    if (category == NmFilterCategory.errors) {
      return !call.isPending && call.statusCode == null;
    }
    final code = call.statusCode;
    if (call.isPending || code == null) return false;
    return switch (category) {
      NmFilterCategory.c2xx => code >= 200 && code < 300,
      NmFilterCategory.c3xx => code >= 300 && code < 400,
      NmFilterCategory.c4xx => code >= 400 && code < 500,
      NmFilterCategory.c5xx => code >= 500 && code < 600,
      NmFilterCategory.all || NmFilterCategory.errors => true,
    };
  }

  bool _matchesQuery(NmCapturedCall call, String q) {
    final trimmed = q.trim().toLowerCase();
    if (trimmed.isEmpty) return true;
    return call.path.toLowerCase().contains(trimmed) ||
        (call.query?.toLowerCase().contains(trimmed) ?? false) ||
        call.host.toLowerCase().contains(trimmed) ||
        call.method.toLowerCase().contains(trimmed) ||
        (call.statusCode?.toString().contains(trimmed) ?? false) ||
        (call.isPending && 'pending'.contains(trimmed)) ||
        (call.statusCode == null && !call.isPending && 'err'.contains(trimmed));
  }

  Map<NmFilterCategory, int> _buildChipCounts() {
    if (_calls.length == widget.initialCalls.length && widget.totalCapturedOverride != null) {
      return const {
        NmFilterCategory.all: 24,
        NmFilterCategory.c2xx: 18,
        NmFilterCategory.c3xx: 1,
        NmFilterCategory.c4xx: 2,
        NmFilterCategory.c5xx: 1,
        NmFilterCategory.errors: 1,
      };
    }
    return {
      for (final category in NmFilterCategory.values)
        category: _calls.where((c) => _matchesCategory(c, category)).length,
    };
  }

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    final textTheme = Theme.of(context).textTheme;
    final isEmptyMonitor = _calls.isEmpty;

    final useOverrideStats =
        !isEmptyMonitor &&
            _calls.length == widget.initialCalls.length &&
            widget.totalCapturedOverride != null;
    final totalCount = isEmptyMonitor
        ? 0
        : (useOverrideStats ? widget.totalCapturedOverride! : _calls.length);
    final successCount = isEmptyMonitor
        ? 0
        : (useOverrideStats ? 19 : _calls.where((c) => c.isSuccess).length);
    final failedCount = isEmptyMonitor
        ? 0
        : (useOverrideStats ? 4 : _calls.where((c) => c.isFailed).length);
    final pendingCount = isEmptyMonitor
        ? 0
        : (useOverrideStats ? 1 : _calls.where((c) => c.isPending).length);

    final subtitleText = isEmptyMonitor
        ? 'No requests captured'
        : '$totalCount requests captured';

    final filteredCalls = _calls
        .where((c) => _matchesCategory(c, _selectedFilter) && _matchesQuery(c, _query))
        .toList(growable: false);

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
                subtitleText,
                style: textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Clear all requests',
              icon: const Icon(Icons.delete_outline),
              onPressed: isEmptyMonitor ? null : _clearAll,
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
                      total: totalCount,
                      success: successCount,
                      failed: failedCount,
                      pending: pendingCount,
                    ),
                    if (!isEmptyMonitor) ...[
                      const SizedBox(height: NmSpacing.s12),
                      NmSearchField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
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
                  selected: _selectedFilter,
                  counts: _buildChipCounts(),
                  onSelected: (category) => setState(() => _selectedFilter = category),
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

const List<NmCapturedCall> _sampleCalls = [
  NmCapturedCall(
    id: '1',
    method: 'POST',
    path: '/orders',
    host: 'api.example.com',
    timestampLabel: '10:26:14',
    durationLabel: '0.84 s',
    sizeLabel: '—',
    isPending: true,
    requestBody: '''
{
  "customerId": 42,
  "items": [
    { "productId": 1, "quantity": 2, "price": 19.99 },
    { "productId": 5, "quantity": 1, "price": 4.50 }
  ],
  "shippingAddress": {
    "line1": "12 Galle Road",
    "city": "Colombo",
    "postalCode": "00300"
  },
  "paymentMethod": "card"
}''',
  ),
  NmCapturedCall(
    id: '7',
    method: 'POST',
    path: '/auth/login',
    host: 'api.example.com',
    timestampLabel: '10:26:10',
    durationLabel: '312 ms',
    sizeLabel: '214 B',
    statusCode: 201,
    requestBody: '''
{
  "email": "test.user@example.com",
  "password": "••••••••",
  "rememberMe": true
}''',
    responseBody: '''
{
  "accessToken": "eyJhbGciOiJIUzI1NiJ9.test.signature",
  "refreshToken": "rt_7f3c9a1e",
  "expiresIn": 3600,
  "user": {
    "id": 42,
    "name": "Test User",
    "verified": true,
    "lastLogin": null
  }
}''',
  ),
  NmCapturedCall(
    id: '2',
    method: 'GET',
    path: '/payments/history',
    host: 'api.example.com',
    timestampLabel: '10:26:02',
    durationLabel: '10.00 s',
    sizeLabel: '—',
    errorType: 'connectionTimeout',
  ),
  NmCapturedCall(
    id: '3',
    method: 'GET',
    path: '/reports/daily',
    host: 'api.example.com',
    timestampLabel: '10:25:48',
    durationLabel: '2.10 s',
    sizeLabel: '120 B',
    statusCode: 500,
    responseBody: '''
{
  "error": "InternalServerError",
  "message": "Failed to generate report for 2026-12-11",
  "traceId": "a91f-22c4-7b10"
}''',
  ),
  NmCapturedCall(
    id: '4',
    method: 'GET',
    path: '/profile',
    host: 'api.example.com',
    timestampLabel: '10:25:31',
    durationLabel: '95 ms',
    sizeLabel: '54 B',
    statusCode: 401,
    responseBody: '''
{
  "error": "Unauthorized",
  "message": "Token expired"
}''',
  ),
  NmCapturedCall(
    id: '5',
    method: 'GET',
    path: '/assets/logo.png',
    host: 'cdn.example.com',
    timestampLabel: '10:25:20',
    durationLabel: '64 ms',
    sizeLabel: '0 B',
    statusCode: 304,
  ),
  NmCapturedCall(
    id: '6',
    method: 'DELETE',
    path: '/cart/items/7',
    host: 'api.example.com',
    timestampLabel: '10:25:05',
    durationLabel: '112 ms',
    sizeLabel: '0 B',
    statusCode: 204,
  ),
];