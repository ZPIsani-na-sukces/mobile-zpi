import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

void useOnRouteVisible(VoidCallback onVisible) {
  final routeData = useContext().routeData;
  final router = routeData.router;
  final routeKey = routeData.key;
  final callback = useRef(onVisible)..value = onVisible;

  bool isVisible() => router.root.topRoute.key == routeKey;

  useEffect(() {
    // Neither router alone hears every change: tab switches skip the root and
    // pops only update the navigation history.
    final sources = <Listenable>{
      router,
      router.root,
      router.root.navigationHistory,
    };
    var wasVisible = isVisible();

    void onChange() {
      final visible = isVisible();
      if (visible && !wasVisible) callback.value();
      wasVisible = visible;
    }

    for (final source in sources) {
      source.addListener(onChange);
    }
    return () {
      for (final source in sources) {
        source.removeListener(onChange);
      }
    };
  }, [router, routeKey]);

  useOnAppLifecycleStateChange((_, state) {
    if (state == AppLifecycleState.resumed && isVisible()) callback.value();
  });
}
