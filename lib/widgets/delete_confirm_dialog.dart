import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Diálogo de confirmación para eliminar una cuenta.
class DeleteConfirmDialog extends StatelessWidget {
  final String accountName;
  final VoidCallback onConfirm;

  const DeleteConfirmDialog({
    super.key,
    required this.accountName,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ícono de advertencia
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppTheme.errorRed.withAlpha(20),
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.errorRed.withAlpha(60)),
              ),
              child: const Icon(
                Icons.delete_forever_rounded,
                color: AppTheme.errorRed,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '¿Eliminar cuenta?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
                children: [
                  const TextSpan(text: '¿Estás seguro de eliminar la cuenta '),
                  TextSpan(
                    text: '"$accountName"',
                    style: const TextStyle(
                      color: AppTheme.accentCyan,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const TextSpan(
                      text: '?\n\nEsta acción no se puede deshacer.'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      onConfirm();
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorRed,
                    ),
                    child: const Text('Eliminar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
