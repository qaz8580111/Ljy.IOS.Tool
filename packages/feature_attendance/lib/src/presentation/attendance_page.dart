import 'package:app_core/app_core.dart';
import 'package:app_ui/app_ui.dart';
import 'package:business_api/business_api.dart';
import 'package:material_ui/material_ui.dart';

import 'attend/attendance_attend_tab.dart';
import 'jb/attendance_jb_tab.dart';
import 'widgets/attendance_segmented_tabs.dart';
import 'workflow/attendance_workflow_tab.dart';

/// 考勤查询页：三个查询维度共用同一页面，切换时保留各自状态。
class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  static const List<String> _labels = <String>['考勤记录', '工作流记录', '加班统计'];

  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final AuthService auth = ServiceLocator.instance.locate<AuthService>();

    return AppPage(
      title: '考勤查询',
      child: StreamBuilder<String?>(
        stream: auth.changes,
        initialData: auth.userId,
        builder: (BuildContext context, AsyncSnapshot<String?> snapshot) {
          if (snapshot.data == null) {
            return StateView(
              title: '登录后查询考勤',
              message: '考勤数据需要账号鉴权。',
              actionLabel: '去登录',
              onAction: () =>
                  ServiceLocator.instance.locate<RouteService>().push(AppRoutes.login),
            );
          }
          return Column(
            children: <Widget>[
              AttendanceSegmentedTabs(
                labels: _labels,
                index: _tab,
                onChanged: (int value) => setState(() => _tab = value),
              ),
              Expanded(
                child: IndexedStack(
                  index: _tab,
                  children: const <Widget>[
                    AttendanceAttendTab(),
                    AttendanceWorkflowTab(),
                    AttendanceJbTab(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
