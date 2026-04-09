import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/limited_user.dart';

/// Servicio de autenticación con Firebase Auth.
/// Gestiona admin (ROOT) y usuarios LIMITED.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Usuario actual.
  User? get currentUser => _auth.currentUser;

  /// Stream del estado de autenticación.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Iniciar sesión con correo y contraseña.
  Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Registrar un nuevo usuario en Firebase Auth.
  Future<UserCredential> register(String email, String password) {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Cerrar sesión.
  Future<void> signOut() {
    return _auth.signOut();
  }

  // ── Admin (ROOT) management ──

  /// Verifica si ya existe al menos un admin registrado en Firestore.
  Future<bool> checkAdminExists() async {
    final snapshot = await _db.collection('admin_users').limit(1).get();
    return snapshot.docs.isNotEmpty;
  }

  /// Guarda el perfil del admin en Firestore.
  Future<void> saveAdminProfile({
    required String uid,
    required String nombre,
    required String email,
    required String telefono,
  }) async {
    await _db.collection('admin_users').doc(uid).set({
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  /// Verifica si el uid actual pertenece a un admin registrado.
  Future<bool> isAdmin(String uid) async {
    final doc = await _db.collection('admin_users').doc(uid).get();
    return doc.exists;
  }

  /// Obtiene el perfil del admin.
  Future<Map<String, dynamic>?> getAdminProfile(String uid) async {
    final doc = await _db.collection('admin_users').doc(uid).get();
    return doc.exists ? doc.data() : null;
  }

  /// Actualiza el perfil del admin en Firestore.
  Future<void> updateAdminProfile(String uid, Map<String, dynamic> data) {
    return _db.collection('admin_users').doc(uid).update(data);
  }

  /// Obtiene el UID del primer admin registrado.
  Future<String?> getAdminUid() async {
    final snapshot = await _db.collection('admin_users').limit(1).get();
    return snapshot.docs.isNotEmpty ? snapshot.docs.first.id : null;
  }

  // ── Limited Users management ──

  /// Registra un usuario LIMITED en Firebase Auth.
  /// Nota: Firebase Auth cambia el usuario actual al crear uno nuevo,
  /// así que guardamos y restauramos la sesión del admin.
  Future<String> registerLimitedUser({
    required String email,
    required String password,
    required String nombre,
    required String telefono,
    required String username,
    required String adminEmail,
    required String adminPassword,
  }) async {
    // Crear usuario en Firebase Auth
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    // Guardar perfil en Firestore
    await _db.collection('limited_users').doc(uid).set({
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'username': username,
      'role': 'LIMITED',
      'created_at': FieldValue.serverTimestamp(),
    });

    // Re-autenticar como admin (Firebase Auth cambió el usuario actual)
    await _auth.signInWithEmailAndPassword(
      email: adminEmail,
      password: adminPassword,
    );

    return uid;
  }

  /// Verifica si el uid actual pertenece a un usuario LIMITED.
  Future<bool> isLimitedUser(String uid) async {
    final doc = await _db.collection('limited_users').doc(uid).get();
    return doc.exists;
  }

  /// Obtiene el perfil de un usuario LIMITED.
  Future<Map<String, dynamic>?> getLimitedUserProfile(String uid) async {
    final doc = await _db.collection('limited_users').doc(uid).get();
    return doc.exists ? doc.data() : null;
  }

  /// Obtiene todos los usuarios LIMITED como Stream.
  Stream<List<LimitedUser>> getLimitedUsers() {
    return _db
        .collection('limited_users')
        .orderBy('nombre')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LimitedUser.fromMap(
                doc.data(), doc.id))
            .toList());
  }

  /// Obtiene todos los usuarios LIMITED como Future (para dropdowns).
  Future<List<LimitedUser>> getLimitedUsersList() async {
    final snapshot =
        await _db.collection('limited_users').orderBy('nombre').get();
    return snapshot.docs
        .map((doc) => LimitedUser.fromMap(doc.data(), doc.id))
        .toList();
  }
}
