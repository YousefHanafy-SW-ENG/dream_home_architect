// lib/src/catalog.dart
import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:json_schema_builder/json_schema_builder.dart';

/// We extend the core GenUI catalog with our small, Firebase-friendly widgets.
final Catalog dreamHomeCatalog = CoreCatalogItems.asCatalog().copyWith([
  roomSummaryCardItem,
  layoutOptionCardItem,
  budgetBarCardItem,
  styleTagCardItem,
  tipCardItem,
  photoCardItem,
]);

// -------------------------------------------------------------
// Helper
// -------------------------------------------------------------

String _s(JsonMap json, String key, [String fallback = '']) {
  final v = json[key];
  return v is String ? v : fallback;
}

double _d(JsonMap json, String key, [double fallback = 0]) {
  final v = json[key];
  if (v is num) return v.toDouble();
  return double.tryParse('$v') ?? fallback;
}

// -------------------------------------------------------------
// 1. RoomSummaryCard
// -------------------------------------------------------------
//
// Simple summary of the room concept: name, style, and goal.
//

final _roomSummarySchema = S.object(
  properties: {
    'title': S.string(),   // e.g. "Small Scandinavian Living Room"
    'style': S.string(),   // e.g. "Scandinavian"
    'goal': S.string(),    // e.g. "Cozy, bright, functional for 2 people"
  },
  required: ['title'],
);

final roomSummaryCardItem = CatalogItem(
  name: 'RoomSummaryCard',
  dataSchema: _roomSummarySchema,
  widgetBuilder: (context) {
    final json = context.data as JsonMap;

    final title = _s(json, 'title');
    final style = _s(json, 'style');
    final goal = _s(json, 'goal');

    final theme = Theme.of(context.buildContext);

    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            if (style.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                style,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.teal,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (goal.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(goal),
            ],
          ],
        ),
      ),
    );
  },
);

// -------------------------------------------------------------
// 2. LayoutOptionCard
// -------------------------------------------------------------
//
// A short layout suggestion with a single pros/cons style line.
//

final _layoutSchema = S.object(
  properties: {
    'title': S.string(),        // e.g. "Sofa Against Window"
    'description': S.string(),  // short layout description
    'note': S.string(),         // e.g. "Great for light, less wall space for storage"
  },
  required: ['title', 'description'],
);

final layoutOptionCardItem = CatalogItem(
  name: 'LayoutOptionCard',
  dataSchema: _layoutSchema,
  widgetBuilder: (context) {
    final json = context.data as JsonMap;

    final title = _s(json, 'title');
    final description = _s(json, 'description');
    final note = _s(json, 'note');

    final theme = Theme.of(context.buildContext);

    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(description),
            if (note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                note,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  },
);

// -------------------------------------------------------------
// 3. BudgetBarCard
// -------------------------------------------------------------
//
// Simple budget bar showing used vs total.
//

final _budgetBarSchema = S.object(
  properties: {
    'currency': S.string(),     // e.g. "$"
    'total': S.number(),        // total budget
    'used': S.number(),         // estimated cost
  },
  required: ['total', 'used'],
);

final budgetBarCardItem = CatalogItem(
  name: 'BudgetBarCard',
  dataSchema: _budgetBarSchema,
  widgetBuilder: (context) {
    final json = context.data as JsonMap;

    final currency = _s(json, 'currency', r'$');
    final total = _d(json, 'total', 0);
    final used = _d(json, 'used', 0);
    final remaining = total - used;

    final theme = Theme.of(context.buildContext);

    final ratio = total <= 0 ? 0.0 : (used / total).clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Budget', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: ratio,
              backgroundColor: Colors.grey.shade300,
              color: remaining >= 0 ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 6),
            Text('Total: $currency${total.toStringAsFixed(0)}'),
            Text('Used: $currency${used.toStringAsFixed(0)}'),
            Text(
              'Remaining: $currency${remaining.toStringAsFixed(0)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: remaining >= 0 ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  },
);

// -------------------------------------------------------------
// 4. StyleTagCard
// -------------------------------------------------------------
//
// Tiny card/tag summarizing the chosen style.
//

final _styleTagSchema = S.object(
  properties: {
    'label': S.string(),   // e.g. "Style"
    'style': S.string(),   // e.g. "Scandinavian"
  },
  required: ['style'],
);

final styleTagCardItem = CatalogItem(
  name: 'StyleTagCard',
  dataSchema: _styleTagSchema,
  widgetBuilder: (context) {
    final json = context.data as JsonMap;

    final label = _s(json, 'label', 'Style');
    final style = _s(json, 'style');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text('$label: '),
          Chip(
            label: Text(style),
            backgroundColor: Colors.teal.shade50,
            side: const BorderSide(color: Colors.teal),
          ),
        ],
      ),
    );
  },
);

// -------------------------------------------------------------
// 5. TipCard
// -------------------------------------------------------------
//
// Short advice or warning message.
//

final _tipSchema = S.object(
  properties: {
    'title': S.string(),     // e.g. "Lighting tip"
    'body': S.string(),      // short text
    'severity': S.string(),  // "info", "warning", or "success"
  },
  required: ['body'],
);

final tipCardItem = CatalogItem(
  name: 'TipCard',
  dataSchema: _tipSchema,
  widgetBuilder: (context) {
    final json = context.data as JsonMap;

    final title = _s(json, 'title');
    final body = _s(json, 'body');
    final severity = _s(json, 'severity', 'info');

    Color bg;
    IconData icon;

    switch (severity) {
      case 'warning':
        bg = Colors.amber.shade100;
        icon = Icons.warning_amber_outlined;
        break;
      case 'success':
        bg = Colors.green.shade100;
        icon = Icons.check_circle_outline;
        break;
      default:
        bg = Colors.blue.shade50;
        icon = Icons.info_outline;
    }

    final theme = Theme.of(context.buildContext);

    return Card(
      margin: const EdgeInsets.all(8),
      color: bg,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title.isNotEmpty)
                    Text(title, style: theme.textTheme.titleSmall),
                  if (title.isNotEmpty) const SizedBox(height: 4),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  },
);

// -------------------------------------------------------------
// 6. PhotoCard
// -------------------------------------------------------------
//
// Simple image + caption. For now we let the model supply a URL;
// you can later swap this to use only fixed assets if needed.
//

final _photoSchema = S.object(
  properties: {
    'imageUrl': S.string(),   // e.g. "https://…"
    'caption': S.string(),    // short label
  },
  required: ['imageUrl'],
);

final photoCardItem = CatalogItem(
  name: 'PhotoCard',
  dataSchema: _photoSchema,
  widgetBuilder: (context) {
    final json = context.data as JsonMap;

    final url = _s(json, 'imageUrl');
    final caption = _s(json, 'caption');

    return Card(
      margin: const EdgeInsets.all(8),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
              const Center(child: Icon(Icons.image_not_supported)),
            ),
          ),
          if (caption.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(caption),
            ),
        ],
      ),
    );
  },
);
