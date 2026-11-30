import 'package:latlong2/latlong.dart';
import 'package:mobile_zpi/features/geozones/controllers/map_follow_controller.dart';
import 'package:mobile_zpi/features/geozones/controllers/walking_route_controller.dart';
import 'package:mobile_zpi/features/geozones/data/models/geozone.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'map_fit_controller.g.dart';

sealed class MapFitTarget {
  const MapFitTarget();
}

final class RouteFitTarget extends MapFitTarget {
  const RouteFitTarget();
}

final class AreaFitTarget extends MapFitTarget {
  const AreaFitTarget(this.coordinates);

  final List<LatLng> coordinates;
}

@riverpod
class MapFitController extends _$MapFitController {
  static const List<double> _zoneBoundBearings = [0, 90, 180, 270];

  @override
  MapFitTarget? build() {
    ref.listen(walkingRouteControllerProvider, (_, next) {
      if (state is RouteFitTarget && next.value == null) state = null;
    });
    ref.listen(mapFollowControllerProvider, (_, following) {
      if (following) state = null;
    });
    return null;
  }

  void fitZone(Geozone zone) {
    final center = LatLng(zone.center.latitude, zone.center.longitude);
    const distance = Distance();
    state = AreaFitTarget([
      for (final bearing in _zoneBoundBearings)
        distance.offset(center, zone.radiusMeters, bearing),
    ]);
  }

  void fitRoute() {
    final points = ref.read(walkingRouteControllerProvider).value?.points;
    if (points == null || points.length < 2) return;
    ref.read(mapFollowControllerProvider.notifier).pause();
    state = const RouteFitTarget();
  }

  void clear() => state = null;
}
