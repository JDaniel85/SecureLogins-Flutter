import 'package:flutter/material.dart';
import '../models/account.dart';
import '../models/limited_user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'package:intl/intl.dart';

/// Diálogo reutilizable para agregar/actualizar cuentas.
/// Equivale al AccountFormActivity de Android pero dentro de un Dialog.
class AccountDialog extends StatefulWidget {
  final Account? account; // null = agregar, no-null = editar
  final Function(Account) onSave;

  const AccountDialog({
    super.key,
    this.account,
    required this.onSave,
  });

  @override
  State<AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends State<AccountDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _sitioCtrl;
  late TextEditingController _correoCtrl;
  late TextEditingController _contrasenaCtrl;
  late TextEditingController _confirmarCtrl;
  late TextEditingController _fechaCtrl;
  late TextEditingController _usuarioCtrl;
  late TextEditingController _telefonoCtrl;
  late TextEditingController _preguntaCtrl;
  late TextEditingController _pistaCtrl;
  late TextEditingController _correoAltCtrl;
  late TextEditingController _notasCtrl;
  late TextEditingController _urlCtrl;

  bool _accesoExterno = false;
  String _categoria = '';
  String _uso = '';
  String _assignedTo = '';
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  List<LimitedUser> _limitedUsers = [];
  bool _loadingUsers = true;

  bool get _isEditing => widget.account != null;

  static const List<String> _categorias = [
    'Red Social',
    'Correo',
    'Banca',
    'Trabajo',
    'Entretenimiento',
    'Educación',
    'Compras',
    'Salud',
    'Gobierno',
    'Otro',
  ];

  static const List<String> _usos = [
    'Personal',
    'Profesional',
    'Académico',
    'Temporal',
    'Compartido',
  ];

  @override
  void initState() {
    super.initState();
    final a = widget.account;
    _sitioCtrl = TextEditingController(text: a?.nombreSitio ?? '');
    _correoCtrl = TextEditingController(text: a?.correo ?? '');
    _contrasenaCtrl = TextEditingController(text: a?.contrasena ?? '');
    _confirmarCtrl = TextEditingController(text: a?.contrasena ?? '');
    _fechaCtrl = TextEditingController(text: a?.fechaRegistro ?? '');
    _usuarioCtrl = TextEditingController(text: a?.nombreUsuario ?? '');
    _telefonoCtrl = TextEditingController(text: a?.telefono ?? '');
    _preguntaCtrl = TextEditingController(text: a?.preguntaSecreta ?? '');
    _pistaCtrl = TextEditingController(text: a?.pistaContrasena ?? '');
    _correoAltCtrl = TextEditingController(text: a?.correoAlterno ?? '');
    _notasCtrl = TextEditingController(text: a?.notas ?? '');
    _urlCtrl = TextEditingController(text: a?.url ?? '');
    _accesoExterno = a?.accesoExterno ?? false;
    _categoria = a?.categoria ?? '';
    _uso = a?.uso ?? '';
    _assignedTo = a?.assignedTo ?? '';
    _loadLimitedUsers();
  }

