import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthFirebaseDatasource {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance; 


  String _rutToEmail(String rut) => '$rut@imprentafuentes.cl';

  Future<UserEntity> authenticate(String rut, String password) async {
    try {
      // 3. Autenticación en Firebase Auth (verifica correo y contraseña)
      final credential = await _auth.signInWithEmailAndPassword(
        email: _rutToEmail(rut),
        password: password,
      );

      final user = credential.user!;

      // 4. CONEXIÓN A FIRESTORE: Buscamos el documento del usuario por su RUT
      String role = 'Operario'; // Rol por defecto si algo falla
      
      final userDoc = await _firestore.collection('usuarios').doc(rut).get();
      
      if (userDoc.exists && userDoc.data() != null) {
        // Extraemos el campo 'rol' exactamente como lo escribiste en la consola
        role = userDoc.data()!['rol'] ?? 'Operario';
      }

      // 5. Retornamos la entidad con el rol real de la base de datos
      return UserEntity(
        id: user.uid,
        rut: rut,
        password: '',
        role: role,
        isActive: true, // Aquí también podrías leer userDoc.data()!['isActive'] si es un bool
      );

    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseError(e.code));
    } catch (e) {
      // Atrapa cualquier otro error (como problemas de red con Firestore)
      throw Exception('Error al obtener los datos del usuario: $e');
    }
  }

  Future<void> register(String rut, String password, String role) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: _rutToEmail(rut),
        password: password,
      );
      await credential.user!.updateDisplayName(role);
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseError(e.code));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _mapFirebaseError(String code) => switch (code) {
        'user-not-found' => 'RUT no registrado en el sistema.',
        'wrong-password' => 'Contraseña incorrecta.',
        'invalid-credential' => 'Credenciales incorrectas.',
        'too-many-requests' => 'Demasiados intentos. Intenta más tarde.',
        'user-disabled' => 'Usuario deshabilitado.',
        _ => 'Error de autenticación. Intenta de nuevo.',
      };
}