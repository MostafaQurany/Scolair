import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/localization/localization_extension.dart';

class DurationFormatter {
  const DurationFormatter._();

  static String formatMinutes(int minutes) {
    if (minutes <= 0) return 'No limit';
    if (minutes < 60) return '$minutes min';

    final hours = minutes ~/ 60;
    final remMinutes = minutes % 60;
    final hrText = hours == 1 ? '1 hr' : '$hours hrs';

    if (remMinutes == 0) {
      return hrText;
    }
    return '$hrText $remMinutes min';
  }
}

class DurationPickerSheet extends StatefulWidget {
  const DurationPickerSheet({required this.initialMinutes, super.key});

  final int initialMinutes;

  static Future<int?> show(BuildContext context, int initialMinutes) =>
      showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => DurationPickerSheet(initialMinutes: initialMinutes),
      );

  @override
  State<DurationPickerSheet> createState() => _DurationPickerSheetState();
}

class _DurationPickerSheetState extends State<DurationPickerSheet> {
  late int _hours;
  late int _minutes;

  static const List<int> _presetMinutes = [0, 15, 30, 45, 60, 90, 120];

  @override
  void initState() {
    super.initState();
    final total = widget.initialMinutes < 0 ? 0 : widget.initialMinutes;
    _hours = total ~/ 60;
    _minutes = total % 60;
  }

  int get _totalMinutes => (_hours * 60) + _minutes;

  void _selectPreset(int total) {
    setState(() {
      _hours = total ~/ 60;
      _minutes = total % 60;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.fromLTRB(
        20.w,
        16.h,
        20.w,
        24.h + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.quizDurationLabel,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Center(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    color: colorScheme.primary,
                    size: 24.r,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    DurationFormatter.formatMinutes(_totalMinutes),
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            'Quick Presets',
            style: textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: _presetMinutes.map((total) {
              final isSelected = _totalMinutes == total;
              return ChoiceChip(
                label: Text(DurationFormatter.formatMinutes(total)),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) _selectPreset(total);
                },
                labelStyle: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 20.h),
          Text(
            'Custom Duration',
            style: textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _CounterSelector(
                  title: 'Hours',
                  value: _hours,
                  min: 0,
                  max: 24,
                  onChanged: (val) => setState(() => _hours = val),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _CounterSelector(
                  title: 'Minutes',
                  value: _minutes,
                  min: 0,
                  max: 59,
                  step: 5,
                  onChanged: (val) => setState(() => _minutes = val),
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, _totalMinutes),
              child: Text(context.l10n.confirm),
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterSelector extends StatelessWidget {
  const _CounterSelector({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
  });

  final String title;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Text(title, style: Theme.of(context).textTheme.bodySmall),
        SizedBox(height: 6.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                iconSize: 18.r,
                onPressed: value > min
                    ? () {
                        final next = value - step;
                        onChanged(next < min ? min : next);
                      }
                    : null,
              ),
              Text(
                '$value',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                iconSize: 18.r,
                onPressed: value < max
                    ? () {
                        final next = value + step;
                        onChanged(next > max ? max : next);
                      }
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
