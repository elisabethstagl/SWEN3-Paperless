import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/document_search_service.dart';

class TextPart {
  final String text;
  final bool highlighted;

  const TextPart(this.text, this.highlighted);
}

/// Splits an Elasticsearch snippet with `[[HIT]]...[[/HIT]]` markers into
/// plain and highlighted parts (same logic as the frontend).
List<TextPart> splitHighlight(String snippet) {
  final result = <TextPart>[];
  var highlighted = false;
  final pattern = RegExp(r'\[\[HIT\]\]|\[\[/HIT\]\]');
  var last = 0;

  for (final match in pattern.allMatches(snippet)) {
    if (match.start > last) {
      result.add(TextPart(snippet.substring(last, match.start), highlighted));
    }
    highlighted = match.group(0) == '[[HIT]]';
    last = match.end;
  }
  if (last < snippet.length) {
    result.add(TextPart(snippet.substring(last), highlighted));
  }
  return result;
}

/// Equivalent to the frontend's `DocumentSearchResults` component:
/// full-text search inside a single document.
class DocumentSearchResults extends StatefulWidget {
  final String documentId;
  final String query;

  const DocumentSearchResults({
    super.key,
    required this.documentId,
    required this.query,
  });

  @override
  State<DocumentSearchResults> createState() => _DocumentSearchResultsState();
}

class _DocumentSearchResultsState extends State<DocumentSearchResults> {
  bool _loading = false;
  bool _error = false;
  List<String> _snippets = [];
  int _searchToken = 0;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void didUpdateWidget(covariant DocumentSearchResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query ||
        oldWidget.documentId != widget.documentId) {
      _search();
    }
  }

  Future<void> _search() async {
    final token = ++_searchToken;
    final query = widget.query;

    if (query.isEmpty) {
      setState(() {
        _loading = false;
        _error = false;
        _snippets = [];
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = false;
      _snippets = [];
    });

    try {
      final result = await context
          .read<DocumentSearchService>()
          .searchInDocument(widget.documentId, query);
      if (!mounted || token != _searchToken) return;
      setState(() {
        _snippets = result.snippets;
        _loading = false;
      });
    } catch (error) {
      debugPrint('Document search failed: $error');
      if (!mounted || token != _searchToken) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.query.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final highlightStyle = TextStyle(
      backgroundColor: theme.colorScheme.tertiaryContainer,
      color: theme.colorScheme.onTertiaryContainer,
      fontWeight: FontWeight.bold,
    );

    final List<Widget> body;
    if (_loading) {
      body = [const Text('Searching...')];
    } else if (_error) {
      body = [const Text('Search is currently unavailable.')];
    } else if (_snippets.isEmpty) {
      body = [const Text('No matches found in this document.')];
    } else {
      body = [
        Text(
          '${_snippets.length} ${_snippets.length == 1 ? 'match found' : 'matches found'}',
          style: theme.textTheme.labelMedium,
        ),
        for (final snippet in _snippets)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text.rich(TextSpan(
                children: [
                  for (final part in splitHighlight(snippet))
                    TextSpan(
                      text: part.text,
                      style: part.highlighted ? highlightStyle : null,
                    ),
                ],
              )),
            ),
          ),
      ];
    }

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Search results', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...body,
          ],
        ),
      ),
    );
  }
}
