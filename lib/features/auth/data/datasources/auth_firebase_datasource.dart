import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthFirebaseDatasource {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance; 

  // 👇 SOLUCIÓN: Estandariza el RUT a formato con guión para que Firebase Auth y Firestore no se confundan
  String _normalizarRut(String rut) {
    String limpio = rut.replaceAll('.', '').replaceAll('-', '').trim().toUpperCase();
    if (limpio.length < 2) return limpio;
    String cuerpo = limpio.substring(0, limpio.length - 1);
    String dv = limpio.substring(limpio.length - 1);
    return '$cuerpo-$dv'; // Siempre devolverá "12345678-9"
  }

  String _rutToEmail(String rut) => '${_normalizarRut(rut)}@imprentafuentes.cl';

  Future<UserEntity> authenticate(String rut, String password) async {
    final rutEstandar = _normalizarRut(rut);
    final prefs = await SharedPreferences.getInstance();
    final attemptsKey = 'login_attempts_$rutEstandar';
    final lockoutKey = 'lockout_until_$rutEstandar';

    try {
      // 1. Verificación de Bloqueo Local
      final lockoutString = prefs.getString(lockoutKey);
      
      if (lockoutString != null) {
        final bloqueadoHasta = DateTime.parse(lockoutString);
        if (DateTime.now().isBefore(bloqueadoHasta)) {
          final diff = bloqueadoHasta.difference(DateTime.now()).inMinutes;
          throw Exception('Demasiados intentos fallidos. Sistema bloqueado por ${diff > 0 ? diff : 1} minutos.');
        } else {
          // El tiempo de bloqueo ya expiró, reiniciamos los intentos
          await prefs.remove(attemptsKey);
          await prefs.remove(lockoutKey);
        }
      }

      // 3. Autenticación en Firebase Auth (verifica correo estandarizado y contraseña)
      final credential = await _auth.signInWithEmailAndPassword(
        email: _rutToEmail(rutEstandar),
        password: password,
      );

      final user = credential.user!;

      // Si el login es exitoso, reseteamos los intentos a 0
      await prefs.remove(attemptsKey);
      await prefs.remove(lockoutKey);

      // 4. CONEXIÓN A FIRESTORE: Buscamos usando el RUT con formato "Cuerpo-DV"
      String role = 'Operario'; 
      bool activeStatus = true; // Por defecto asumimos activo si no existe el campo
      String nombreUsuario = 'Usuario';

      final userDoc = await _firestore.collection('usuarios').doc(rutEstandar).get();
      
      if (userDoc.exists && userDoc.data() != null) {
        final data = userDoc.data()!;
        
        // 👇 SOLUCIÓN: Validamos tanto 'rol' como 'cargo' por las inconsistencias de la BD
        role = data['rol'] ?? data['cargo'] ?? 'Operario';
        nombreUsuario = data['nombre'] ?? 'Usuario';
        
        // Extraemos el estado de activación si existe en Firestore (puede ser bool o String)
        if (data['isActive'] != null) {
          activeStatus = data['isActive'] is bool ? data['isActive'] : data['isActive'].toString().toLowerCase() == 'true';
        } else if (data['estado'] != null) {
          activeStatus = data['estado'].toString().toLowerCase() == 'activo';
        }
      }

      // 5. Retornamos la entidad con los datos reales e idénticos de Firestore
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
      // Evitar sobreescribir nuestro mensaje de bloqueo si ya se lanzó como Exception
      if (e.toString().contains('Demasiados intentos fallidos')) {
        rethrow;
      }
      throw Exception('Error al obtener los datos del usuario: $e');
    }
  }

  Future<void> register(String rut, String password, String role) async {
    try {
      final rutEstandar = _normalizarRut(rut);
      final credential = await _auth.createUserWithEmailAndPassword(
        email: _rutToEmail(rutEstandar),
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
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception('Error al enviar correo de recuperación: $e');
    }
  }

  String _mapFirebaseError(String code) => switch (code) {
        'user-not-found' => 'RUT no registrado en el sistema.',
        'wrong-password' => 'Contraseña incorrecta.',
        'invalid-credential' => 'Credenciales incorrectas.',
        'invalid-email' => 'El formato del RUT transformado no es válido.',
        'too-many-requests' => 'Demasiados intentos. Intenta más tarde.',
        'user-disabled' => 'Usuario deshabilitado.',
        _ => 'Error de autenticación. Intenta de nuevo.',
      };

  Future<UserEntity?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) return null;

    final email = user.email!;
    final rutEstandar = email.replaceAll('@imprentafuentes.cl', '');

    try {
      final userDoc = await _firestore.collection('usuarios').doc(rutEstandar).get();
      if (!userDoc.exists || userDoc.data() == null) return null;

      final data = userDoc.data()!;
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