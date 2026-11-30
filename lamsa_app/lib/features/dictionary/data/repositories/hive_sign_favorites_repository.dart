import 'package:hive/hive.dart';
import 'package:lamsa_app/features/dictionary/domain/repositories/sign_favorites_repository.dart';

class HiveSignFavoritesRepository implements SignFavoritesRepository {
  HiveSignFavoritesRepository(this._box);

  static const boxName = 'dictionary_favorites_box';
  static const _kIds = 'ids';

  final Box _box;

  @override
  Set<String> load() =>
      (_box.get(_kIds, defaultValue: const <String>[]) as List)
          .cast<String>()
          .toSet();

  @override
  Future<void> save(Set<String> ids) => _box.put(_kIds, ids.toList());
}
