import 'package:flutter/foundation.dart';

/// A header, cookie or info row.
@immutable
class NmKeyValueEntry {
  const NmKeyValueEntry({
    required this.key,
    required this.value,
  });

  final String key;
  final String value;
}
