import 'package:flutter_test/flutter_test.dart';
import 'package:qurban_mart/services/favorite_service.dart';

void main() {
  test('FavoriteService.toggleLocalSet adds and removes animalId idempotently', () {
    final ids = <String>{'a-1'};
    final added = FavoriteService.toggleLocalSet(ids, 'a-2');
    expect(added, isTrue);
    expect(ids, containsAll(['a-1', 'a-2']));

    final removed = FavoriteService.toggleLocalSet(ids, 'a-1');
    expect(removed, isFalse);
    expect(ids, ['a-2']);
  });
}
