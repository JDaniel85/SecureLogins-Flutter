/// Modelo de datos para una cuenta de acceso.
/// Equivalente al data class Account de Android/Room.
class Account {
  final String id;
  String nombreSitio;
  String correo;
  String contrasena;
  String fechaRegistro;
  String nombreUsuario;
  String telefono;
  String preguntaSecreta;
  String pistaContrasena;
  String correoAlterno;
  bool accesoExterno;
  String notas;
  String categoria;
  String uso;
  String url;
  String assignedTo;

  Account({
    this.id = '',
    required this.nombreSitio,
    required this.correo,
    required this.contrasena,
    this.fechaRegistro = '',
    this.nombreUsuario = '',
    this.telefono = '',
    this.preguntaSecreta = '',
    this.pistaContrasena = '',
    this.correoAlterno = '',
    this.accesoExterno = false,
    this.notas = '',
    this.categoria = '',
    this.uso = '',
    this.url = '',
    this.assignedTo = '',
  });

  /// Convierte el objeto a un Map para Firestore.
  Map<String, dynamic> toMap() {
    return {
      'site_name': nombreSitio,
      'email': correo,
      'password': contrasena,
      'registration_date': fechaRegistro,
      'username': nombreUsuario,
      'phone': telefono,
      'secret_question': preguntaSecreta,
      'password_hint': pistaContrasena,
      'alternate_email': correoAlterno,
      'external_access': accesoExterno,
      'notes': notas,
      'category': categoria,
      'usage_type': uso,
      'url': url,
      'assigned_to': assignedTo,
    };
  }

  /// Crea un Account desde un Map de Firestore + ID del documento.
  factory Account.fromMap(Map<String, dynamic> map, String docId) {
    return Account(
      id: docId,
      nombreSitio: map['site_name'] ?? '',
      correo: map['email'] ?? '',
      contrasena: map['password'] ?? '',
      fechaRegistro: map['registration_date'] ?? '',
      nombreUsuario: map['username'] ?? '',
      telefono: map['phone'] ?? '',
      preguntaSecreta: map['secret_question'] ?? '',
      pistaContrasena: map['password_hint'] ?? '',
      correoAlterno: map['alternate_email'] ?? '',
      accesoExterno: map['external_access'] ?? false,
      notas: map['notes'] ?? '',
      categoria: map['category'] ?? '',
      uso: map['usage_type'] ?? '',
      url: map['url'] ?? '',
      assignedTo: map['assigned_to'] ?? '',
    );
  }

  /// Retorna el tipo de acceso (equivalente a getTipoAcceso() en Android).
  String getTipoAcceso() {
    final tipos = <String>[];
    if (correo.isNotEmpty) tipos.add('Correo');
    if (nombreUsuario.isNotEmpty) tipos.add('Usuario');
    if (accesoExterno) tipos.add('Externo');
    return tipos.isNotEmpty ? tipos.join(', ') : 'Sin acceso definido';
  }
}
