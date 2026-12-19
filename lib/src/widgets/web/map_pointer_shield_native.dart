import 'package:flutter/widgets.dart';

/// Off the web the map is not an HTML element, so widgets drawn over it get
/// their taps already. Returns [child] unchanged.
Widget shieldFromMap(Widget child) => child;
