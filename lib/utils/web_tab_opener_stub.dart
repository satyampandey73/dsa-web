/// Stub for non-web platforms. openInNewTab is not supported here.
Future<bool> openInNewTab(String url) async {
  // Not supported on native - return false so caller can fallback.
  return false;
}
