import 'package:business_api/business_api.dart';
import 'package:flutter/foundation.dart';

import '../../data/models/reader_book.dart';
import '../../data/reader_exceptions.dart';
import '../../domain/reader_repository.dart';

/// 搜索页状态：关键词、历史记录与结果列表。
class ReaderSearchController extends ChangeNotifier {
  ReaderSearchController({
    required this.repository,
    required this.auth,
  }) {
    history = repository.readSearchHistory();
  }

  final ReaderRepository repository;
  final AuthService auth;

  List<String> history = const <String>[];
  List<ReaderSearchBook> results = const <ReaderSearchBook>[];
  bool loading = false;
  bool searched = false;
  String keyword = '';
  String? error;

  bool get isLoggedIn => auth.isLoggedIn;

  bool get hasHistory => history.isNotEmpty;

  Future<void> search(String value) async {
    final String trimmed = value.trim();
    keyword = trimmed;
    error = null;

    if (trimmed.isEmpty) {
      results = const <ReaderSearchBook>[];
      searched = false;
      notifyListeners();
      return;
    }

    final String? token = auth.userId;
    if (token == null) {
      searched = true;
      results = const <ReaderSearchBook>[];
      error = '请先登录后再搜索';
      notifyListeners();
      return;
    }

    loading = true;
    searched = true;
    notifyListeners();

    try {
      results = await repository.searchBooks(token: token, keyword: trimmed);
      history = repository.readSearchHistory();
    } on ReaderException catch (exception) {
      results = const <ReaderSearchBook>[];
      error = exception.message;
    } catch (exception) {
      results = const <ReaderSearchBook>[];
      error = '搜索失败：$exception';
    }

    loading = false;
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await repository.clearSearchHistory();
    history = const <String>[];
    notifyListeners();
  }

  /// 写入本地“打开过”记录，搜索页进入阅读器后书架即可看到。
  Future<void> openBook(ReaderSearchBook book) async {
    await repository.markOpened(ReaderShelfBook.fromSearch(book));
  }
}
