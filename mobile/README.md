# Folium Mobile (Flutter prototype)

A mobile client for the Paperless backend. It works like the Angular frontend:
document list with full-text search, PDF upload, delete, detail view with PDF
preview, metadata editing, in-document search and notes.

## Setup

Only `lib/`, `test/`, `pubspec.yaml` and the Android manifest are checked in.
Generate the remaining platform files once. Existing files are **not** overwritten:

```bash
cd mobile
flutter create . --platforms android,ios --project-name paperless_mobile --org at.fhtw
flutter pub get
```

## Run

Start the backend (`docker compose up` in the repo root, backend on port `8081`).

```bash
# Android emulator (10.0.2.2 = host machine, the default)
flutter run

# Real device on the same Wi-Fi: use your PC's LAN IP
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8081

# Through nginx instead of hitting the backend directly
flutter run --dart-define=API_BASE_URL=http://10.0.2.2
```

**iOS:** plain `http` needs an App Transport Security exception. Add
`NSAppTransportSecurity` → `NSAllowsArbitraryLoads = true` to `ios/Runner/Info.plist`
(prototype only). On Android, `usesCleartextTraffic` is already set in the manifest.

## Structure (mapped to `frontend/src/app`)

| Angular (`frontend/src/app`)                  | Flutter (`mobile/lib`)                              |
|-----------------------------------------------|-----------------------------------------------------|
| `app.config.ts` (providers)                   | `main.dart` (`MultiProvider`)                       |
| `app.ts`, `app.routes.ts`                     | `app.dart` (`MaterialApp`, `onGenerateRoute`)       |
| `models/paperless-document.ts`, `paperless-note.ts` | `models/paperless_document.dart`, `paperless_note.dart` |
| `services/document-api-service.ts`            | `services/document_api_service.dart`                |
| `services/note-api-service.ts`                | `services/note_api_service.dart`                    |
| `services/document-search-service.ts`         | `services/document_search_service.dart`             |
| `services/document-store.ts` (signals)        | `services/document_store.dart` (`ChangeNotifier`)   |
| `services/notification-service.ts` (SnackBar) | `services/notification_service.dart` (SnackBar)     |
| `HttpErrorResponse`                           | `services/api_exception.dart`                       |
| `pages/home`                                  | `pages/home/home_page.dart`                         |
| `pages/document-details`                      | `pages/document_details/document_details_page.dart` |
| `components/*`                                | `components/*.dart` (same names)                    |
| `<iframe>` PDF preview                        | `components/pdf_preview.dart` (pdfx)                |

Differences from the web frontend:
- The search query lives in widget state rather than in the URL (`?q=`).
- On the detail page, the two-column layout is split into the tabs Preview / Details / Notes.
- "Download" opens the system share sheet (save, open in another app, send).
- Drag & drop upload is replaced by the file picker (FAB).

## Tests

```bash
flutter test
```
