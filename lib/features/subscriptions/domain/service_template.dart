import 'dart:convert';

import 'package:flutter/foundation.dart' show immutable;

import '../../../core/database/tables.dart';

/// A ready-made service (name, category, usual billing cycle). Prices are NOT
/// shipped: they differ by country and change often, so the user enters them.
@immutable
class ServiceTemplate {
  const ServiceTemplate({
    required this.key,
    required this.name,
    required this.categoryId,
    required this.cycle,
  });

  final String key;
  final String name;
  final String categoryId;
  final BillingCycle cycle;
}

const String kTemplatesAsset = 'assets/templates/services.json';

/// Parses the bundled catalog. Bad entries are skipped, never fatal.
List<ServiceTemplate> parseTemplates(String source) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException {
    return const <ServiceTemplate>[];
  }
  if (decoded is! Map<String, dynamic>) return const <ServiceTemplate>[];
  final entries = decoded['templates'];
  if (entries is! List<dynamic>) return const <ServiceTemplate>[];

  final seen = <String>{};
  final result = <ServiceTemplate>[];
  for (final entry in entries) {
    if (entry is! Map<String, dynamic>) continue;
    final key = entry['key'];
    final name = entry['name'];
    final category = entry['category'];
    if (key is! String || name is! String || category is! String) continue;
    if (key.isEmpty || name.trim().isEmpty || !seen.add(key)) continue;
    final cycle = BillingCycle.values.asNameMap()[entry['cycle']] ??
        BillingCycle.monthly;
    result.add(
      ServiceTemplate(
        key: key,
        name: name.trim(),
        categoryId: category,
        cycle: cycle,
      ),
    );
  }
  return result;
}
