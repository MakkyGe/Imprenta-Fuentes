import 'package:imprenta_fuentes/features/auth/data/datasources/auth_firebase_datasource.dart';
import 'package:imprenta_fuentes/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:imprenta_fuentes/features/auth/domain/usecases/send_password_reset_usecase.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/data/datasources/user_firestore_datasource.dart';
import 'package:imprenta_fuentes/features/users/data/repositories/user_profile_repository_impl.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/admin_profile_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/users_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/profile_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/get_my_profile_usecase.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

// Trabajo imports
import 'package:imprenta_fuentes/features/work_orders/data/datasources/work_order_firestore_datasource.dart';
import 'package:imprenta_fuentes/features/work_orders/data/repositories/work_order_repository_impl.dart';
import 'package:imprenta_fuentes/features/work_orders/domain/usecases/update_work_order_status_usecase.dart';
import 'package:imprenta_fuentes/features/work_orders/presentation/viewmodels/work_orders_viewmodel.dart';
import 'package:imprenta_fuentes/features/work_orders/presentation/pages/work_orders_list_page.dart';

// Casos de Uso
import 'package:imprenta_fuentes/features/users/domain/usecases/create_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/edit_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/deactivate_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/delete_user_profile_usecase.dart';

// 👇 IMPORTACIÓN AGREGADA: Necesaria para el flujo de auditoría que piden tus UseCases
import 'package:imprenta_fuentes/features/users/data/datasources/audit_firestore_datasource.dart';

import 'package:imprenta_fuentes/features/auth/presentation/pages/auth_wrapper.dart';
import 'package:imprenta_fuentes/features/auth/presentation/pages/login_page.dart';
import 'package:imprenta_fuentes/features/auth/presentation/pages/home_page.dart';
import 'package:imprenta_fuentes/features/users/presentation/pages/gestion_usuarios_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:imprenta_fuentes/firebase_options.dart';

// Asistencia imports
import 'package:shared_preferences/shared_preferences.dart';
import 'package:imprenta_fuentes/core/network/network_info_impl.dart';
import 'package:imprenta_fuentes/features/attendance/data/datasources/attendance_local_datasource_impl.dart';
import 'package:imprenta_fuentes/features/attendance/data/datasources/attendance_remote_datasource.dart';
import 'package:imprenta_fuentes/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:imprenta_fuentes/features/attendance/domain/usecases/register_attendance_usecase.dart';
import 'package:imprenta_fuentes/features/attendance/presentation/viewmodels/attendance_viewmodel.dart';
import 'package:imprenta_fuentes/features/attendance/presentation/pages/attendance_page.dart';
import 'package:imprenta_fuentes/features/work_orders/domain/usecases/create_work_order_usecase.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Inicialización de SharedPreferences para persistencia local de asistencia
  final sharedPreferences = await SharedPreferences.getInstance();

  // 1. Inicializamos el origen de datos de auditoría requerido
  final auditDatasource = AuditFirestoreDatasource();

  // 2. Inicializamos el repositorio de perfiles
  final userRepository = UserProfileRepositoryImpl(
    datasource: UserFirestoreDatasource(),
  );

  // 3. Inicializamos dependencias de Asistencia
  final networkInfo = NetworkInfoImpl();
  final attendanceLocalDataSource = AttendanceLocalDataSourceImpl(
    sharedPreferences: sharedPreferences,
  );
  final attendanceRemoteDataSource = AttendanceRemoteDataSource();
  final attendanceRepository = AttendanceRepositoryImpl(
    remoteDataSource: attendanceRemoteDataSource,
    localDataSource: attendanceLocalDataSource,
    networkInfo: networkInfo,
  );
  final registerAttendanceUseCase = RegisterAttendanceUseCase(
    attendanceRepository,
  );

  // 4. Inicializamos dependencias de Órdenes de Trabajo
  final workOrderRepository = WorkOrderRepositoryImpl(
    datasource: WorkOrderFirestoreDatasource(),
  );
  final updateWorkOrderStatusUseCase = UpdateWorkOrderStatusUseCase(
    workOrderRepository: workOrderRepository,
    userRepository: userRepository,
  );
  final createWorkOrderUseCase = CreateWorkOrderUseCase(
    workOrderRepository: workOrderRepository,
    userRepository: userRepository,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LoginViewModel(
            authRepository: AuthRepositoryImpl(
              datasource: AuthFirebaseDatasource(),
            ),
            sendPasswordResetUseCase: SendPasswordResetUseCase(
              AuthRepositoryImpl(datasource: AuthFirebaseDatasource()),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminProfileViewModel(
            repository: userRepository,
            authDatasource: AuthFirebaseDatasource(),
          ),
        ),
        // 👇 CONFIGURACIÓN FIEL A TUS CONSTRUCTORES REALES
        ChangeNotifierProvider(
          create: (_) => UsersViewModel(
            repository: userRepository,
            createUseCase: CreateUserProfileUseCase(userRepository),
            deactivateUseCase: DeactivateUserProfileUseCase(userRepository),
            // Estos dos reciben tanto el repositorio como la auditoría:
            editUseCase: EditUserProfileUseCase(
              userRepository,
              auditDatasource,
            ),
            deleteUseCase: DeleteUserProfileUseCase(
              userRepository,
              auditDatasource,
            ),
          ),
        ),

        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(
            getMyProfileUseCase: GetMyProfileUseCase(
              UserProfileRepositoryImpl(datasource: UserFirestoreDatasource()),
            ),
          ),
        ),

        ChangeNotifierProvider(
          create: (_) => AttendanceViewModel(
            registerAttendanceUseCase: registerAttendanceUseCase,
            repository: attendanceRepository,
            networkInfo: networkInfo,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkOrdersViewModel(
            workOrderRepository: workOrderRepository,
            updateWorkOrderStatusUseCase: updateWorkOrderStatusUseCase,
            createWorkOrderUseCase: createWorkOrderUseCase,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Imprenta Fuentes App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A5276)),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthWrapper(),
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(role: 'Operario'),
        '/gestion_usuarios': (context) {
          final adminRut =
              (ModalRoute.of(context)?.settings.arguments as String?) ??
              '12345678-9';
          return GestionUsuariosPage(adminRut: adminRut);
        },
        '/attendance': (context) {
          final userRut =
              (ModalRoute.of(context)?.settings.arguments as String?) ??
              '12345678-9';
          return AttendancePage(userRut: userRut);
        },
        '/work_orders': (context) => const WorkOrdersListPage(),
      },
    );
  }
}
