import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:json_schema_builder/json_schema_builder.dart';

/// A "wish card" the model renders when it wants to show something outside
/// the catalog.
final featureRequestCatalogItem = CatalogItem(
  name: 'FeatureRequest',
  dataSchema: Schema.object(
    description:
        'A polite placeholder the model renders when it wants to show '
        'something this client does not yet support.',
    properties: {
      'title': Schema.string(description: 'Short label. 2-8 words.'),
      'rationale': Schema.string(description: '1-2 sentences. Optional.'),
      'proposedShape': Schema.string(description: 'One-line sketch. Optional.'),
    },
    required: ['title'],
  ),
  widgetBuilder: (itemContext) {
    final data = _FeatureRequestData.fromMap(
      itemContext.data as Map<String, Object?>,
    );
    return _FeatureRequestCard(data: data);
  },
  exampleData: [
    () => '''
[
  {
    "id": "root",
    "component": "FeatureRequest",
    "title": "Weekly mood trend",
    "rationale": "A small line chart would summarise the week at a glance.",
    "proposedShape": "7-point line chart with an average marker."
  }
]
''',
  ],
);

extension type _FeatureRequestData.fromMap(Map<String, Object?> _value) {
  String get title => _value['title']! as String;
  String? get rationale => _value['rationale'] as String?;
  String? get proposedShape => _value['proposedShape'] as String?;
}

class _FeatureRequestCard extends StatelessWidget {
  const _FeatureRequestCard({required this.data});

  final _FeatureRequestData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    data.title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            if (data.rationale != null) ...[
              const SizedBox(height: 8),
              Text(data.rationale!, style: theme.textTheme.bodyMedium),
            ],
            if (data.proposedShape != null) ...[
              const SizedBox(height: 4),
              Text(
                data.proposedShape!,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
