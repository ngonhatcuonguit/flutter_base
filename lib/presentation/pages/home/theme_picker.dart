import 'package:flutter/material.dart';
import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/l10n/l10n.dart';

class ThemePicker extends StatelessWidget {
  const ThemePicker({super.key, required this.value, required this.onChanged});

  final AppThemeMode value;
  final ValueChanged<AppThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final options = {
      AppThemeMode.light: text.light,
      AppThemeMode.dark: text.dark,
      AppThemeMode.system: text.system,
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal =
            constraints.maxWidth >= MediaQuery.textScalerOf(context).scale(260);
        return Flex(
          direction: horizontal ? Axis.horizontal : Axis.vertical,
          spacing: 10,
          children: options.entries.map((entry) {
            final selected = entry.key == value;
            final preview = ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CustomPaint(
                painter: _Landscape(entry.key),
                size: Size(
                  horizontal ? double.infinity : 72,
                  horizontal ? 78 : 42,
                ),
              ),
            );
            final label = Text(
              entry.value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? colors.primary : colors.onSurface,
              ),
            );
            final option = Semantics(
              selected: selected,
              inMutuallyExclusiveGroup: true,
              button: true,
              child: Material(
                color: selected
                    ? colors.primaryContainer
                    : colors.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: selected ? colors.primary : colors.outlineVariant,
                    width: selected ? 2 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(entry.key),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: horizontal
                        ? Column(
                            children: [
                              preview,
                              const SizedBox(height: 10),
                              label,
                            ],
                          )
                        : Row(
                            children: [
                              preview,
                              const SizedBox(width: 12),
                              Expanded(child: label),
                              if (selected)
                                Icon(Icons.check, color: colors.primary),
                            ],
                          ),
                  ),
                ),
              ),
            );
            return horizontal ? Expanded(child: option) : option;
          }).toList(),
        );
      },
    );
  }
}

/// The same scene in daylight, at night or split down the middle.
class _Landscape extends CustomPainter {
  const _Landscape(this.mode);
  final AppThemeMode mode;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final split = mode == AppThemeMode.system;
    for (final dark in [false, true]) {
      if (!split && dark != (mode == AppThemeMode.dark)) continue;
      canvas.save();
      if (split) {
        canvas.clipRect(Rect.fromLTWH(dark ? w / 2 : 0, 0, w / 2, h));
      }
      final sky = dark ? const Color(0xFF172A45) : const Color(0xFFC2ECE7);
      final paint = Paint()..color = sky;
      canvas.drawRect(Offset.zero & size, paint);
      final center = Offset(w * (dark ? .72 : .28), h * .33);
      canvas.drawCircle(
        center,
        h * .14,
        paint..color = dark ? const Color(0xFFEAF3FE) : const Color(0xFFFFB844),
      );
      if (dark) {
        canvas.drawCircle(
          center.translate(h * .06, -h * .05),
          h * .116,
          paint..color = sky,
        );
      }
      final ridge = Path()
        ..moveTo(0, h * .77)
        ..lineTo(w * .52, h * .36)
        ..lineTo(w, h * .78)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(
        ridge,
        paint..color = dark ? const Color(0xFF406891) : const Color(0xFF67B4AA),
      );
      final hill = Path()
        ..moveTo(0, h * .60)
        ..quadraticBezierTo(w * .4, h * .86, w, h * .58)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(
        hill,
        paint..color = dark ? const Color(0xFF254667) : const Color(0xFF218579),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Landscape oldDelegate) => oldDelegate.mode != mode;
}
