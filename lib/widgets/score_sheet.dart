import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Total skor yang diarsir di kolom angka, seperti lembar jawaban komputer.
class ScoreSheet extends StatelessWidget {
  const ScoreSheet({super.key, required this.total});

  /// Null menampilkan lembar yang masih kosong.
  final int? total;

  static const _column = 40.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final digits = total?.toString().split('') ?? const ['', '', ''];
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 450);

    Widget cell(Widget child, {double height = 26}) => SizedBox(
      width: _column,
      height: height,
      child: Center(child: child),
    );

    Widget bubble(int number, {required bool filled}) => AnimatedContainer(
      duration: duration,
      width: 28,
      height: 19,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: filled ? colors.onSurface : colors.onSurface.withAlpha(0),
        shape: StadiumBorder(
          side: BorderSide(
            color: filled ? colors.onSurface : colors.outline,
            width: 1.2,
          ),
        ),
      ),
      child: Text(
        '$number',
        style: TextStyle(
          fontSize: 11,
          height: 1,
          color: filled ? colors.surfaceContainerLowest : colors.primary,
        ),
      ),
    );

    return Semantics(
      container: true,
      label: total == null ? 'Belum ada skor' : 'Total skor $total',
      excludeSemantics: true,
      // Lembar ini gambar: angkanya sudah besar dan dibacakan lewat label
      child: MediaQuery.withNoTextScaling(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 18),
                for (final digit in digits)
                  Container(
                    width: _column,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.outline, width: 0.6),
                    ),
                    child: Text(
                      digit,
                      style: scoreStyle.copyWith(
                        fontSize: 32,
                        height: 1,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (var number = 0; number < 10; number++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tanda pembaca mesin di tepi formulir
                  SizedBox(
                    width: 18,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 10,
                        height: 5,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  for (final digit in digits)
                    cell(bubble(number, filled: digit == '$number')),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
