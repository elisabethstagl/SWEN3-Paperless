import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Equivalent to the frontend's `Header` component: app title plus a
/// debounced (300 ms) search field.
///
/// Instead of syncing the query into the URL (`?q=`), the query is passed
/// to the parent via [onSearch].
class Header extends StatefulWidget implements PreferredSizeWidget {
  final String placeholder;
  final ValueChanged<String> onSearch;
  final String? title;
  final List<Widget> actions;

  const Header({
    super.key,
    required this.placeholder,
    required this.onSearch,
    this.title,
    this.actions = const [],
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 72);

  @override
  State<Header> createState() => _HeaderState();
}

class _HeaderState extends State<Header> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _lastQuery = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(value));
  }

  void _search(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query == _lastQuery) return;
    _lastQuery = query;
    widget.onSearch(query);
  }

  void _clear() {
    _controller.clear();
    _search('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      title: widget.title != null
          ? Text(widget.title!, overflow: TextOverflow.ellipsis)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Folium',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                Text('A home for all your documents',
                    style: theme.textTheme.bodySmall),
              ],
            ),
      actions: widget.actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(72),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: widget.placeholder,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear search',
                        onPressed: _clear,
                      ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28)),
                isDense: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
