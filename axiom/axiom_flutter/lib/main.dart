import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/axiom_app.dart';
import 'client.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
  await initializeClient();
  runApp(
    ProviderScope(
      overrides: [
        inspectionClientProvider.overrideWithValue(client),
        deviceInputsProvider.overrideWithValue(true),
      ],
      child: const AxiomApp(),
    ),
  );
}
