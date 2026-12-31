import 'package:material_ui/material_ui.dart';

import 'paper.dart';

class EmptyMessage extends StatelessWidget {
  const EmptyMessage({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      child: Paper(
        padding: 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: text.titleLarge),
            const SizedBox(height: 8),
            Text(body, style: text.bodyLarge),
          ],
        ),
      ),
    );
  }
}
