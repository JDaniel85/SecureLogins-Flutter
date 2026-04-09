import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/account.dart';
import '../models/limited_user.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/account_viewmodel.dart';
import '../widgets/account_dialog.dart';
import '../widgets/delete_confirm_dialog.dart';
import '../widgets/account_detail_dialog.dart';
import '../theme/app_theme.dart';
import '../services/firestore_service.dart';
import '../widgets/add_user_dialog.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

/// Pantalla principal de lista de cuentas.
/// Equivalente a AccountListActivity de Android.
/// Soporta roles ROOT/LIMITED con permisos diferenciados.
class AccountListScreen extends StatefulWidget {
  const AccountListScreen({super.key});

  @override
  State<AccountListScreen> createState() => _AccountListScreenState();
}

class _AccountListScreenState extends State<AccountListScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showAddDialog() {
    final authVm = context.read<AuthViewModel>();
    if (!authVm.isRoot) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solo el usuario Root puede registrar cuentas'),
        ),
      );
      return;
    }

    final accountVm = context.read<AccountViewModel>();

    showDialog(
      context: context,
      builder: (_) => AccountDialog(
        onSave: (account) async {
          await accountVm.addAccount(authVm.uid, account);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: AppTheme.successGreen, size: 20),
                    SizedBox(width: 8),
                    Text('Cuenta guardada exitosamente'),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  void _showEditDialog(Account account) {
    final authVm = context.read<AuthViewModel>();
    final accountVm = context.read<AccountViewModel>();

    showDialog(
      context: context,
      builder: (_) => AccountDialog(
        account: account,
        onSave: (updated) async {
          await accountVm.updateAccount(authVm.uid, updated);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: AppTheme.successGreen, size: 20),
                    SizedBox(width: 8),
                    Text('Cuenta actualizada'),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  void _showDeleteDialog(Account account) {
    final authVm = context.read<AuthViewModel>();
    final accountVm = context.read<AccountViewModel>();

    showDialog(
      context: context,
      builder: (_) => DeleteConfirmDialog(
        accountName: account.nombreSitio,
        onConfirm: () async {
          await accountVm.deleteAccount(authVm.uid, account.id);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.delete_outline,
                        color: AppTheme.errorRed, size: 20),
                    SizedBox(width: 8),
                    Text('Cuenta eliminada'),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  void _showDetailDialog(Account account) {
    showDialog(
      context: context,
      builder: (_) => AccountDetailDialog(account: account),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppTheme.cardBorder),
        ),
        title: const Text('Cerrar Sesión'),
        content: const Text(
          '¿Estás seguro de que deseas cerrar sesión?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await context.read<AuthViewModel>().logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  void _navigateToProfile() {
    final authVm = context.read<AuthViewModel>();
    if (!authVm.isRoot) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solo el administrador puede ver el perfil'),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final accountVm = context.watch<AccountViewModel>();
    final isRoot = authVm.isRoot;
    final userEmail = authVm.user?.email ?? '';
    final userName = isRoot
        ? (authVm.adminProfile?['nombre'] ?? '')
        : (authVm.limitedUserProfile?['nombre'] ?? '');

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceDark,
        automaticallyImplyLeading: false,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shield_outlined, color: AppTheme.accentCyan, size: 22),
            SizedBox(width: 8),
            Text('SecureLogins Alvarado-Olivares'),
          ],
        ),
        actions: [
          if (isRoot) ...[
            PopupMenuButton<String>(
              icon:
                  const Icon(Icons.more_vert, color: AppTheme.textSecondary),
              color: AppTheme.cardDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppTheme.cardBorder),
              ),
              onSelected: (value) {
                switch (value) {
                  case 'registrar':
                    _showAddDialog();
                    break;
                  case 'agregar_usuario':
                    showDialog(
                      context: context,
                      builder: (_) => const AddUserDialog(),
                    );
                    break;
                  case 'perfil':
                    _navigateToProfile();
                    break;
                  case 'cerrar_sesion':
                    _logout();
                    break;
                  case 'cerrar_app':
                    _logout();
                    break;
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'registrar',
                  child: Row(
                    children: [
                      Icon(Icons.add, size: 18, color: AppTheme.accentCyan),
                      SizedBox(width: 10),
                      Text('Registrar Cuenta',
                          style: TextStyle(color: AppTheme.textPrimary)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'agregar_usuario',
                  child: Row(
                    children: [
                      Icon(Icons.person_add, size: 18, color: AppTheme.accentTeal),
                      SizedBox(width: 10),
                      Text('Agregar Usuario',
                          style: TextStyle(color: AppTheme.textPrimary)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'perfil',
                  child: Row(
                    children: [
                      Icon(Icons.person_outline,
                          size: 18, color: AppTheme.accentCyan),
                      SizedBox(width: 10),
                      Text('Mi Perfil',
                          style: TextStyle(color: AppTheme.textPrimary)),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'cerrar_sesion',
                  child: Row(
                    children: [
                      Icon(Icons.logout,
                          size: 18, color: AppTheme.textSecondary),
                      SizedBox(width: 10),
                      Text('Cerrar Sesión',
                          style: TextStyle(color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.logout, color: AppTheme.textSecondary),
              tooltip: 'Cerrar Sesión',
              onPressed: _logout,
            ),
          ],
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.dividerColor),
        ),
      ),
      body: Column(
        children: [
          // Welcome bar
          _buildWelcomeBar(
            userName.isNotEmpty ? userName : userEmail,
            userEmail,
            isRoot,
          ),
          const Divider(height: 1, color: AppTheme.dividerColor),
          // Content based on selected tab
          Expanded(
            child: _selectedNavIndex == 1 && isRoot
                ? _buildUsersListView()
                : StreamBuilder<List<Account>>(
                    stream: isRoot
                        ? accountVm.getAccounts(authVm.uid)
                        : FirestoreService().getAccountsForLimitedUser(
                            authVm.adminUid, authVm.limitedUserUid),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.accentCyan,
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline,
                                  size: 48, color: AppTheme.errorRed),
                              const SizedBox(height: 12),
                              Text(
                                'Error al cargar cuentas',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${snapshot.error}',
                                style: Theme.of(context).textTheme.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }

                      final accounts = snapshot.data ?? [];

                      if (accounts.isEmpty) {
                        return _buildEmptyState();
                      }

                      return _buildAccountList(accounts, isRoot);
                    },
                  ),
          ),
        ],
      ),
      // FAB solo visible para ROOT en tab de cuentas
      floatingActionButton: isRoot && _selectedNavIndex == 0
          ? FloatingActionButton(
              onPressed: _showAddDialog,
              tooltip: 'Agregar Cuenta',
              child: const Icon(Icons.add, size: 28),
            )
          : null,
      // Bottom Navigation
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.dividerColor, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedNavIndex,
          backgroundColor: AppTheme.surfaceDark,
          selectedItemColor: AppTheme.accentCyan,
          unselectedItemColor: AppTheme.textMuted,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            if (isRoot) {
              // ROOT: 3 tabs - Cuentas(0), Usuarios(1), Perfil(2)
              if (index == 2) {
                _navigateToProfile();
                Future.delayed(const Duration(milliseconds: 200), () {
                  if (mounted) setState(() => _selectedNavIndex = 0);
                });
              } else {
                setState(() => _selectedNavIndex = index);
              }
            } else {
              // LIMITED: 2 tabs - Cuentas(0), Perfil(1) - no perfil, solo logout
              setState(() => _selectedNavIndex = index);
              if (index == 1) {
                _logout();
                Future.delayed(const Duration(milliseconds: 200), () {
                  if (mounted) setState(() => _selectedNavIndex = 0);
                });
              }
            }
          },
          items: isRoot
              ? const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.lock_outline),
                    label: 'Cuentas',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.people_outline),
                    label: 'Usuarios',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline),
                    label: 'Perfil',
                  ),
                ]
              : const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.lock_outline),
                    label: 'Cuentas',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.logout),
                    label: 'Salir',
                  ),
                ],
        ),
      ),
    );
  }

  Widget _buildUsersListView() {
    final authVm = context.read<AuthViewModel>();
    return StreamBuilder<List<LimitedUser>>(
      stream: authVm.getLimitedUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.accentCyan),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppTheme.errorRed),
                const SizedBox(height: 12),
                Text('Error al cargar usuarios',
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          );
        }

        final users = snapshot.data ?? [];

        if (users.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.people_outline,
                    size: 64, color: AppTheme.textMuted.withAlpha(80)),
                const SizedBox(height: 16),
                Text('No hay usuarios registrados',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  'Agrega usuarios desde el menú',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.accentTeal, Color(0xFF388E3C)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.person,
                        color: AppTheme.primaryDark, size: 22),
                  ),
                  title: Text(
                    user.nombre,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildWelcomeBar(String name, String email, bool isRoot) {
    final displayName = name.isNotEmpty ? name : 'Usuario';

    return Container(
      color: AppTheme.surfaceDark,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppTheme.accentGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Bienvenido, $displayName!',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    // Rojo para ROOT, Verde para LIMITED (como en Android)
                    color: isRoot
                        ? const Color(0xFFD32F2F)
                        : const Color(0xFF388E3C),
                  ),
                ),
                if (email.isNotEmpty)
                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          // Rol badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isRoot
                  ? const Color(0xFFD32F2F).withAlpha(20)
                  : AppTheme.accentTeal.withAlpha(20),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isRoot
                    ? const Color(0xFFD32F2F).withAlpha(60)
                    : AppTheme.accentTeal.withAlpha(60),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isRoot ? Icons.admin_panel_settings : Icons.person_outline,
                  size: 14,
                  color: isRoot
                      ? const Color(0xFFD32F2F)
                      : AppTheme.accentTeal,
                ),
                const SizedBox(width: 4),
                Text(
                  isRoot ? 'ROOT' : 'LIMITED',
                  style: TextStyle(
                    fontSize: 11,
                    color: isRoot
                        ? const Color(0xFFD32F2F)
                        : AppTheme.accentTeal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final isRoot = context.read<AuthViewModel>().isRoot;
    return FadeTransition(
      opacity: _animController,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: const Icon(
                Icons.lock_open_outlined,
                size: 40,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Sin cuentas registradas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              isRoot
                  ? 'Toca el botón + para agregar tu primera cuenta'
                  : 'No hay cuentas registradas aún',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountList(List<Account> accounts, bool isRoot) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
      itemCount: accounts.length,
      itemBuilder: (context, index) {
        final account = accounts[index];
        return _buildAccountCard(account, index, isRoot);
      },
    );
  }

  Widget _buildAccountCard(Account account, int index, bool isRoot) {
    // Colores para las iniciales según la categoría
    final categoryColors = {
      'Red Social': AppTheme.accentCyan,
      'Correo': AppTheme.accentPurple,
      'Banca': AppTheme.accentOrange,
      'Trabajo': AppTheme.accentTeal,
      'Entretenimiento': const Color(0xFFFF7B72),
      'Educación': const Color(0xFFD2A8FF),
      'Compras': const Color(0xFFFFA657),
      'Salud': const Color(0xFF7EE787),
      'Gobierno': const Color(0xFF79C0FF),
    };

    final color = categoryColors[account.categoria] ?? AppTheme.accentCyan;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (index * 50).clamp(0, 300)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              if (isRoot) {
                _showDetailDialog(account);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'No tienes permisos para ver los detalles de esta cuenta.',
                    ),
                  ),
                );
              }
            },
            onLongPress: isRoot ? () => _showDeleteDialog(account) : null,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Avatar con inicial
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.withAlpha(60)),
                    ),
                    child: Center(
                      child: Text(
                        account.nombreSitio.isNotEmpty
                            ? account.nombreSitio[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                account.nombreSitio,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (account.categoria.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: color.withAlpha(15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  account.categoria,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: color,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.email_outlined,
                                size: 13, color: AppTheme.textMuted),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                account.correo.isNotEmpty
                                    ? account.correo
                                    : '—',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (account.fechaRegistro.isNotEmpty) ...[
                              const Icon(Icons.schedule,
                                  size: 12, color: AppTheme.textMuted),
                              const SizedBox(width: 4),
                              Text(
                                account.fechaRegistro,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            const Icon(Icons.login,
                                size: 12, color: AppTheme.textMuted),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                account.getTipoAcceso(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textMuted,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Acciones (solo ROOT)
                  if (isRoot)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 34,
                          height: 34,
                          child: IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                size: 18, color: AppTheme.accentCyan),
                            onPressed: () => _showEditDialog(account),
                            splashRadius: 18,
                            padding: EdgeInsets.zero,
                            tooltip: 'Editar',
                          ),
                        ),
                        SizedBox(
                          width: 34,
                          height: 34,
                          child: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                size: 18, color: AppTheme.errorRed),
                            onPressed: () => _showDeleteDialog(account),
                            splashRadius: 18,
                            padding: EdgeInsets.zero,
                            tooltip: 'Eliminar',
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
