import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthFirebaseDatasource {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance; 

  
  String _normalizarRut(String rut) {
    String limpio = rut.replaceAll('.', '').replaceAll('-', '').trim().toUpperCase();
    if (limpio.length < 2) return limpio;
    String cuerpo = limpio.substring(0, limpio.length - 1);
    String dv = limpio.substring(limpio.length - 1);
    return '$cuerpo-$dv'; 
  }

  String _rutToEmail(String rut) => '${_normalizarRut(rut)}@imprentafuentes.cl';

  Future<UserEntity> authenticate(String rut, String password) async {
    final rutEstandar = _normalizarRut(rut);
    final prefs = await SharedPreferences.getInstance();
    final attemptsKey = 'login_attempts_${_rutToEmail(rut)}';
    final lockoutKey = 'lockout_until_${_rutToEmail(rut)}';

    try {
      
      final lockoutString = prefs.getString(lockoutKey);
      
      if (lockoutString != null) {
        final bloqueadoHasta = DateTime.parse(lockoutString);
        if (DateTime.now().isBefore(bloqueadoHasta)) {
          final diff = bloqueadoHasta.difference(DateTime.now()).inMinutes;
          throw Exception('Demasiados intentos fallidos. Sistema bloqueado por ${diff > 0 ? diff : 1} minutos.');
        } else {
          
          await prefs.remove(attemptsKey);
          await prefs.remove(lockoutKey);
        }
      }

      
      final credential = await _auth.signInWithEmailAndPassword(
        email: _rutToEmail(rut),
        password: password,
      );

      final user = credential.user!;

      
      await prefs.remove(attemptsKey);
      await prefs.remove(lockoutKey);

      
      String role = 'Operario'; 
      bool activeStatus = true; 
      String nombreUsuario = 'Usuario';
      String rutEstandar = '';

      final usersQuery = await _firestore
          .collection('usuarios')
          .where('correo', isEqualTo: _rutToEmail(rut))
          .limit(1)
          .get();
      
      if (usersQuery.docs.isNotEmpty) {
        final userDoc = usersQuery.docs.first;
        final data = userDoc.data();
        
        
        role = data['rol'] ?? data['cargo'] ?? 'Operario';
        nombreUsuario = data['nombre'] ?? 'Usuario';
        
        
        if (data['isActive'] != null) {
          activeStatus = data['isActive'] is bool ? data['isActive'] : data['isActive'].toString().toLowerCase() == 'true';
        } else if (data['estado'] != null) {
          activeStatus = data['estado'].toString().toLowerCase() == 'activo';
        }
      }

      
      return UserEntity(
        id: user.uid,
        rut: rutEstandar,
        nombre: nombreUsuario,
        password: '',
        role: role,
        isActive: activeStatus, 
      );

    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential' || e.code == 'user-not-found') {
         int currentAttempts = prefs.getInt(attemptsKey) ?? 0;
         currentAttempts++;
         
         if (currentAttempts >= 5) {
            final bloqueadoHasta = DateTime.now().add(const Duration(minutes: 15));
            await prefs.setInt(attemptsKey, currentAttempts);
            await prefs.setString(lockoutKey, bloqueadoHasta.toIso8601String());
            throw Exception('Demasiados intentos fallidos. Sistema bloqueado por 15 minutos.');
         } else {
            await prefs.setInt(attemptsKey, currentAttempts);
         }
      }
      throw Exception(_mapFirebaseError(e.code));
    } catch (e) {
      
      if (e.toString().contains('Demasiados intentos fallidos')) {
        rethrow;
      }
      throw Exception('Error al obtener los datos del usuario: $e');
    }
  }

  Future<void> register(String email, String password, String role) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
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

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception('Error al enviar correo de recuperación: $e');
    }
  }

  String _mapFirebaseError(String code) => switch (code) {
        'user-not-found' => 'Usuario no registrado en el sistema.',
        'wrong-password' => 'Contraseña incorrecta.',
        'invalid-credential' => 'Credenciales incorrectas.',
        'invalid-email' => 'El formato del correo electrónico no es válido.',
        'too-many-requests' => 'Demasiados intentos. Intenta más tarde.',
        'user-disabled' => 'Usuario deshabilitado.',
        _ => 'Error de autenticación. Intenta de nuevo.',
      };

  Future<UserEntity?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) return null;

    final email = user.email!;

    try {
      final usersQuery = await _firestore
          .collection('usuarios')
          .where('correo', isEqualTo: email)
          .limit(1)
          .get();

      if (usersQuery.docs.isEmpty) return null;

      final userDoc = usersQuery.docs.first;
      final data = userDoc.data();
      
      final rutEstandar = userDoc.id;
      final role = data['rol'] ?? data['cargo'] ?? 'Operario';
      final nombreUsuario = data['nombre'] ?? 'Usuario';
      
      bool activeStatus = true;
      if (data['isActive'] != null) {
        activeStatus = data['isActive'] is bool ? data['isActive'] : data['isActive'].toString().toLowerCase() == 'true';
      } else if (data['estado'] != null) {
        activeStatus = data['estado'].toString().toLowerCase() == 'activo';
      }

      if (!activeStatus) return null;

      return UserEntity(
        id: user.uid,
        rut: rutEstandar,
        nombre: nombreUsuario,
        password: '',
        role: role,
        isActive: activeStatus,
      );
    } catch (e) {
      return null;
    }
  }
}