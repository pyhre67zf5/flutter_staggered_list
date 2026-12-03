import 'package:flutter/material.dart';
import 'package:flutter_staggered_list/staggered_list.dart';

void main() => runApp(const StaggerExampleApp());

/// Demo home for the package: a short transaction feed whose entrance can be
/// replayed and whose stagger is adjustable at runtime.
class StaggerExampleApp extends StatelessWidget {
  /// Creates the demo app.
  const StaggerExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_staggered_list example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0E7C66)),
        useMaterial3: true,
      ),
      home: const FeedPage(),
    );
  }
}

/// Feed page that wires a [StaggeredListController] to an app bar action.
class FeedPage extends StatefulWidget {
  /// Creates the feed page.
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final _list = StaggeredListController();
  double _staggerMs = 60;

  static const _entries = <({String title, String amount})>[
    (title: 'Transfer to Ada', amount: '-12,000.00'),
    (title: 'Salary', amount: '+450,000.00'),
    (title: 'Airtime', amount: '-1,000.00'),
    (title: 'Refund: Jumia', amount: '+8,400.00'),
    (title: 'Transfer to Kofi', amount: '-25,000.00'),
    (title: 'Savings interest', amount: '+312.50'),
  ];

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            tooltip: 'Replay entrance',
            icon: const Icon(Icons.replay),
            onPressed: _list.replay,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Text('Stagger ${_staggerMs.round()}ms'),
                Expanded(
                  child: Slider(
                    value: _staggerMs,
                    min: 0,
                    max: 140,
                    divisions: 14,
                    label: '${_staggerMs.round()}ms',
                    onChanged: (value) => setState(() => _staggerMs = value),
                    onChangeEnd: (_) => _list.replay(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StaggeredList(
              controller: _list,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              stagger: Duration(milliseconds: _staggerMs.round()),
              itemCount: _entries.length,
              itemBuilder: (BuildContext context, int index) {
                final entry = _entries[index];
                return Card(
                  child: ListTile(
                    title: Text(entry.title),
                    trailing: Text(
                      entry.amount,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