  Future<void> _loadLimitedUsers() async {
    try {
      final users = await AuthService().getLimitedUsersList();
      if (mounted) {
        setState(() {
          _limitedUsers = users;
          _loadingUsers = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadingUsers = false);
      }
    }
  }

  @override
  void dispose() {
    _sitioCtrl.dispose();
    _correoCtrl.dispose();
    _contrasenaCtrl.dispose();
    _confirmarCtrl.dispose();
    _fechaCtrl.dispose();
    _usuarioCtrl.dispose();
    _telefonoCtrl.dispose();
    _preguntaCtrl.dispose();
    _pistaCtrl.dispose();
    _correoAltCtrl.dispose();
    _notasCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.accentCyan,
              surface: AppTheme.cardDark,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      _fechaCtrl.text = DateFormat('dd/MM/yyyy').format(date);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final account = Account(
      id: widget.account?.id ?? '',
      nombreSitio: _sitioCtrl.text.trim(),
      correo: _correoCtrl.text.trim(),
      contrasena: _contrasenaCtrl.text,
      fechaRegistro: _fechaCtrl.text.trim(),
      nombreUsuario: _usuarioCtrl.text.trim(),
      telefono: _telefonoCtrl.text.trim(),
      preguntaSecreta: _preguntaCtrl.text.trim(),
      pistaContrasena: _pistaCtrl.text.trim(),
      correoAlterno: _correoAltCtrl.text.trim(),
      accesoExterno: _accesoExterno,
      notas: _notasCtrl.text.trim(),
      categoria: _categoria,
      uso: _uso,
      url: _urlCtrl.text.trim(),
      assignedTo: _assignedTo,
    );

    widget.onSave(account);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.cardBorder),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          maxWidth: 500,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            _buildHeader(),
            const Divider(height: 1, color: AppTheme.dividerColor),
            // Form content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Asignar a usuario
                      _buildSection('Asignar a Usuario', Icons.person_outline, [
                        _buildUserAssignmentDropdown(),
                      ]),
                      const SizedBox(height: 16),
                      _buildSection('Información Principal', Icons.web, [
                        _buildTextField(
                          controller: _sitioCtrl,
                          label: 'Nombre del Sitio / App',
                          hint: 'Ej: Google, Facebook...',
                          icon: Icons.language,
                          required: true,
                        ),
                        _buildTextField(
                          controller: _urlCtrl,
                          label: 'URL',
                          hint: 'https://...',
                          icon: Icons.link,
                          keyboardType: TextInputType.url,
                        ),
                        _buildDropdown(
                          value: _categoria.isEmpty ? null : _categoria,
                          items: _categorias,
                          label: 'Categoría',
                          icon: Icons.category_outlined,
                          onChanged: (v) => setState(() => _categoria = v ?? ''),
                        ),
                        _buildDropdown(
                          value: _uso.isEmpty ? null : _uso,
                          items: _usos,
                          label: 'Tipo de Uso',
                          icon: Icons.work_outline,
                          onChanged: (v) => setState(() => _uso = v ?? ''),
                        ),
                      ]),
                      const SizedBox(height: 16),
                      _buildSection('Credenciales', Icons.key, [
                        _buildTextField(
                          controller: _correoCtrl,
                          label: 'Correo electrónico',
                          hint: 'tu@email.com',
                          icon: Icons.email_outlined,
                          required: true,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'El correo es obligatorio';
                            }
                            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                              return 'Ingresa un correo válido';
                            }
                            return null;
                          },
                        ),
                        _buildTextField(
                          controller: _usuarioCtrl,
                          label: 'Nombre de Usuario',
                          hint: 'username',
                          icon: Icons.person_outline,
                        ),
                        _buildTextField(
                          controller: _contrasenaCtrl,
                          label: 'Contraseña',
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          required: true,
                          obscure: _obscurePass,
                          onToggleObscure: () =>
                              setState(() => _obscurePass = !_obscurePass),
                        ),
                        _buildTextField(
                          controller: _confirmarCtrl,
                          label: 'Confirmar Contraseña',
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          required: true,
                          obscure: _obscureConfirm,
                          onToggleObscure: () =>
                              setState(() => _obscureConfirm = !_obscureConfirm),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Confirma la contraseña';
                            }
                            if (v != _contrasenaCtrl.text) {
                              return 'Las contraseñas no coinciden';
                            }
                            return null;
                          },
                        ),
                      ]),
                      const SizedBox(height: 16),
                      _buildSection('Seguridad', Icons.shield_outlined, [
                        _buildTextField(
                          controller: _preguntaCtrl,
                          label: 'Pregunta Secreta',
                          hint: '¿Nombre de tu primera mascota?',
                          icon: Icons.help_outline,
                        ),
                        _buildTextField(
                          controller: _pistaCtrl,
                          label: 'Pista de Contraseña',
                          hint: 'Una pista para recordar...',
                          icon: Icons.lightbulb_outline,
                        ),
                      ]),
                      const SizedBox(height: 16),
                      _buildSection('Contacto y Extras', Icons.contact_mail_outlined, [
                        _buildTextField(
                          controller: _telefonoCtrl,
                          label: 'Teléfono',
                          hint: '+52 ...',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        _buildTextField(
                          controller: _correoAltCtrl,
                          label: 'Correo Alterno',
                          hint: 'otro@email.com',
                          icon: Icons.alternate_email,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        _buildDateField(),
                        _buildCheckbox(),
                        _buildTextField(
                          controller: _notasCtrl,
                          label: 'Notas',
                          hint: 'Notas adicionales...',
                          icon: Icons.notes,
                          maxLines: 3,
                        ),
                      ]),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: AppTheme.dividerColor),
            // Botones
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppTheme.accentGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _isEditing ? Icons.edit_note : Icons.add_circle_outline,
              color: AppTheme.primaryDark,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Actualizar Cuenta' : 'Nueva Cuenta',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  _isEditing
                      ? 'Modifica los datos de tu cuenta'
                      : 'Registra una nueva cuenta de acceso',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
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
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppTheme.accentCyan),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.accentCyan,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...children,
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    required IconData icon,
    bool required = false,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        maxLines: obscure ? 1 : maxLines,
        style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, size: 20),
          suffixIcon: onToggleObscure != null
              ? IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                  ),
                  onPressed: onToggleObscure,
                )
              : null,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        validator: validator ??
            (required
                ? (v) {
                    if (v == null || v.trim().isEmpty) {
                      return '$label es obligatorio';
                    }
                    return null;
                  }
                : null),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required String label,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        dropdownColor: AppTheme.surfaceDark,
        style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDateField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _fechaCtrl,
        readOnly: true,
        onTap: _pickDate,
        style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
        decoration: const InputDecoration(
          labelText: 'Fecha de Registro',
          hintText: 'dd/mm/aaaa',
          prefixIcon: Icon(Icons.calendar_today_outlined, size: 20),
          contentPadding:
              EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildCheckbox() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: CheckboxListTile(
          title: const Text(
            'Acceso Externo',
            style: TextStyle(fontSize: 14, color: AppTheme.textPrimary),
          ),
          subtitle: const Text(
            'Permite acceso desde otros dispositivos',
            style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          secondary: const Icon(Icons.devices_outlined,
              color: AppTheme.textSecondary, size: 20),
          value: _accesoExterno,
          onChanged: (v) => setState(() => _accesoExterno = v ?? false),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildUserAssignmentDropdown() {
    if (_loadingUsers) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppTheme.accentCyan,
            ),
          ),
        ),
      );
    }

    if (_limitedUsers.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: AppTheme.textMuted),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'No hay usuarios registrados. Registra uno desde el menú.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: _assignedTo.isEmpty ? null : _assignedTo,
        decoration: const InputDecoration(
          labelText: 'Asignar a usuario',
          hintText: 'Selecciona un usuario',
          prefixIcon: Icon(Icons.person_outline),
        ),
        dropdownColor: AppTheme.cardDark,
        items: _limitedUsers.map((user) {
          return DropdownMenuItem<String>(
            value: user.uid,
            child: Text(
              user.displayLabel,
              style: const TextStyle(fontSize: 14),
            ),
          );
        }).toList(),
        onChanged: (v) => setState(() => _assignedTo = v ?? ''),
        validator: (v) {
          if (v == null || v.isEmpty) {
            return 'Selecciona un usuario para asignar la cuenta';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _save,
              icon: Icon(
                _isEditing ? Icons.save_outlined : Icons.add,
                size: 18,
              ),
              label: Text(_isEditing ? 'Actualizar' : 'Guardar'),
            ),
          ),
        ],
      ),
    );
  }
}
