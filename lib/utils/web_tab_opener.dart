// Conditional export: use the HTML implementation when running on the web,
// otherwise fall back to a stub.
export 'web_tab_opener_stub.dart'
    if (dart.library.html) 'web_tab_opener_web.dart';
