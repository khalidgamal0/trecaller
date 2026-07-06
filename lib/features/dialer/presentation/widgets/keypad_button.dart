import 'package:flutter/material.dart';

import '../../../../core/theme/app_text_styles.dart';

class KeypadButton extends StatelessWidget {
  const KeypadButton({
    super.key,
    required this.number,
    this.letters = '',
  });

  final String number;
  final String letters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 80,
      height: 80,
      child: Material(
        color: theme.colorScheme.surfaceContainerHighest,
        shape: const CircleBorder(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              number,
              style: AppTextStyles.title(
                color: theme.colorScheme.onSurface,
              ).copyWith(fontWeight: FontWeight.w300, fontSize: 36),
            ),
            if (letters.isNotEmpty)
              Text(
                letters,
                style: AppTextStyles.caption2(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
