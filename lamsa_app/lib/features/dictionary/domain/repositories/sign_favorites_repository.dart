abstract interface class SignFavoritesRepository {
  Set<String> load();
  Future<void> save(Set<String> ids);
}
