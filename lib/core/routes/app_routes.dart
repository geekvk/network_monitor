abstract final class AppRoutes {
  static const String monitor = '/';
  static const String monitorName = 'monitor';

  /// Call detail screen, nested under [monitor] so Back returns to the list.
  /// Full location: `/service/:callId`.
  static const String service = 'service/:callId';
  static const String serviceName = 'service';

  // Path parameters
  static const String callIdParam = 'callId';

  // Query parameters for [service]
  static const String tabQuery = 'tab'; // body | headers | cookies | info
  static const String directionQuery = 'direction'; // request | response
}
