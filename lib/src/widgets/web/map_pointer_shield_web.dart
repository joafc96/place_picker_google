import 'package:flutter/widgets.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

/// On the web the map is an HTML element that would take clicks meant for
/// widgets drawn over it. Stops that for [child].
Widget shieldFromMap(Widget child) => PointerInterceptor(child: child);
