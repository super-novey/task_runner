import 'dart:async';
import 'package:flutter/material.dart';
import 'package:task_runner/task_runner.dart';

import 'api.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TaskRunner<Object> _runner;
  StreamSubscription<TaskResult<Object>>? _sub;

  List<String>? _products;
  List<String>? _news;
  List<String>? _categories;
  List<String>? _feeds;

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _runner = TaskRunner<Object>(concurrency: 4, stayAlive: false);
    _sub = _runner.stream.listen(
      (TaskResult<Object> res) {
        setState(() {
          switch (res.id) {
            case 'products':
              _products = List<String>.from(res.data as List<String>);
              break;
            case 'news':
              _news = List<String>.from(res.data as List<String>);
              break;
            case 'categories':
              _categories = List<String>.from(res.data as List<String>);
              break;
            case 'feeds':
              _feeds = List<String>.from(res.data as List<String>);
              break;
          }
        });
      },
      onError: (e, st) {
        setState(() => _error = e.toString());
      },
      onDone: () {
        setState(() => _loading = false);
      },
    );
    _refresh();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _refresh() {
    setState(() {
      _loading = true;
      _error = null;
      _products = null;
      _news = null;
      _categories = null;
      _feeds = null;
    });
    _runner.addAll(<Task<Object>>[
      Task<Object>(id: 'products', run: () async => await fetchProducts()),
      Task<Object>(id: 'news', run: () async => await fetchNews()),
      Task<Object>(id: 'categories', run: () async => await fetchCategories()),
      Task<Object>(id: 'feeds', run: () async => await fetchFeeds()),
    ]);
  }

  Widget _buildSection(String title, List<String>? items) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                if (items == null)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (items != null)
              ...items.map(
                (e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('• $e'),
                ),
              ),
            if (items != null && items.isEmpty) const Text('No items'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: ListView(
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          _buildSection('Products', _products),
          _buildSection('News', _news),
          _buildSection('Categories', _categories),
          _buildSection('Feeds', _feeds),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
