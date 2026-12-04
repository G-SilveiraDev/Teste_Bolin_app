import 'package:flutter/foundation.dart';

class AvatarViewModel {
  final String initials;
  final double size;
  final bool highlighted;
  final VoidCallback? onTap;

  const AvatarViewModel({
    required this.initials,
    this.size = 40,
    this.highlighted = false,
    this.onTap,
  });
}
