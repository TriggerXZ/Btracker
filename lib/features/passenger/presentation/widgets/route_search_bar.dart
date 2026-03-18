import 'package:flutter/material.dart';

class RouteSearchBar extends StatefulWidget {
  final Function(String) onSearch;
  final List<String> recentSearches;
  final Function(String)? onSelected;

  const RouteSearchBar({
    super.key,
    required this.onSearch,
    this.recentSearches = const [],
    this.onSelected,
  });

  @override
  State<RouteSearchBar> createState() => _RouteSearchBarState();
}

class _RouteSearchBarState extends State<RouteSearchBar> {
  final TextEditingController _controller = TextEditingController();
  bool _showSuggestions = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            controller: _controller,
            onChanged: (value) {
              setState(() {
                _showSuggestions = value.isNotEmpty;
              });
              widget.onSearch(value);
            },
            onTap: () {
              setState(() {
                _showSuggestions = _controller.text.isNotEmpty || widget.recentSearches.isNotEmpty;
              });
            },
            decoration: InputDecoration(
              hintText: 'Buscar ruta o número...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        widget.onSearch('');
                        setState(() {
                          _showSuggestions = false;
                        });
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
        if (_showSuggestions && widget.recentSearches.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 8),
                  child: Text(
                    'Búsquedas recientes',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.recentSearches.map((search) {
                    return ActionChip(
                      label: Text(search),
                      onPressed: () {
                        _controller.text = search;
                        widget.onSelected?.call(search);
                        setState(() {
                          _showSuggestions = false;
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
