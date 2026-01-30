// widgets/logo_app.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LogoApp extends StatelessWidget {
  final double size;

  final Color? color;

  final bool showText;

  final Axis direction;

  final TextStyle? titleTextStyle;

  final TextStyle? subtitleTextStyle;

  const LogoApp({
    Key? key,
    this.size = 35,
    this.color,
    this.showText = false,
    this.direction = Axis.horizontal,
    this.titleTextStyle,
    this.subtitleTextStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final logoColor = color ?? Theme.of(context).colorScheme.primary;

    // Widget Logo SVG
    Widget logo = SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(
        'assets/svg/logo.svg',
        colorFilter: ColorFilter.mode(logoColor, BlendMode.srcIn),
        fit: BoxFit.contain,
      ),
    );

    // Widget Teks (judul + subtitle)
    Widget? textWidget;
    if (showText) {
      textWidget = Column(
        crossAxisAlignment: direction == Axis.horizontal
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'SchoolSync',
            style: titleTextStyle ??
                Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
          ),
          Text(
            'Smart School Management',
            style: subtitleTextStyle ??
                Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      fontStyle: FontStyle.italic,
                    ),
          ),
        ],
      );
    }

    // Tata letak: horizontal atau vertical
    return direction == Axis.horizontal
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              logo,
              const SizedBox(width: 8),
              if (showText) textWidget!,
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              logo,
              const SizedBox(height: 8),
              if (showText) textWidget!,
            ],
          );
  }
}