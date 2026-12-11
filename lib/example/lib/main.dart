import 'package:dio/dio.dart';
import 'package:dio_traffic/dio_traffic.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const DioTrafficGuideApp());
}

class DioTrafficGuideApp extends StatelessWidget {
  const DioTrafficGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'dio_traffic Setup Guide',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const SetupGuideScreen(),
    );
  }
}

class SetupGuideScreen extends StatefulWidget {
  const SetupGuideScreen({super.key});

  @override
  State<SetupGuideScreen> createState() => _SetupGuideScreenState();
}

class _SetupGuideScreenState extends State<SetupGuideScreen> {
  late final Dio _dio = _createConfiguredDio();
  String _lastStatus = 'Ready to test a sample request';

  Dio _createConfiguredDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://jsonplaceholder.typicode.com',
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );

    // Step 2: Attach your network interceptor to Dio once during client setup.
    // Example:
    // dio.interceptors.add(NetworkMonitor.interceptor);
    return dio;
  }

  Future<void> _sendSampleRequest() async {
    setState(() => _lastStatus = 'Sending GET /todos/1...');
    try {
      final response = await _dio.get>('/todos/1');
      if (!mounted) return;
      setState(() {
        _lastStatus = 'Completed with HTTP ${response.statusCode ?? 200}';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _lastStatus = 'Dio error: ${e.type.name}';
      });
    }
  }

  void _openRoute(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('dio_traffic Setup & Usage'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _StepCard(
            stepNumber: '1',
            title: 'Install the dependency',
            subtitle: 'Add dio_traffic (and dio if you use Dio clients) to pubspec.yaml.',
            codeSnippet: '''
dependencies:
  dio_traffic: ^1.0.1
  dio: ^5.11.1''',
          ),
          const SizedBox(height: 12),
          const _StepCard(
            stepNumber: '2',
            title: 'Wire up your HTTP client',
            subtitle:
            'Attach your capture interceptor to your shared Dio instance so requests and responses are recorded.',
            codeSnippet: '''
final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
dio.interceptors.add(NetworkMonitor.interceptor);''',
          ),
          const SizedBox(height: 12),
          const _StepCard(
            stepNumber: '3',
            title: 'Launch the inspector UI',
            subtitle:
            'Each screen wraps itself in NmThemeScope, so the dark monitor theme stays isolated from your host app theme.',
            codeSnippet: '''
Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => const PopulatedScreen()),
);''',
          ),
          const SizedBox(height: 20),
          Text(
            'Interactive Preview',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _lastStatus,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: _sendSampleRequest,
                    icon: const Icon(Icons.send),
                    label: const Text('Fire Sample Dio Request'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => _openRoute(const PopulatedScreen()),
                    child: const Text('Open Populated Monitor'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => _openRoute(
                      const PopulatedScreen(initialCalls: []),
                    ),
                    child: const Text('Open Empty State'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => _openRoute(const ServiceScreen()),
                    child: const Text('Open Call Detail Inspector'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.codeSnippet,
  });

  final String stepNumber;
  final String title;
  final String subtitle;
  final String codeSnippet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  child: Text(stepNumber),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(
                codeSnippet,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}