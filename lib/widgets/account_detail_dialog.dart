import 'package:flutter/material.dart';
import '../models/account.dart';
import '../theme/app_theme.dart';

/// Diálogo para mostrar los detalles de una cuenta.
/// La contraseña se muestra oculta y se puede revelar con toggle.
class AccountDetailDialog extends StatefulWidget {
  final Account account;

  const AccountDetailDialog({super.key, required this.account});

  @override
  State<AccountDetailDialog> createState() => _AccountDetailDialogState();
}

class _AccountDetailDialogState extends State<AccountDetailDialog> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.account;

    return Dialog(
      backgroundColor: AppTheme.cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.cardBorder),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: 500,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppTheme.accentGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        a.nombreSitio.isNotEmpty
                            ? a.nombreSitio[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.nombreSitio,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        if (a.categoria.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.accentCyan.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: AppTheme.accentCyan.withAlpha(60)),
                            ),
                            child: Text(
                              a.categoria,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.accentCyan,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    splashRadius: 20,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppTheme.dividerColor),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Contraseña con toggle
                    _buildPasswordRow(a.contrasena),
                    const SizedBox(height: 16),
                    // Detalles
                    _detailRow(Icons.email_outlined, 'Correo', a.correo),
                    _detailRow(Icons.person_outline, 'Usuario', a.nombreUsuario),
                    _detailRow(Icons.link, 'URL', a.url),
                    _detailRow(Icons.calendar_today_outlined, 'Fecha de Registro',
                        a.fechaRegistro),
                    _detailRow(Icons.work_outline, 'Uso', a.uso),
                    _detailRow(Icons.phone_outlined, 'Teléfono', a.telefono),
                    _detailRow(Icons.alternate_email, 'Correo Alterno',
                        a.correoAlterno),
                    _detailRow(Icons.help_outline, 'Pregunta Secreta',
                        a.preguntaSecreta),
                    _detailRow(Icons.lightbulb_outline, 'Pista',
                        a.pistaContrasena),
                    _detailRow(Icons.devices_outlined, 'Acceso Externo',
                        a.accesoExterno ? 'Sí' : 'No'),
                    _detailRow(Icons.notes, 'Notas', a.notas),
                    _detailRow(Icons.login, 'Tipo de Acceso', a.getTipoAcceso()),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: AppTheme.dividerColor),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cerrar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordRow(String password) {
    final display = _showPassword ? password : '•' * password.length.clamp(8, 30);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, size: 20, color: AppTheme.accentPurple),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Contraseña',
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 2),
                Text(
                  display,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: _showPassword
                        ? AppTheme.accentPurple
                        : AppTheme.textSecondary,
                    letterSpacing: _showPassword ? 0 : 2,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _showPassword = !_showPassword),
            icon: Icon(
              _showPassword ? Icons.visibility : Icons.visibility_off,
              size: 20,
              color: AppTheme.textSecondary,
            ),
            splashRadius: 18,
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
