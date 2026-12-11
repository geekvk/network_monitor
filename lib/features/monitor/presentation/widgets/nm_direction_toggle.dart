import 'package:flutter/material.dart';
import 'package:network_monitor/core/theme/dimension.dart';

import 'nm_call_detail.dart';

class NmDirectionToggle extends StatelessWidget {
  const NmDirectionToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final NmDetailDirection selected;
  final ValueChanged<NmDetailDirection> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: NmSizes.segmentedHeight,
      child: SegmentedButton<NmDetailDirection>(
        segments: const [
          ButtonSegment<NmDetailDirection>(
            value: NmDetailDirection.request,
            label: Text('Request'),
            icon: Icon(Icons.north_east, size: NmSizes.iconSm),
          ),
          ButtonSegment<NmDetailDirection>(
            value: NmDetailDirection.response,
            label: Text('Response'),
            icon: Icon(Icons.south_west, size: NmSizes.iconSm),
          ),
        ],
        selected: {selected},
        onSelectionChanged: (selection) {
          if (selection.isNotEmpty) {
            onChanged(selection.first);
          }
        },
      ),
    );
  }
}