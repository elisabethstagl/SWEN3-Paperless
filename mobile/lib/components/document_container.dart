import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/document_search_service.dart';
import '../services/document_store.dart';
import 'document_card.dart';

/// Equivalent to the frontend's `DocumentContainer`: shows all documents,
/// or – if [query] is set – only those returned by Elasticsearch.
class DocumentContainer extends StatefulWidget {
  final String query;

  const DocumentContainer({super.key, required this.query});

  @override
  State<DocumentContainer> createState() => _DocumentContainerState();
}

class _DocumentContainerState extends State<DocumentContainer> {
  bool _isSearching = false;
  bool _searchError = false;
  Set<String>? _matchingIds; // null = no active search

  /// Incremented per search; stale responses are ignored (like `switchMap`).
  int _searchToken = 0;

  @override
  void initState() {
    super.initState();
    _runSearch(widget.query);
  }

  @override
  void didUpdateWidget(covariant DocumentContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      _runSearch(widget.query);
    }
  }

  Future<void> _runSearch(String query) async {
    final token = ++_searchToken;

    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchError = false;
        _matchingIds = null;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchError = false;
    });

    try {
      final results = await context.read<DocumentSearchService>().search(query);
      if (!mounted || token != _searchToken) return;
      setState(() {
        _matchingIds = results.map((r) => r.id).toSet();
        _isSearching = false;
      });
    } catch (error) {
      debugPrint('Elasticsearch search failed: $error');
      if (!mounted || token != _searchToken) return;
      setState(() {
        _matchingIds = null;
        _searchError = true;
        _isSearching = false;
      });
    }
  }

  Future<void> _refresh() async {
    await context.read<DocumentStore>().loadDocuments();
    await _runSearch(widget.query);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<DocumentStore>();

    Widget message(String text) => ListView(
          // ListView so pull-to-refresh also works on empty states
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(child: Text(text, textAlign: TextAlign.center)),
            ),
          ],
        );

    Widget content;
    if (store.isLoading && store.documents.isEmpty) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_isSearching) {
      content = message('Searching...');
    } else if (_searchError) {
      content = message('Search is currently unavailable.');
    } else if (store.loadError && store.documents.isEmpty) {
      content = message('Could not load documents.\nPull down to retry.');
    } else {
      final ids = _matchingIds;
      final visible = ids == null
          ? store.documents
          : store.documents.where((d) => ids.contains(d.id)).toList();

      content = visible.isEmpty
          ? message(ids == null ? 'No documents yet.' : 'No matching documents found.')
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
              itemCount: visible.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final doc = visible[index];
                return DocumentCard(
                  key: ValueKey(doc.id),
                  document: doc,
                  onDelete: store.delete,
                );
              },
            );
    }

    return RefreshIndicator(onRefresh: _refresh, child: content);
  }
}
