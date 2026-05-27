import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/analysis_provider.dart';
import 'state/community_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AnalysisProvider()..init()),
        ChangeNotifierProvider(create: (_) => CommunityProvider()..init()),
      ],
      child: const SagiCheckApp(),
    ),
  );
}
