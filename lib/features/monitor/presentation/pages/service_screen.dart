import 'package:flutter/material.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/token.dart';

import '../../../../core/theme/theme_scope.dart';
import '../widgets/nm_call_detail.dart';
import '../widgets/nm_code_panel.dart';
import '../widgets/nm_detail_summary_card.dart';
import '../widgets/nm_direction_toggle.dart';
import '../widgets/nm_info_table.dart';
import '../widgets/nm_key_value_list.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({
    super.key,
    required this.detail,
    this.initialTab = NmDetailTab.body,
    this.initialDirection = NmDetailDirection.response,
  });

  final NmCallDetailData detail;
  final NmDetailTab initialTab;
  final NmDetailDirection initialDirection;

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late NmDetailDirection _direction = widget.initialDirection;
  late int _tabIndex = widget.initialTab.index;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(
          length: NmDetailTab.values.length,
          vsync: this,
          initialIndex: _tabIndex,
        )..addListener(() {
          if (_tabController.index != _tabIndex) {
            setState(() => _tabIndex = _tabController.index);
          }
        });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<NmKeyValueEntry> get _headers => _direction == NmDetailDirection.response
      ? widget.detail.responseHeaders
      : widget.detail.requestHeaders;

  List<NmKeyValueEntry> get _cookies => _direction == NmDetailDirection.response
      ? widget.detail.responseCookies
      : widget.detail.requestCookies;

  List<NmKeyValueEntry> get _info => _direction == NmDetailDirection.response
      ? widget.detail.responseInfo
      : widget.detail.requestInfo;

  String? get _body => _direction == NmDetailDirection.response
      ? widget.detail.responseBody
      : widget.detail.requestBody;

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;

    return NmThemeScope(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(
            widget.detail.path,
            style: nm.mono.title.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // Summary, toggle and tabs stay put; only the tab content scrolls.
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: NmSpacing.screenH,
                child: Column(
                  children: [
                    const SizedBox(height: NmSpacing.s8),
                    NmDetailSummaryCard(
                      method: widget.detail.method,
                      fullUrl: widget.detail.fullUrl,
                      statusCode: widget.detail.statusCode,
                      isPending: widget.detail.isPending,
                      errorType: widget.detail.errorType,
                      durationLabel: widget.detail.durationLabel,
                      sizeLabel: widget.detail.sizeLabel,
                    ),
                    const SizedBox(height: NmSpacing.s12),
                    NmDirectionToggle(
                      selected: _direction,
                      onChanged: (dir) => setState(() => _direction = dir),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NmSpacing.s12),
              Padding(
                padding: NmSpacing.screenH,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabs: [
                    const Tab(height: NmSizes.tabHeight, text: 'Body'),
                    Tab(
                      height: NmSizes.tabHeight,
                      text: 'Headers (${_headers.length})',
                    ),
                    const Tab(height: NmSizes.tabHeight, text: 'Cookies'),
                    const Tab(height: NmSizes.tabHeight, text: 'Info'),
                  ],
                ),
              ),
              const SizedBox(height: NmSpacing.s16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    NmSpacing.screen,
                    0,
                    NmSpacing.screen,
                    NmSpacing.s16,
                  ),
                  child: _buildActiveTabContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTabContent() {
    // The code panel scrolls itself (so its Pretty/Raw row stays visible);
    // the lists scroll as a whole.
    return switch (_tabIndex) {
      0 => NmCodePanel(rawContent: _body),
      1 => SingleChildScrollView(
        child: NmKeyValueList(entries: _headers, emptyText: 'No headers'),
      ),
      2 => SingleChildScrollView(
        child: NmKeyValueList(entries: _cookies, emptyText: 'No cookies'),
      ),
      _ => SingleChildScrollView(
        child: NmInfoTable(entries: _info, emptyText: 'No info'),
      ),
    };
  }
}
