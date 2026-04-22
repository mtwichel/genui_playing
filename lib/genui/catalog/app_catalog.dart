import 'package:genui/genui.dart';
import 'package:genui_playing/genui/catalog/feature_request_catalog_item.dart';

/// Builds the app's widget catalog.
///
/// Combines `BasicCatalogItems` with any custom catalog items and appends
/// rules that teach the model when to reach for them.
abstract final class AppCatalog {
  AppCatalog._();

  static Catalog build() {
    final base = BasicCatalogItems.asCatalog();
    return base.copyWith(
      newItems: [featureRequestCatalogItem],
      systemPromptFragments: [...base.systemPromptFragments, _customRules],
    );
  }
}

const _customRules = '''
Prefer the primitives in the basic catalog for anything you can express with
them. If the user's request or the current context asks for something that
truly has no fit in the catalog, render a 'FeatureRequest' card describing
what you wish existed rather than fabricating a widget that is not in the
catalog.
''';
