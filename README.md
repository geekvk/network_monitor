# dio_traffic

A reusable, dark-themed Flutter network traffic inspector UI for monitoring and inspecting HTTP requests and responses.

## Features

- **Summary Stats Card**: Live totals for Total, Success, Failed, and Pending calls.
- **Search & Status Filtering**: Filter captured requests by URL, HTTP method, status code (`2xx`, `3xx`, `4xx`, `5xx`), or network errors.
- **Request & Response Inspector**: Switch between Request and Response views with tabs for **Body** (Pretty/Raw JSON with syntax highlighting and line numbers), **Headers**, **Cookies**, and **Info**.
- **Isolated Theme (`NmThemeScope`)**: Ships with its own self-contained dark theme so host app themes never leak into the monitor.

## Installation

Add `dio_traffic` to your `pubspec.yaml`:

```yaml
dependencies:
  dio_traffic: ^1.0.1
```

## Usage

### Populated & Empty Monitor Screen

```dart
import 'package:dio_traffic/dio_traffic.dart';
import 'package:flutter/material.dart';

// Show captured requests
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (_) => const PopulatedScreen(),
  ),
);

// Or pass an empty list to show the empty state
const PopulatedScreen(initialCalls: []);
```

### Request / Response Detail Screen

```dart
import 'package:dio_traffic/dio_traffic.dart';
import 'package:flutter/material.dart';

Navigator.of(context).push(
  MaterialPageRoute(
    builder: (_) => const ServiceScreen(),
  ),
);
```

## License

MIT License — free for personal and commercial use.