
import 'package:flutter/material.dart';

import '../components/cards/card_component.dart';
import '../view_model/card_view_model.dart';

class CardFactory {
  static CardComponent create({
    String? title,
    String? subtitle,
    Widget? leading,
    Widget? trailing,
    Widget? content,
    VoidCallback? onTap,
    EdgeInsetsGeometry padding =
        const EdgeInsets.all(16),
  }) {
    return CardComponent(
      viewModel: CardViewModel(
        title: title,
        subtitle: subtitle,
        leading: leading,
        trailing: trailing,
        content: content,
        onTap: onTap,
        padding: padding,
      ),
    );
  }
}
