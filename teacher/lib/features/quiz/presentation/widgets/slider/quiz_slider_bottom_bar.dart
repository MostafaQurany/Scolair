import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:scolair_teacher/core/localization/localization_extension.dart';

class SliderBottomBar extends StatelessWidget {
  const SliderBottomBar({
    required this.currentIndex,
    required this.isLastSlide,
    required this.onBack,
    required this.onNext,
    required this.onAddNew,
    required this.onDone,
    super.key,
  });

  final int currentIndex;
  final bool isLastSlide;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onAddNew;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(
              context,
            ).colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Row(
        children: [
          TextButton(
            onPressed: currentIndex > 0 ? onBack : null,
            child: Text(context.l10n.back),
          ),
          const Spacer(),
          FilledButton(
            onPressed: isLastSlide ? onDone : null,
            child: Text(context.l10n.done),
          ),
          SizedBox(width: 8.w),
          if (isLastSlide) ...[
            OutlinedButton(
              onPressed: onAddNew,
              child: Text(context.l10n.addNew),
            ),
          ] else ...[
            OutlinedButton(onPressed: onNext, child: Text(context.l10n.next)),
          ],
        ],
      ),
    ),
  );
}
