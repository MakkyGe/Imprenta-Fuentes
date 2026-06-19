// lib/features/auth/presentation/viewmodels/auth_listener.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'dart:async';

StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? listenToPermissionChanges(BuildContext context) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return null;

  
  return FirebaseFirestore.instance
      .collection('users_profiles')
      .doc(user.uid)
      .snapshots()
      .listen(
    (snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data();
        bool hasAccess = data?['has_production_access'] ?? true; 
        
        
        if (!hasAccess) {
          _forceLogout(context);
        }
      }
    },
    onError: (error) {
      
      debugPrint('Stream de permisos finalizado o con error: $error');
    },
  );
}

void _forceLogout(BuildContext context) async {
  await FirebaseAuth.instance.signOut();
  
  if (context.mounted) {
    
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tus permisos han sido actualizados. Sesión cerrada por seguridad.'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 5),
      ),
    );
  }
}