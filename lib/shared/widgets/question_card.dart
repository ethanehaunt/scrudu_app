import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class QuestionDraft {
  final TextEditingController textCtrl = TextEditingController();
  final List<TextEditingController> optionCtrls =
      List.generate(4, (_) => TextEditingController());
  int correctIndex = 0;
}

class QuestionCard extends StatelessWidget {
  final int index;
  final QuestionDraft draft;
  final VoidCallback? onRemove;
  final VoidCallback onChanged;

  const QuestionCard({
    required this.index,
    required this.draft,
    required this.onChanged,
    this.onRemove,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = context.colors.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                    color: primaryColor, shape: BoxShape.circle),
                child: Center(
                  child: Text('${index + 1}',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: context.colors.onPrimary)),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                  child: Text('Question ${index + 1}',
                      style: context.ts.labelMedium)),
              if (onRemove != null)
                IconButton(
                  icon: Icon(Icons.delete_outline,
                      color: context.colors.error, size: 20),
                  onPressed: onRemove,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: draft.textCtrl,
            style: context.ts.bodyMedium,
            maxLines: 2,
            onChanged: (_) => onChanged(),
            decoration: const InputDecoration(hintText: 'Enter question text…'),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Options (tap to mark correct)',
              style: context.ts.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          ...List.generate(4, (j) {
            final isCorrect = draft.correctIndex == j;
            final label = String.fromCharCode(65 + j);
            return GestureDetector(
              onTap: () {
                draft.correctIndex = j;
                onChanged();
              },
              child: AnimatedContainer(
                duration: AppDurations.fast,
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: isCorrect
                      ? primaryColor.withValues(alpha: 0.08)
                      : Colors.transparent,
                  borderRadius: AppRadius.smRadius,
                  border: Border.all(
                    color: isCorrect ? primaryColor : context.colors.border,
                    width: isCorrect ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCorrect ? primaryColor : Colors.transparent,
                        border: Border.all(
                            color: isCorrect ? primaryColor : context.colors.border),
                      ),
                      child: Center(
                        child: Text(label,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isCorrect ? context.colors.onPrimary : null)),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TextField(
                        controller: draft.optionCtrls[j],
                        style: context.ts.bodySmall,
                        onChanged: (_) => onChanged(),
                        decoration: InputDecoration(
                          hintText: 'Option $label',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (isCorrect)
                      Icon(Icons.check_circle_rounded,
                          color: primaryColor, size: 16),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
