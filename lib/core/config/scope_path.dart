/// Encodes an OnCue `scope_id` while preserving `/` path separators.
///
/// Personal scopes on the backend use `personal/{user_id}` and routes declare
/// `{scope_id:path}`. Encoding `/` into `%2F` would break FastAPI path routing.
String encodeScopeIdPath(String scopeId) {
  final trimmed = scopeId.trim();
  if (trimmed.isEmpty) return trimmed;
  return trimmed.split('/').map(Uri.encodeComponent).join('/');
}
