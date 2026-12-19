// Picks the web version only when compiling for the web, so the other
// platforms never import pointer_interceptor. pub.dev reads imports to decide
// which platforms a package supports, and pointer_interceptor declares only
// iOS and web.
export 'map_pointer_shield_native.dart'
    if (dart.library.js_interop) 'map_pointer_shield_web.dart';
