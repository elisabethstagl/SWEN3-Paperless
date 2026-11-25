import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'pages/document_details/document_details_page.dart';
import 'pages/home/home_page.dart';
import 'services/notification_service.dart';

/// Equivalent to `app.ts` + `app.routes.ts`.
class PaperlessApp extends StatelessWidget {
  const PaperlessApp({super.key});

  static const String homeRoute = '/';
  static const String documentDetailsRoute = '/document-details';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Folium',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: context.read<NotificationService>().messengerKey,
      // Frontend uses Angular Material's rose palette as primary color
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE91E63)),
      ),
      initialRoute: homeRoute,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case documentDetailsRoute:
            final id = settings.arguments as String?;
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => DocumentDetailsPage(documentId: id),
            );
          case homeRoute:
          default: // '**' -> redirectTo ''
            return MaterialPageRoute(
              settings: const RouteSettings(name: homeRoute),
              builder: (_) => const HomePage(),
            );
        }
      },
    );
  }
}
