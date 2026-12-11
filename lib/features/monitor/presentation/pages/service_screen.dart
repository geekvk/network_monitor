import 'package:flutter/material.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/token.dart';

import '../../../../core/theme/theme_scope.dart';
import '../widgets/nm_call_detail.dart';
import '../widgets/nm_code_panel.dart';
import '../widgets/nm_detail_summary_card.dart';
import '../widgets/nm_direction_toggle.dart';
import '../widgets/nm_key_value_list.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({
    super.key,
    this.detail = _sampleCartDetail,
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
    _tabController = TabController(
      length: NmDetailTab.values.length,
      vsync: this,
      initialIndex: _tabIndex,
    )
      ..addListener(() {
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
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: NmSpacing.s24),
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
                      Tab(height: NmSizes.tabHeight, text: 'Headers (${_headers.length})'),
                      const Tab(height: NmSizes.tabHeight, text: 'Cookies'),
                      const Tab(height: NmSizes.tabHeight, text: 'Info'),
                    ],
                  ),
                ),
                const SizedBox(height: NmSpacing.s16),
                Padding(
                  padding: NmSpacing.screenH,
                  child: _buildActiveTabContent(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTabContent() {
    return switch (_tabIndex) {
      0 => NmCodePanel(rawContent: _body),
      1 => NmKeyValueList(entries: _headers, emptyText: 'No headers'),
      2 => NmKeyValueList(entries: _cookies, emptyText: 'No cookies'),
      _ => NmKeyValueList(entries: _info, emptyText: 'No info'),
    };
  }
}

const NmCallDetailData _sampleCartDetail = NmCallDetailData(
  method: 'GET',
  path: '/carts/1',
  fullUrl: 'https://api.example.com/carts/1',
  statusCode: 200,
  durationLabel: '1.48 s',
  sizeLabel: '161 B',
  responseBody: '''
{
  "id": 1,
  "userId": 1,
  "date": "2020-03-02T00:00:00.000Z",
  "products": [
    { "productId": 1, "quantity": 4 },
    { "productId": 2, "quantity": 1 },
    { "productId": 3, "quantity": 6 }
  ],
  "__v": 0
}''',
  responseHeaders: [
    NmKeyValueEntry(key: 'content-type', value: 'application/json; charset=utf-8'),
    NmKeyValueEntry(key: 'cache-control', value: 'no-cache'),
    NmKeyValueEntry(key: 'x-powered-by', value: 'Express'),
  ],
  responseInfo: [
    NmKeyValueEntry(key: 'protocol', value: 'HTTP/1.1'),
    NmKeyValueEntry(key: 'remote-address', value: 'api.example.com'),
  ],
  requestHeaders: [
    NmKeyValueEntry(key: 'accept', value: 'application/json'),
    NmKeyValueEntry(key: 'user-agent', value: 'dio'),
  ],
  requestInfo: [
    NmKeyValueEntry(key: 'method', value: 'GET'),
    NmKeyValueEntry(key: 'url', value: 'https://api.example.com/carts/1'),
  ],
);