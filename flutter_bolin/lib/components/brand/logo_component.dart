import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../view_model/logo_view_model.dart';

/// Logo do Bolin: símbolo "b" sobre quadrado arredondado
/// + wordmark "bolin." (mesmo desenho de assets/brand/bolin_logo.svg).
class LogoComponent extends StatelessWidget {
  final LogoViewModel viewModel;

  const LogoComponent({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final size = viewModel.size;
    final mark = Semantics(
      label: 'Bolin',
      child: CustomPaint(
        size: Size.square(size),
        painter: _LogoMarkPainter(),
      ),
    );

    if (!viewModel.showWordmark) return mark;

    final style = AppTextStyles.headingLarge.copyWith(
      fontSize: size * 0.7,
      height: 1,
      letterSpacing: -0.5,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.25 + AppSpacing.xSmall),
        ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              text: 'bolin',
              style: style,
              children: [
                TextSpan(
                  text: '.',
                  style: style.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Desenho em grade 64×64, igual ao SVG.
class _LogoMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, 64 * s, 64 * s),
        Radius.circular(16 * s),
      ),
      Paint()..color = AppColors.primary,
    );

    final ink = Paint()..color = AppColors.background;

    // Haste do "b".
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(18 * s, 12 * s, 8 * s, 40 * s),
        Radius.circular(4 * s),
      ),
      ink,
    );

    // Bojo do "b".
    canvas.drawCircle(
      Offset(34 * s, 38 * s),
      11 * s,
      Paint()
        ..color = AppColors.background
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8 * s,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
