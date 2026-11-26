import 'package:flutter/widgets.dart';

import '../core/services/mock_data_service.dart';

class AppScope extends InheritedNotifier<MockDataService> {
  const AppScope({
    super.key,
    required MockDataService data,
    required super.child,
  }) : super(notifier: data);

  static MockDataService of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
