import 'package:flutter/material.dart';
import '../models/account.dart';
import '../services/firestore_service.dart';

/// ViewModel para la gestión de cuentas.
/// Patrón MVVM: equivalente al AccountViewModel de Android.
class AccountViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  String? _categoriaFiltro;

  String? get categoriaFiltro => _categoriaFiltro;

  /// Obtiene el stream de cuentas del usuario (tiempo real desde Firestore).
  Stream<List<Account>> getAccounts(String uid) {
    if (_categoriaFiltro != null && _categoriaFiltro!.isNotEmpty) {
      return _firestoreService.getAccountsByCategory(uid, _categoriaFiltro!);
    }
    return _firestoreService.getAccounts(uid);
  }

  /// Establecer filtro por categoría.
  void filtrarPorCategoria(String? categoria) {
    _categoriaFiltro = categoria;
    notifyListeners();
  }

  /// Agregar una cuenta.
  Future<void> addAccount(String uid, Account account) async {
    await _firestoreService.addAccount(uid, account);
  }

  /// Actualizar una cuenta.
  Future<void> updateAccount(String uid, Account account) async {
    await _firestoreService.updateAccount(uid, account);
  }

  /// Eliminar una cuenta.
  Future<void> deleteAccount(String uid, String docId) async {
    await _firestoreService.deleteAccount(uid, docId);
  }
}
