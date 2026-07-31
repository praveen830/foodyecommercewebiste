import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) {
    state = index;
  }
}

final dashboardTabProvider = NotifierProvider<DashboardTabNotifier, int>(() => DashboardTabNotifier());

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(() => SearchQueryNotifier());
