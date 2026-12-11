export '../../domain/entities/captured_call.dart';
export '../../domain/entities/key_value_entry.dart';

enum NmFilterCategory { all, c2xx, c3xx, c4xx, c5xx, errors }

extension NmFilterCategoryLabel on NmFilterCategory {
  String get label => switch (this) {
    NmFilterCategory.all => 'All',
    NmFilterCategory.c2xx => '2xx',
    NmFilterCategory.c3xx => '3xx',
    NmFilterCategory.c4xx => '4xx',
    NmFilterCategory.c5xx => '5xx',
    NmFilterCategory.errors => 'Errors',
  };
}