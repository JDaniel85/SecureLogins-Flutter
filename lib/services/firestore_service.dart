import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/account.dart';

/// Servicio de Firestore para operaciones CRUD de cuentas.
/// Cada usuario tiene su propia colección: users/{uid}/accounts/
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Referencia a la colección de cuentas de un usuario.
  CollectionReference _accountsRef(String uid) {
    return _db.collection('users').doc(uid).collection('accounts');
  }

  /// Obtiene un Stream de todas las cuentas del usuario (tiempo real).
  Stream<List<Account>> getAccounts(String uid) {
    if (uid.isEmpty) return Stream.value([]);
    return _accountsRef(uid)
        .orderBy('site_name')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                Account.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  /// Obtiene cuentas filtradas por categoría.
  Stream<List<Account>> getAccountsByCategory(String uid, String category) {
    if (uid.isEmpty) return Stream.value([]);
    return _accountsRef(uid)
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                Account.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  /// Obtiene cuentas asignadas a un usuario LIMITED específico.
  Stream<List<Account>> getAccountsForLimitedUser(
      String adminUid, String limitedUid) {
    if (adminUid.isEmpty || limitedUid.isEmpty) return Stream.value([]);
    return _accountsRef(adminUid)
        .where('assigned_to', isEqualTo: limitedUid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                Account.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  /// Agrega una nueva cuenta.
  Future<void> addAccount(String uid, Account account) {
    if (uid.isEmpty) throw ArgumentError('UID cannot be empty');
    return _accountsRef(uid).add(account.toMap());
  }

  /// Actualiza una cuenta existente.
  Future<void> updateAccount(String uid, Account account) {
    if (uid.isEmpty) throw ArgumentError('UID cannot be empty');
    return _accountsRef(uid).doc(account.id).update(account.toMap());
  }

  /// Elimina una cuenta por su ID de documento.
  Future<void> deleteAccount(String uid, String docId) {
    if (uid.isEmpty) throw ArgumentError('UID cannot be empty');
    return _accountsRef(uid).doc(docId).delete();
  }
}
