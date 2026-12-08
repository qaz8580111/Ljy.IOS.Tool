import 'package:app_core/app_core.dart';
import 'package:business_api/business_api.dart';
import 'package:material_ui/material_ui.dart';

import 'data/attendance_api.dart';
import 'data/attendance_api_impl.dart';
import 'domain/attendance_repository.dart';
import 'presentation/attendance_page.dart';

/// 考勤模块：入口即查询页 `/attendance`，内部三个查询维度不单独占用路由。
class AttendanceModule extends AppModule {
  const AttendanceModule();

  @override
  ModuleManifest get manifest => const ModuleManifest(
        id: 'attendance',
        title: '考勤',
        icon: Icons.event_available_outlined,
        routePrefix: AppRoutes.attendance,
        description: '考勤记录、工作流记录与加班统计',
        order: 20,
      );

  @override
  Widget buildEntry(BuildContext context) => const AttendancePage();

  @override
  Future<void> registerServices(ServiceLocator locator) async {
    locator.registerSingleton<AttendanceApi>(AttendanceApiImpl());
    locator.registerLazySingleton<AttendanceRepository>(
      (ServiceLocator locator) =>
          AttendanceRepository(api: locator.locate<AttendanceApi>()),
    );
  }
}
