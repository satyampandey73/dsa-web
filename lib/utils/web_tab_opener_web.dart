import 'dart:html' as html;

/// Opens [url] in a new browser tab/window. Web-only implementation.
Future<bool> openInNewTab(String url) async {
  try {
    html.window.open(url, '_blank');
    return true;
  } catch (_) {
    return false;
  }
}
