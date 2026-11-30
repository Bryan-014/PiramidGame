/// Stores profile photos without coupling the UI or business logic to a backend.
abstract interface class ProfilePhotoStorage {
  Future<String> save(String userId, List<int> bytes, String fileName);
  Future<String?> getReference(String userId);
  Future<void> remove(String userId);
}
