import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/entry.dart';
import '../utils/storage.dart';
import '../widgets/entry_card.dart';
import 'create_entry_screen.dart';
import 'entry_detail_screen.dart';
import 'settings_screen.dart';

enum SortMode { newest, oldest, alphabetical }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _historyKey = 'search_history';

  final TextEditingController _searchController = TextEditingController();
  List<Entry> _entries = [];
  List<String> _history = [];
  String _searchQuery = '';
  SortMode _sortMode = SortMode.newest;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFromStorage();
    _loadHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFromStorage() async {
    final saved = await loadEntries();
    if (!mounted) return;
    setState(() {
      _entries = saved;
      _loading = false;
    });
  }

  // ---------- Search history ----------

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _history = prefs.getStringList(_historyKey) ?? []);
  }

  Future<void> _addToHistory(String term) async {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return;

    final updated = List<String>.from(_history)
      ..removeWhere((h) => h.toLowerCase() == trimmed.toLowerCase())
      ..insert(0, trimmed);
    final limited = updated.take(5).toList(); // keep the last 5 only

    setState(() => _history = limited);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_historyKey, limited);
  }

  Future<void> _clearHistory() async {
    setState(() => _history = []);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }

  void _applySearch(String value) {
    _searchController.text = value;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: value.length),
    );
    setState(() => _searchQuery = value);
  }

  // ---------- Filtering and sorting ----------

  // Entries matching the current search query, in the chosen order
  List<Entry> get _filteredEntries {
    final query = _searchQuery.toLowerCase();

    final result = _entries.where((entry) {
      if (query.isEmpty) return true;
      return entry.title.toLowerCase().contains(query) ||
          entry.text.toLowerCase().contains(query) ||
          entry.tags.any((tag) => tag.toLowerCase().contains(query));
    }).toList();

    switch (_sortMode) {
      case SortMode.newest:
        result.sort((a, b) => b.date.compareTo(a.date));
        break;
      case SortMode.oldest:
        result.sort((a, b) => a.date.compareTo(b.date));
        break;
      case SortMode.alphabetical:
        result.sort(
              (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
    }
    return result;
  }

  void _openSortSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        Widget option(SortMode mode, String label, IconData icon) {
          return ListTile(
            leading: Icon(icon),
            title: Text(label),
            trailing: _sortMode == mode ? const Icon(Icons.check) : null,
            onTap: () {
              setState(() => _sortMode = mode);
              Navigator.pop(ctx);
            },
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              option(SortMode.newest, 'Newest first', Icons.arrow_downward),
              option(SortMode.oldest, 'Oldest first', Icons.arrow_upward),
              option(SortMode.alphabetical, 'Alphabetical', Icons.sort_by_alpha),
            ],
          ),
        );
      },
    );
  }

  // ---------- Navigation ----------

  Future<void> _openCreateScreen() async {
    final newEntry = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (_) => const CreateEntryScreen()),
    );
    if (newEntry != null) {
      setState(() {
        _entries.insert(0, newEntry);
        _entries.sort((a, b) => b.date.compareTo(a.date)); // newest first
      });
      saveEntries(_entries);
    }
  }

  // Opens the detail screen; if the entry was edited there, replace it in the list
  Future<void> _openDetailScreen(Entry entry) async {
    final edited = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (_) => EntryDetailScreen(entry: entry)),
    );
    if (edited != null) {
      setState(() {
        final index = _entries.indexWhere((e) => e.id == edited.id);
        if (index != -1) {
          _entries[index] = edited;
        }
      });
      saveEntries(_entries);
    }
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  // ---------- UI ----------

  Widget _buildHistory() {
    // Only show suggestions while the search field is empty
    if (_searchQuery.isNotEmpty || _history.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 0,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final term in _history)
            ActionChip(
              avatar: const Icon(Icons.history, size: 16),
              label: Text(term),
              onPressed: () => _applySearch(term),
            ),
          TextButton(
            onPressed: _clearHistory,
            child: const Text('Clear history'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeed() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final entries = _filteredEntries;

    // No entries at all
    if (_entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_stories_outlined,
                  size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'Your story starts here.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              const Text(
                'Write down a moment you never want to forget.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _openCreateScreen,
                icon: const Icon(Icons.add),
                label: const Text('Create memory'),
              ),
            ],
          ),
        ),
      );
    }

    // Search returned nothing
    if (entries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No results.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              SizedBox(height: 8),
              Text(
                'Try a different search term.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return Dismissible(
          key: ValueKey(entry.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (direction) async {
            return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Delete entry?'),
                content: const Text('This cannot be undone.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ) ??
                false;
          },
          onDismissed: (direction) {
            // Remove from the original list, not the filtered one
            setState(() => _entries.removeWhere((e) => e.id == entry.id));
            saveEntries(_entries);
          },
          child: GestureDetector(
            onTap: () => _openDetailScreen(entry),
            child: EntryCard(entry: entry, highlight: _searchQuery),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _entries.isEmpty
              ? 'Memory Cards'
              : 'Memory Cards (${_entries.length})',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            onPressed: _openSortSheet,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
            onPressed: () {
              showAboutDialog(
                context: context,
                applicationName: 'Memory Cards',
                applicationVersion: '1.0.0',
                children: const [
                  Text('A little journal for the moments you want to keep.'),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: _openSettings,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search memories...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                // Clear button, only visible while there is text
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear',
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                ),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
              // Pressing enter on the keyboard saves the term to history
              onSubmitted: _addToHistory,
            ),
          ),
          _buildHistory(),
          Expanded(child: _buildFeed()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateScreen,
        tooltip: 'Add new memory',
        child: const Icon(Icons.add),
      ),
    );
  }
}