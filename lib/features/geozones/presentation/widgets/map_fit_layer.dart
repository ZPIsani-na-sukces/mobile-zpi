import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mobile_zpi/features/geozones/controllers/map_fit_controller.dart';
import 'package:mobile_zpi/features/geozones/controllers/walking_route_controller.dart';
import 'package:mobile_zpi/theme/app_spacing.dart';

class MapFitLayer extends HookConsumerWidget {
  const MapFitLayer({super.key, required this.obscuredInsets});

  final EdgeInsets? obscuredInsets;

  static const double _maxZoom = 18;
  static const EdgeInsets _margin = EdgeInsets.all(AppSpacing.xl);
  static const String _fitEventId = 'map-fit';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = MapController.of(context);
    final target = ref.watch(mapFitControllerProvider);
    final routePoints = ref.watch(
      walkingRouteControllerProvider.select((state) => state.value?.points),
    );

    useEffect(() {
      final insets = obscuredInsets;
      final coordinates = switch (target) {
        RouteFitTarget() => routePoints,
        AreaFitTarget(:final coordinates) => coordinates,
        null => null,
      };
      if (insets == null || coordinates == null || coordinates.length < 2) {
        return null;
      }
      final fitPadding = insets + _margin;

      void fit() {
        if (!context.mounted) return;
        if (!identical(ref.read(mapFitControllerProvider), target)) return;
        final fitted = CameraFit.coordinates(
          coordinates: coordinates,
          padding: fitPadding,
          maxZoom: _maxZoom,
        ).fit(controller.camera.withRotation(0));
        controller.moveAndRotate(
          fitted.center,
          fitted.zoom,
          0,
          id: _fitEventId,
        );
      }

      WidgetsBinding.instance.addPostFrameCallback((_) => fit());
      final subscription = controller.mapEventStream
          .where(_isForeignCameraChange)
          .listen((_) => fit());
      return subscription.cancel;
    }, [target, routePoints, obscuredInsets]);

    return const SizedBox.shrink();
  }

  bool _isForeignCameraChange(MapEvent event) => switch (event) {
    MapEventMove(:final id, :final source) ||
    MapEventRotate(
      :final id,
      :final source,
    ) => source == MapEventSource.mapController && id != _fitEventId,
    _ => false,
  };
}
