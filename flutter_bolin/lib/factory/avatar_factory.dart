import 'package:flutter/foundation.dart';

import '../components/avatar/avatar_component.dart';
import '../view_model/avatar_view_model.dart';

class AvatarFactory {
  static AvatarComponent create({
    required String initials,
    double size = 40,
    bool highlighted = false,
    VoidCallback? onTap,
  }) {
    return AvatarComponent(
      viewModel: AvatarViewModel(
        initials: initials,
        size: size,
        highlighted: highlighted,
        onTap: onTap,
      ),
    );
  }

  static AvatarComponent small({required String initials}) =>
      create(initials: initials, size: 36);

  static AvatarComponent profile({
    required String initials,
    VoidCallback? onTap,
  }) =>
      create(initials: initials, size: 40, onTap: onTap);
}
