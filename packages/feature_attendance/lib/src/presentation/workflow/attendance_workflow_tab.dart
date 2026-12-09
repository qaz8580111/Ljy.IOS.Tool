import 'package:app_core/app_core.dart';
import 'package:app_ui/app_ui.dart';
import 'package:business_api/business_api.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/attendance_models.dart';
import '../../domain/attendance_repository.dart';
import '../widgets/attendance_field_box.dart';
import 'attendance_workflow_controller.dart';

/// 工作流记录：类型 / 审批类型 / 审批用户 + 时间区间 → 文本结果。
class AttendanceWorkflowTab extends StatefulWidget {
  const AttendanceWorkflowTab({super.key});

  @override
  State<AttendanceWorkflowTab> createState() => _AttendanceWorkflowTabState();
}

class _AttendanceWorkflowTabState extends State<AttendanceWorkflowTab> {
  static const TextStyle _itemStyle =
      TextStyle(fontSize: 14, color: Color(0xFF1F2329));
  static const TextStyle _hintStyle =
      TextStyle(fontSize: 13, color: Color(0xFF9AA0A6));

  late final AttendanceWorkflowController _controller;

  @override
  void initState() {
    super.initState();
    final ServiceLocator locator = ServiceLocator.instance;
    _controller = AttendanceWorkflowController(
      repository: locator.locate<AttendanceRepository>(),
      auth: locator.locate<AuthService>(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final String message = await _controller.search();
    if (!mounted || message.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1600),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: _buildConditionCard(),
            ),
            Expanded(child: _buildBody()),
          ],
        );
      },
    );
  }

  Widget _buildConditionCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x0F000000)),
      ),
      child: Column(
        children: <Widget>[
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double width = (constraints.maxWidth - 8) / 2;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  SizedBox(
                    width: width,
                    child: AttendanceDropdownField<int>(
                      label: '类型',
                      value: _controller.typeIndex,
                      items: <DropdownMenuItem<int>>[
                        for (int i = 0;
                            i < AttendanceWorkflowController.typeLabels.length;
                            i++)
                          DropdownMenuItem<int>(
                            value: i,
                            child: Text(
                              AttendanceWorkflowController.typeLabels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _itemStyle,
                            ),
                          ),
                      ],
                      onChanged: (int? value) async {
                        if (value != null) {
                          await _controller.setTypeIndex(value);
                        }
                      },
                    ),
                  ),
                  if (_controller.needsCate)
                    SizedBox(
                      width: width,
                      child: AttendanceDropdownField<int>(
                        label: '审批',
                        value: _controller.cateIndex,
                        items: <DropdownMenuItem<int>>[
                          for (int i = 0;
                              i < AttendanceWorkflowController.cateLabels.length;
                              i++)
                            DropdownMenuItem<int>(
                              value: i,
                              child: Text(
                                AttendanceWorkflowController.cateLabels[i],
                                style: _itemStyle,
                              ),
                            ),
                        ],
                        onChanged: (int? value) {
                          if (value != null) _controller.setCateIndex(value);
                        },
                      ),
                    ),
                  if (_controller.needsUser)
                    SizedBox(width: width, child: _buildUserField()),
                  SizedBox(
                    width: width,
                    child: AttendanceDateField(
                      label: '开始',
                      value: _controller.startDate,
                      // 唯一限制：开始日期不能晚于结束日期。
                      lastDate: _controller.endDate,
                      onChanged: _controller.setStartDate,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: AttendanceDateField(
                      label: '结束',
                      value: _controller.endDate,
                      // 截止日期允许选择今天之后的日期。
                      firstDate: _controller.startDate,
                      lastDate: DateTime(DateTime.now().year + 5, 12, 31),
                      onChanged: _controller.setEndDate,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: _controller.loading ? null : _search,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _controller.loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      '查询',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserField() {
    if (_controller.usersLoading) {
      return const AttendanceFieldShell(
        enabled: false,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('用户加载中…', style: _hintStyle),
        ),
      );
    }
    if (_controller.users.isEmpty) {
      return AttendanceFieldShell(
        enabled: false,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            _controller.usersError ?? '暂无用户',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _hintStyle,
          ),
        ),
      );
    }
    return AttendanceDropdownField<String>(
      label: '用户',
      value: _controller.userId ?? '',
      items: <DropdownMenuItem<String>>[
        const DropdownMenuItem<String>(
          value: '',
          child: Text('请选择', style: _itemStyle),
        ),
        for (final WorkUser user in _controller.users)
          DropdownMenuItem<String>(
            value: user.appUserId,
            child: Text(
              user.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _itemStyle,
            ),
          ),
      ],
      onChanged: (String? id) {
        if (id == null || id.isEmpty) return;
        for (final WorkUser user in _controller.users) {
          if (user.appUserId == id) {
            _controller.selectUser(user);
            return;
          }
        }
      },
    );
  }

  Widget _buildBody() {
    if (_controller.loading && _controller.entries.isEmpty) {
      return const StateView.loading(message: '查询中…');
    }
    if (_controller.entries.isEmpty) {
      final String? error = _controller.error;
      if (error != null) {
        return StateView(
          type: AppStateType.error,
          title: '获取失败',
          message: error,
          actionLabel: '重试',
          onAction: _search,
        );
      }
      return const StateView(message: '暂无数据');
    }

    return Stack(
      children: <Widget>[
        ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          itemCount: _controller.entries.length,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(height: 10),
          itemBuilder: (BuildContext context, int index) {
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x0F000000)),
              ),
              child: Text(
                _controller.entries[index],
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.8,
                  color: Color(0xFF444444),
                ),
              ),
            );
          },
        ),
        if (_controller.loading)
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x33FFFFFF),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
