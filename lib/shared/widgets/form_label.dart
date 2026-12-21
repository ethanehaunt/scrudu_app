import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class FormLabel extends StatelessWidget {
  final String text;
  const FormLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) =>
      Text(text, style: context.ts.labelMedium);
}
