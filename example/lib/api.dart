import 'dart:async';

Future<List<String>> fetchProducts() async {
  await Future.delayed(const Duration(milliseconds: 7000));
  return List<String>.generate(5, (i) => 'Product ${i + 1}');
}

Future<List<String>> fetchNews() async {
  await Future.delayed(const Duration(milliseconds: 4000));
  return <String>[
    'Breaking: TaskRunner released',
    'Guide: Parallelize your async work',
    'Tips: Streams and errors',
  ];
}

Future<List<String>> fetchCategories() async {
  await Future.delayed(const Duration(milliseconds: 5500));
  return <String>['Electronics', 'Books', 'Home', 'Toys', 'Fashion'];
}

Future<List<String>> fetchFeeds() async {
  await Future.delayed(const Duration(milliseconds: 9000));
  return List<String>.generate(8, (i) => 'Feed item #${i + 1}');
}
