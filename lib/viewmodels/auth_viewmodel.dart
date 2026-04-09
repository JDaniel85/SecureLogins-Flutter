import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/limited_user.dart';

/// ViewModel para la autenticación.
/// Patrón MVVM: extiende ChangeNotifier para notificar a la UI.
/// Maneja roles ROOT/LIMITED.
class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _adminExists = false;
  String _currentRole = 'LIMITED';
  Map<String, dynamic>? _adminProfile;
  Map<String, dynamic>? _limitedUserProfile;
  String _limitedUserUid = '';
  String _adminUid = '';

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  String get uid => _user?.uid ?? '';
  bool get adminExists => _adminExists;
  String get currentRole => _currentRole;
  bool get isRoot => _currentRole == 'ROOT';
  Map<String, dynamic>? get adminProfile => _adminProfile;
  Map<String, dynamic>? get limitedUserProfile => _limitedUserProfile;
  String get limitedUserUid => _limitedUserUid;
  String get adminUid => _adminUid;

  AuthViewModel() {
    _authService.authStateChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  /// Verifica si ya existe un admin registrado.
  Future<void> checkAdminExists() async {
    _isLoading = true;
    notifyListeners();

    try {
      _adminExists = await _authService.checkAdminExists();
      // Obtener el UID del admin para queries
      _adminUid = await _authService.getAdminUid() ?? '';

      // Restaurar rol si el usuario ya tiene sesión iniciada (hot restart / app open)
      if (_user != null) {
        if (_user!.uid == _adminUid) {
          _currentRole = 'ROOT';
          await loadAdminProfile();
        } else {
          final isLimited = await _authService.isLimitedUser(_user!.uid);
          if (isLimited) {
            _currentRole = 'LIMITED';
            _limitedUserUid = _user!.uid;
            await loadLimitedUserProfile();
          } else {
            // Usuario en auth pero no en base de datos, sesión inválida
            await logout();
          }
        }
      }
    } catch (e) {
      _error = 'Error al verificar estado: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Registrar usuario admin (ROOT) por primera vez.
  Future<bool> registerAdmin(
    String email,
    String password,
    String nombre,
    String telefono,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _authService.register(email, password);
      final uid = credential.user!.uid;

      await _authService.saveAdminProfile(
        uid: uid,
        nombre: nombre,
        email: email,
        telefono: telefono,
      );

      _adminExists = true;
      _adminUid = uid;
      _currentRole = 'ROOT';
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _error = _mapAuthError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = 'Error inesperado: $e';
      notifyListeners();
      return false;
    }
  }

  /// Iniciar sesión como admin (ROOT).
  Future<bool> loginAsAdmin(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.signIn(email, password);
      final uid = _authService.currentUser!.uid;

      final isAdmin = await _authService.isAdmin(uid);
      if (!isAdmin) {
        await _authService.signOut();
        _isLoading = false;
        _error = 'Esta cuenta no tiene permisos de administrador';
        notifyListeners();
        return false;
      }

      _currentRole = 'ROOT';
      _adminUid = uid;
      _adminProfile = await _authService.getAdminProfile(uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _error = _mapAuthError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = 'Error inesperado: $e';
      notifyListeners();
      return false;
    }
  }

  /// Acceso como usuario LIMITED (solo marca el rol, sin auth).
  void loginAsLimited() {
    _currentRole = 'LIMITED';
    notifyListeners();
  }

  /// Iniciar sesión como usuario LIMITED con email + password.
  Future<bool> loginAsLimitedUser(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.signIn(email, password);
      final uid = _authService.currentUser!.uid;

      // Verificar que es un usuario LIMITED
      final isLimited = await _authService.isLimitedUser(uid);
      if (!isLimited) {
        await _authService.signOut();
        _isLoading = false;
        _error = 'Esta cuenta no es un usuario registrado';
        notifyListeners();
        return false;
      }

      _currentRole = 'LIMITED';
      _limitedUserUid = uid;
      _limitedUserProfile = await _authService.getLimitedUserProfile(uid);

      // Obtener el UID del admin para las queries de cuentas
      _adminUid = await _authService.getAdminUid() ?? '';

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _error = _mapAuthError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = 'Error inesperado: $e';
      notifyListeners();
      return false;
    }
  }

  // ── Limited Users management (Admin only) ──

  /// Registrar un usuario LIMITED (solo admin puede hacer esto).
  Future<bool> registerLimitedUser({
    required String email,
    required String password,
    required String nombre,
    required String telefono,
    required String username,
    required String adminPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final adminEmail = _user?.email ?? '';
      await _authService.registerLimitedUser(
        email: email,
        password: password,
        nombre: nombre,
        telefono: telefono,
        username: username,
        adminEmail: adminEmail,
        adminPassword: adminPassword,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _error = _mapAuthError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = 'Error al registrar usuario: $e';
      notifyListeners();
      return false;
    }
  }

  /// Obtiene la lista de usuarios LIMITED como Stream.
  Stream<List<LimitedUser>> getLimitedUsers() {
    return _authService.getLimitedUsers();
  }

  /// Obtiene la lista de usuarios LIMITED como Future (para dropdowns).
  Future<List<LimitedUser>> getLimitedUsersList() {
    return _authService.getLimitedUsersList();
  }

  /// Cargar perfil admin desde Firestore.
  Future<void> loadAdminProfile() async {
    if (_user == null) return;
    _adminProfile = await _authService.getAdminProfile(_user!.uid);
    notifyListeners();
  }

  /// Cargar perfil de usuario LIMITED desde Firestore.
  Future<void> loadLimitedUserProfile() async {
    if (_user == null) return;
    _limitedUserProfile = await _authService.getLimitedUserProfile(_user!.uid);
    notifyListeners();
  }

  /// Actualizar perfil admin.
  Future<bool> updateAdminProfile({
    required String nombre,
    required String email,
    required String telefono,
    String? newPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_user == null) throw Exception('No hay sesión activa');

      await _authService.updateAdminProfile(_user!.uid, {
        'nombre': nombre,
        'email': email,
        'telefono': telefono,
      });

      if (email != _user!.email) {
        await _user!.verifyBeforeUpdateEmail(email);
      }

      if (newPassword != null && newPassword.isNotEmpty) {
        await _user!.updatePassword(newPassword);
      }

      _adminProfile = {
        'nombre': nombre,
        'email': email,
        'telefono': telefono,
      };

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _error = _mapAuthError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = 'Error al actualizar perfil: $e';
      notifyListeners();
      return false;
    }
  }

  /// Cerrar sesión.
  Future<void> logout() async {
    await _authService.signOut();
    _currentRole = 'LIMITED';
    _adminProfile = null;
    _limitedUserProfile = null;
    _limitedUserUid = '';
  }

  /// Limpiar error.
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Mapea códigos de error de Firebase a mensajes en español.
  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No se encontró una cuenta con ese correo';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'invalid-email':
        return 'Correo electrónico inválido';
      case 'email-already-in-use':
        return 'Este correo ya está registrado';
      case 'weak-password':
        return 'La contraseña es muy débil (mínimo 6 caracteres)';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde';
      case 'invalid-credential':
        return 'Credenciales inválidas. Verifica tu correo y contraseña';
      default:
        return 'Error de autenticación: $code';
    }
  }
}
