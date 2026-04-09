/// Modelo de datos para un usuario LIMITED.
/// Almacenado en Firestore: limited_users/{uid}
class LimitedUser {
  final String uid;
  String nombre;
  String email;
  String telefono;
  String username;

  LimitedUser({
    this.uid = '',
    required this.nombre,
    required this.email,
    this.telefono = '',
    required this.username,
  });

  /// Label para mostrar en dropdowns: "NombreCompleto (username)"
  String get displayLabel => '$nombre ($username)';

  /// Convierte a Map para Firestore.
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'username': username,
      'role': 'LIMITED',
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  /// Crea un LimitedUser desde un Map de Firestore + uid.
  factory LimitedUser.fromMap(Map<String, dynamic> map, String uid) {
    return LimitedUser(
      uid: uid,
      nombre: map['nombre'] ?? '',
      email: map['email'] ?? '',
      telefono: map['telefono'] ?? '',
      username: map['username'] ?? '',
    );
  }
}
