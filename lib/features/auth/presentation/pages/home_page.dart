import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/features/users/data/datasource/user_profile_mock_datasource.dart';
import 'package:imprenta_fuentes/features/users/data/dtos/user_profile_dto.dart';
import 'package:imprenta_fuentes/features/security/presentation/pages/permissions_page.dart';
import 'package:provider/provider.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/login_viewmodel.dart';

class HomePage extends StatelessWidget {
  final String role;

  const HomePage({
    super.key,
    required this.role,
  });

 @override
  Widget build(BuildContext context) {
    // 1. Llamamos a nuestro Provider para obtener al usuario REAL de Firebase
    final loginViewModel = Provider.of<LoginViewModel>(context);
    final userSession = loginViewModel.currentUser;

    // 2. Asignamos las variables dinámicas
    final String adminRut = userSession?.rut ?? 'Sin RUT';
    final bool isAdministrator = userSession?.role == 'Administrador';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Panel de Control',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: const Color(0xFF1A5276),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(6),
                ),
                // ¡Aquí mostrará tu RUT de Firebase!
                child: Text(
                  'RUT: $adminRut',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // 3. ¡Adiós FutureBuilder y MockDatasource! Pasamos directo al diseño
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // ¡Aquí mostrará tu nombre real!
            Text(
              '¡Bienvenido, ${userSession?.role ?? "Usuario"}!',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            // ¡Aquí mostrará tu rol real!
            Text(
              'Rol asignado: ${userSession?.role ?? "Sin Rol"}',
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 30),

            if (isAdministrator) ...[
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.people_alt_rounded,
                    color: Color(0xFF1A5276),
                    size: 32,
                  ),
                  title: const Text(
                    'Gestión de Usuarios',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text(
                    'Administrar, editar y dar de baja perfiles de operarios.',
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                  ),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/gestion_usuarios',
                      arguments: adminRut,
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PermissionsPage(), // Asumo que tienes esta vista
                    ),
                  );
                },
                icon: const Icon(
                  Icons.shield_outlined,
                ),
                label: const Text(
                  'Seguridad y Permisos',
                ),
              ),
            ] else ...[
              Card(
                color: Colors.amber.shade50,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: Colors.amber.shade200,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        color: Colors.amber,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Módulos de gestión restringidos. Tu nivel de acceso actual no te permite auditar ni modificar cuentas de usuarios.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const Spacer(),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacementNamed(
                  context,
                  '/login',
                );
              },
              icon: const Icon(
                Icons.logout_rounded,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              label: const Text(
                'Cerrar Sesión Activa',
              ),
            ),
          ],
        ),
      ),
    );
  }
}