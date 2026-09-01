import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class FormLabel extends StatelessWidget {
  final String text;
  final bool isDark;
  const FormLabel(this.text, {required this.isDark, super.key});

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.labelMedium(isDark: isDark));
}
