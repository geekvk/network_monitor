import 'package:flutter/material.dart';
import 'package:network_monitor/core/theme/dimension.dart';

class NmSearchField extends StatelessWidget {
  const NmSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Search URL, method or status',
    this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: NmSizes.searchHeight,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          return TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: const Icon(Icons.search, size: NmSizes.icon),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close, size: NmSizes.iconMd),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                  onClear?.call();
                },
              ),
            ),
          );
        },
      ),
    );
  }
}