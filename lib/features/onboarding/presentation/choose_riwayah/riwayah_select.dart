import 'package:flutter/material.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/library/content_item.dart';

class RiwayahSelect extends StatelessWidget {
  final ContentItem riwayah;
  final bool isSelected;
  final VoidCallback onSelected;

  const RiwayahSelect({
    super.key,
    required this.riwayah,
    required this.isSelected,
    required this.onSelected,
  });

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(8);
    final tile = ListTile(
      shape: RoundedRectangleBorder(borderRadius: radius),
      selected: isSelected,
      selectedColor: colors.textPrimary,
      leading: AnimatedSwitcher(
        duration: _duration,
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
          key: ValueKey(isSelected),
          color: isSelected ? colors.accent : colors.label,
          size: 24,
        ),
      ),
      onTap: onSelected,
      title: Text(riwayah.name.displayText(context)),
      subtitle: Text(riwayah.qualityDisplayText(context)),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.download_rounded,
            size: 18,
          ),
          6.gapH,
          Text(riwayah.sizeText),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
    );

    return AnimatedContainer(
      duration: _duration,
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: isSelected
            ? colors.surfaceContainer
            : colors.surfaceContainer.withValues(alpha: 0),
        borderRadius: radius,
        border: Border.all(
          color: isSelected ? colors.strokeDarker : colors.stroke,
        ),
      ),
      child: Material(type: MaterialType.transparency, child: tile),
    );
  }
}
