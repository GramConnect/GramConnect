import 'package:material_ui/material_ui.dart';

import '../core/services/local_demo_storage.dart';
import '../core/services/mock_data_service.dart';
import 'app_scope.dart';
import 'routes.dart';
import 'theme/app_theme.dart';

class GramConnectApp extends StatefulWidget {
  final MockDataService? data;
  const GramConnectApp({super.key, this.data});

  @override
  State<GramConnectApp> createState() => _GramConnectAppState();
}

class _GramConnectAppState extends State<GramConnectApp>
    with WidgetsBindingObserver {
  late final MockDataService _data =
      widget.data ?? MockDataService(storage: const LocalDemoStorage());
  late Future<void> _load = _data.load();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _data.refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.data == null) _data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
    data: _data,
    child: FutureBuilder<void>(
      future: _load,
      builder: (context, snapshot) {
        final ready =
            snapshot.connectionState == ConnectionState.done &&
            !snapshot.hasError;
        return MaterialApp(
          key: ValueKey(ready),
          title: 'GramConnect',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          onGenerateRoute: ready ? AppRoutes.generate : null,
          home: ready
              ? null
              : Scaffold(
                  body: SafeArea(
                    child: Center(
                      child: snapshot.hasError
                          ? Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Could not open demo data on this device.',
                                    textAlign: TextAlign.center,
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      final retry = _data.load();
                                      setState(() {
                                        _load = retry;
                                      });
                                    },
                                    child: const Text('Try again'),
                                  ),
                                ],
                              ),
                            )
                          : const CircularProgressIndicator(
                              semanticsLabel: 'Opening GramConnect',
                            ),
                    ),
                  ),
                ),
        );
      },
    ),
  );
}
