import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/note_model.dart';

class ColorPickerRow extends StatelessWidget {
  final NoteColor selected;
  final ValueChanged<NoteColor> onSelect;

  const ColorPickerRow({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.noteColorsDark : AppColors.noteColorsLight;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: NoteColor.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final colorEnum = NoteColor.values[index];
          final isSelected = colorEnum == selected;
          return GestureDetector(
            onTap: () => onSelect(colorEnum),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors[colorEnum],
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.black12,
                  width: isSelected ? 3 : 1,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: AppColors.primary)
                  : null,
            ),
          );
        },
      ),
    );
  }
}
