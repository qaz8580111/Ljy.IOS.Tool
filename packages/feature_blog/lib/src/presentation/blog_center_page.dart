import 'package:app_core/app_core.dart';
import 'package:app_ui/app_ui.dart';
import 'package:business_api/business_api.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models/blog_models.dart';

/// 博客中心：内容入口 + 分类管理入口（分类管理仅登录后可见）。
class BlogCenterPage extends StatelessWidget {
  const BlogCenterPage({super.key});

  static const List<_BlogEntry> _contentEntries = <_BlogEntry>[
    _BlogEntry(
      kind: BlogModuleKind.article,
      icon: Icons.article_outlined,
      title: '博文',
      subtitle: '技术沉淀与完整记录',
    ),
    _BlogEntry(
      kind: BlogModuleKind.fastNote,
      icon: Icons.edit_note,
      title: '随笔',
      subtitle: '灵感碎片与短记',
    ),
    _BlogEntry(
      kind: BlogModuleKind.diary,
      icon: Icons.today_outlined,
      title: '日志',
      subtitle: '按日记录的工作与生活',
    ),
  ];

  static const List<_BlogEntry> _typeEntries = <_BlogEntry>[
    _BlogEntry(
      kind: BlogModuleKind.noteType,
      icon: Icons.folder_outlined,
      title: '博文分类',
      subtitle: '管理博文所属分类',
    ),
    _BlogEntry(
      kind: BlogModuleKind.techType,
      icon: Icons.code,
      title: '技术类型',
      subtitle: '管理博文的技术标签',
    ),
    _BlogEntry(
      kind: BlogModuleKind.tagType,
      icon: Icons.sell_outlined,
      title: '标签',
      subtitle: '管理博文的自定义标签',
    ),
    _BlogEntry(
      kind: BlogModuleKind.fastNoteType,
      icon: Icons.label_outline,
      title: '随笔分类',
      subtitle: '管理随笔所属分类',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final AuthService auth = ServiceLocator.instance.locate<AuthService>();

    return AppPage(
      title: '个人博客',
      child: StreamBuilder<String?>(
        stream: auth.changes,
        initialData: auth.userId,
        builder: (BuildContext context, AsyncSnapshot<String?> snapshot) {
          final bool loggedIn = snapshot.data != null;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: <Widget>[
              const _SectionTitle('内容'),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(
                  children: <Widget>[
                    for (final _BlogEntry entry in _contentEntries)
                      ModuleTile(
                        icon: entry.icon,
                        title: entry.title,
                        subtitle: entry.subtitle,
                        onTap: () => _openList(entry.kind),
                      ),
                  ],
                ),
              ),
              if (loggedIn) ...<Widget>[
                const SizedBox(height: 22),
                const _SectionTitle('分类与标签'),
                AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Column(
                    children: <Widget>[
                      for (final _BlogEntry entry in _typeEntries)
                        ModuleTile(
                          icon: entry.icon,
                          title: entry.title,
                          subtitle: entry.subtitle,
                          accent: const Color(0xFF7C5CFF),
                          onTap: () => _openList(entry.kind),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _openList(BlogModuleKind kind) {
    ServiceLocator.instance
        .locate<RouteService>()
        .push(AppRoutes.blogList(kind.typeNo));
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF7A8088),
        ),
      ),
    );
  }
}

class _BlogEntry {
  const _BlogEntry({
    required this.kind,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final BlogModuleKind kind;
  final IconData icon;
  final String title;
  final String subtitle;
}
