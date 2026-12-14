import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../core/widgets/pin_card.dart';

class SearchScreen extends StatefulWidget {
  final PinwronAppState app;
  const SearchScreen({super.key, required this.app});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final results = widget.app.allPins
        .where(
          (p) => ('${p.title} ${p.category}').toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              autofocus: true,
              onChanged: (v) => setState(() => query = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search ideas and categories',
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: results.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 12,
                childAspectRatio: .68,
              ),
              itemBuilder: (_, i) => PinCard(pin: results[i], app: widget.app),
            ),
          ),
        ],
      ),
    );
  }
}
