import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/document_api_service.dart';
import 'services/document_search_service.dart';
import 'services/document_store.dart';
import 'services/note_api_service.dart';
import 'services/notification_service.dart';

/// Equivalent to `main.ts` + `app.config.ts`: wires up the "providers"
/// (Angular's `providedIn: 'root'` services) via the provider package.
void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<http.Client>(
          create: (_) => http.Client(),
          dispose: (_, client) => client.close(),
        ),
        Provider<NotificationService>(create: (_) => NotificationService()),
        Provider<DocumentApiService>(
          create: (ctx) => DocumentApiService(ctx.read<http.Client>()),
        ),
        Provider<NoteApiService>(
          create: (ctx) => NoteApiService(ctx.read<http.Client>()),
        ),
        Provider<DocumentSearchService>(
          create: (ctx) => DocumentSearchService(ctx.read<http.Client>()),
        ),
        ChangeNotifierProvider<DocumentStore>(
          create: (ctx) => DocumentStore(
            ctx.read<DocumentApiService>(),
            ctx.read<NotificationService>(),
          ),
        ),
      ],
      child: const PaperlessApp(),
    ),
  );
}
