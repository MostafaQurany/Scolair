import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class NumberStepper<T extends num> extends StatelessWidget {
  const NumberStepper({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 999,
    this.step = 1,
    this.unit,
    this.quickOptions,
    this.quickOptionLabels,
    this.label,
    super.key,
  });

  final T value;
  final ValueChanged<T> onChanged;
  final num min;
  final num max;
  final num step;
  final String? unit;
  final List<T>? quickOptions;
  final Map<T, String>? quickOptionLabels;
  final String? label;

  void _decrement() {
    final newValue = value - step;
    if (newValue >= min) {
      onChanged(_castValue(newValue));
    }
  }

  void _increment() {
    final newValue = value + step;
    if (newValue <= max) {
      onChanged(_castValue(newValue));
    }
  }

  T _castValue(num val) {
    if (T == int) {
      return val.toInt() as T;
    } else {
      return val.toDouble() as T;
    }
  }

  String _formatDisplayValue(num val) {
    if (quickOptionLabels != null && quickOptionLabels!.containsKey(val)) {
      return quickOptionLabels![val]!;
    }
    final formatted = val is int || val == val.toInt()
        ? val.toInt().toString()
        : val.toStringAsFixed(1);
    return unit != null && unit!.isNotEmpty ? '$formatted $unit' : formatted;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 8.h),
        ],
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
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
              IconButton.filledTonal(
                onPressed: value > min ? _decrement : null,
                icon: const Icon(Icons.remove),
                iconSize: 20.r,
                style: IconButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size(36.r, 36.r),
                  backgroundColor: colorScheme.surfaceContainerHigh,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: colorScheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  _formatDisplayValue(value),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              IconButton.filledTonal(
                onPressed: value < max ? _increment : null,
                icon: const Icon(Icons.add),
                iconSize: 20.r,
                style: IconButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size(36.r, 36.r),
                  backgroundColor: colorScheme.surfaceContainerHigh,
                ),
              ),
            ],
          ),
        ),
        if (quickOptions != null && quickOptions!.isNotEmpty) ...[
          SizedBox(height: 8.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: quickOptions!.map((opt) {
                final isSelected = value == opt;
                final optLabel =
                    quickOptionLabels?[opt] ??
                    (opt is int || opt == opt.toInt()
                        ? '${opt.toInt()}'
                        : opt.toStringAsFixed(1));

                return Padding(
                  padding: EdgeInsetsDirectional.only(end: 6.w),
                  child: ChoiceChip(
                    label: Text(optLabel),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) onChanged(opt);
                    },
                    visualDensity: VisualDensity.compact,
                    labelStyle: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}
