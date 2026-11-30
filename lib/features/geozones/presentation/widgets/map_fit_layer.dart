import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mobile_zpi/features/geozones/controllers/map_fit_controller.dart';
import 'package:mobile_zpi/features/geozones/controllers/walking_route_controller.dart';

class MapFitLayer extends HookConsumerWidget {
  const MapFitLayer({super.key, required this.padding});

  final EdgeInsets? padding;

  static const double _maxZoom = 18;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = MapController.of(context);
    final target = ref.watch(mapFitControllerProvider);
    final routePoints = ref.watch(
      walkingRouteControllerProvider.select((state) => state.value?.points),
    );

    useEffect(() {
      final fitPadding = padding;
      final coordinates = switch (target) {
        RouteFitTarget() => routePoints,
        AreaFitTarget(:final coordinates) => coordinates,
        null => null,
      };
      if (fitPadding == null || coordinates == null || coordinates.length < 2) {
        return null;
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        controller
          ..rotate(0)
          ..fitCamera(
            CameraFit.coordinates(
              coordinates: coordinates,
              padding: fitPadding,
              maxZoom: _maxZoom,
            ),
          );
      });
      return null;
    }, [target, routePoints, padding]);

    return const SizedBox.shrink();
  }
}
