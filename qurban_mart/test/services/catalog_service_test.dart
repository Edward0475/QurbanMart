import 'package:flutter_test/flutter_test.dart';
import 'package:qurban_mart/services/catalog_service.dart';

void main() {
  test('sanitizeSearchQuery trims whitespace and escapes SQL wildcards', () {
    expect(CatalogService.sanitizeSearchQuery('   '), '');
    expect(CatalogService.sanitizeSearchQuery('100% _sapi'), r'100\% \_sapi');
  });
}
