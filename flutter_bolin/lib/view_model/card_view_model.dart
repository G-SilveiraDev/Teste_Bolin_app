
import 'package:flutter/material.dart';

class CardViewModel {
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? content;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const CardViewModel({
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.content,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });
}
