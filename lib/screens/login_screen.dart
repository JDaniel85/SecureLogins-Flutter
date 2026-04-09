import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../theme/app_theme.dart';
import 'account_list_screen.dart';
import 'admin_register_screen.dart';

/// Pantalla de inicio de sesión con flujo idéntico al LoginActivity de Android.
/// Estado 1: Si no hay admin → botón "Empezar"
/// Estado 2: Si hay admin → tarjetas "Ver Cuentas" (LIMITED) y "Administrar" (ROOT)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    _animController.forward();

    // Verificar si existe admin al abrir la pantalla y auto-login
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authVm = context.read<AuthViewModel>();
      await authVm.checkAdminExists();
      if (authVm.isLoggedIn && authVm.currentRole.isNotEmpty && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AccountListScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  /// Muestra diálogo de login para usuario LIMITED (email + contraseña).
  void _showLimitedUserLoginDialog() {
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool obscure = true;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            backgroundColor: AppTheme.cardDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppTheme.cardBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.accentTeal, Color(0xFF388E3C)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.person_outline,
                          color: AppTheme.primaryDark, size: 28),
                    ),
                    const SizedBox(height: 16),
                    const Text('Acceso de Usuario',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary)),
                    const SizedBox(height: 4),
                    const Text('Ingresa tus credenciales para continuar',
                        style:
                            TextStyle(fontSize: 13, color: AppTheme.textMuted)),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        hintText: 'tu@email.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Ingresa tu correo' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: obscure,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        hintText: '••••••••',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(obscure
                              ? Icons.visibility_off
                              : Icons.visibility),
                          onPressed: () =>
                              setDialogState(() => obscure = !obscure),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Ingresa tu contraseña' : null,
                    ),
                    const SizedBox(height: 8),
                    Consumer<AuthViewModel>(
                      builder: (_, authVm, __) {
                        if (authVm.error != null) {
                          return Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.errorRed.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppTheme.errorRed.withAlpha(60)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: AppTheme.errorRed, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(authVm.error!,
                                      style: const TextStyle(
                                          color: AppTheme.errorRed,
                                          fontSize: 12)),
                                ),
                              ],
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              context.read<AuthViewModel>().clearError();
                              Navigator.of(dialogContext).pop();
                            },
                            child: const Text('Cancelar'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Consumer<AuthViewModel>(
                            builder: (_, authVm, __) {
                              return ElevatedButton(
                                onPressed: authVm.isLoading
                                    ? null
                                    : () async {
                                        if (!formKey.currentState!.validate()) return;
                                        final dialogNav = Navigator.of(dialogContext);
                                        final rootNav = Navigator.of(context);
                                        final success = await authVm.loginAsLimitedUser(
                                          emailCtrl.text.trim(),
                                          passwordCtrl.text,
                                        );
                                        if (success && mounted) {
                                          dialogNav.pop();
                                          rootNav.pushReplacement(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const AccountListScreen(),
                                            ),
                                          );
                                        }
                                      },
                                child: authVm.isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppTheme.primaryDark))
                                    : const Text('Ingresar'),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ).then((_) {
      if (mounted) context.read<AuthViewModel>().clearError();
    });
  }

  /// Muestra diálogo de login para administrador (ROOT).
  void _showAdminLoginDialog() {
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool obscure = true;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            backgroundColor: AppTheme.cardDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppTheme.cardBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: AppTheme.accentGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.admin_panel_settings,
                        color: AppTheme.primaryDark,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Acceso Administrador',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Ingresa tus credenciales de admin',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Email
                    TextFormField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        hintText: 'admin@email.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Por favor ingresa tu correo';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Contraseña
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: obscure,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        hintText: '••••••••',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscure
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setDialogState(() => obscure = !obscure);
                          },
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Por favor ingresa tu contraseña';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // Error
                    Consumer<AuthViewModel>(
                      builder: (_, authVm, __) {
                        if (authVm.error != null) {
                          return Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.errorRed.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppTheme.errorRed.withAlpha(60)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: AppTheme.errorRed, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    authVm.error!,
                                    style: const TextStyle(
                                      color: AppTheme.errorRed,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),

                    const SizedBox(height: 20),

                    // Botones
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              context.read<AuthViewModel>().clearError();
                              Navigator.of(dialogContext).pop();
                            },
                            child: const Text('Cancelar'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Consumer<AuthViewModel>(
                            builder: (_, authVm, __) {
                              return ElevatedButton(
                                onPressed: authVm.isLoading
                                    ? null
                                    : () async {
                                        if (!formKey.currentState!.validate()) {
                                          return;
                                        }
                                        final dialogNav = Navigator.of(dialogContext);
                                        final rootNav = Navigator.of(context);
                                        final success =
                                            await authVm.loginAsAdmin(
                                          emailCtrl.text.trim(),
                                          passwordCtrl.text,
                                        );
                                        if (success && mounted) {
                                          dialogNav.pop();
                                          rootNav.pushReplacement(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const AccountListScreen(),
                                            ),
                                          );
                                        }
                                      },
                                child: authVm.isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppTheme.primaryDark,
                                        ),
                                      )
                                    : const Text('Ingresar'),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ).then((_) {
      // Limpiar error al cerrar diálogo
      if (mounted) {
        context.read<AuthViewModel>().clearError();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Consumer<AuthViewModel>(
                  builder: (_, authVm, __) {
                    if (authVm.isLoading && !authVm.adminExists) {
                      return _buildLoading();
                    }

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildLogo(),
                        const SizedBox(height: 40),
                        if (!authVm.adminExists) ...[
                          // Estado 1: No hay admin, mostrar "Empezar"
                          _buildStartCard(),
                        ] else ...[
                          // Estado 2: Admin existe, mostrar tarjetas
                          _buildLimitedCard(),
                          const SizedBox(height: 16),
                          _buildRootCard(),
                        ],
                        const SizedBox(height: 20),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Column(
      children: [
        _buildLogo(),
        const SizedBox(height: 40),
        const CircularProgressIndicator(color: AppTheme.accentCyan),
        const SizedBox(height: 16),
        const Text(
          'Verificando estado...',
          style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppTheme.accentGradient,
            boxShadow: [
              BoxShadow(
                color: AppTheme.accentCyan.withAlpha(40),
                blurRadius: 20,
                spreadRadius: 3,
              ),
            ],
          ),
          child: const Icon(
            Icons.lock_outline_rounded,
            size: 40,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'SecureLogins',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [AppTheme.accentCyan, AppTheme.accentTeal],
                  ).createShader(const Rect.fromLTWH(0, 0, 200, 40)),
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Gestor de Contraseñas Seguro',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  /// Estado 1: Botón "Empezar" que navega al registro del admin.
  Widget _buildStartCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.accentCyan.withAlpha(20),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.accentCyan.withAlpha(60)),
            ),
            child: const Icon(
              Icons.person_add_outlined,
              color: AppTheme.accentCyan,
              size: 30,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Bienvenido',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'No hay un administrador registrado.\n'
            'Configura tu cuenta para comenzar a gestionar tus contraseñas de forma segura.',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AdminRegisterScreen()),
                );
              },
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
              label: const Text('Empezar'),
            ),
          ),
        ],
      ),
    );
  }

  /// Tarjeta "Ver Cuentas" — acceso LIMITED con biometría.
  Widget _buildLimitedCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2E1A), Color(0xFF1C2333)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentTeal.withAlpha(60)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentTeal.withAlpha(15),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _showLimitedUserLoginDialog,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppTheme.accentTeal.withAlpha(20),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: AppTheme.accentTeal.withAlpha(60)),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: AppTheme.accentTeal,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ver Cuentas',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.accentTeal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Acceso con credenciales',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary.withAlpha(200),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppTheme.accentTeal.withAlpha(150),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Tarjeta "Administrar" — acceso ROOT con credenciales.
  Widget _buildRootCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2233), Color(0xFF1C2333)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentCyan.withAlpha(60)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentCyan.withAlpha(15),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _showAdminLoginDialog,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withAlpha(20),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: AppTheme.accentCyan.withAlpha(60)),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings,
                    color: AppTheme.accentCyan,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Administrar',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.accentCyan,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Acceso completo con credenciales',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary.withAlpha(200),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppTheme.accentCyan.withAlpha(150),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
