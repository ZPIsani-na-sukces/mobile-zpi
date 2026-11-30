import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_zpi/features/geozones/controllers/map_fit_controller.dart';
import 'package:mobile_zpi/features/geozones/controllers/map_follow_controller.dart';
import 'package:mobile_zpi/features/geozones/controllers/route_navigation_controller.dart';
import 'package:mobile_zpi/features/geozones/data/models/geozone.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/current_location_marker_layer.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/geozone_circle_layer.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/home_marker_layer.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/map_attribution.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/map_bottom_overlay.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/map_center_location_button.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/map_fit_layer.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/map_show_whole_route_button.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/route_arrival_listener.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/walking_route_layer.dart';
import 'package:mobile_zpi/theme/app_spacing.dart';

class GeozoneMap extends HookConsumerWidget {
  const GeozoneMap({
    super.key,
    required this.seniorId,
    required this.initialCenter,
    this.geozones = const [],
    this.selectedZoneId,
    this.focusedZone,
    this.onGeozoneTap,
    this.bottomPanel,
    this.bottomLeftAction,
  });

  final String seniorId;
  final LatLng initialCenter;
  final List<Geozone> geozones;
  final String? selectedZoneId;
  final Geozone? focusedZone;
  final ValueChanged<Geozone>? onGeozoneTap;
  final Widget? bottomPanel;
  final Widget? bottomLeftAction;

  static const double initialZoom = 16;
  static const double navigationZoom = 17.5;
  static const double _fitMargin = AppSpacing.xl;
  static const double _topControlsHeight =
      AppSpacing.md + kMinInteractiveDimension;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNavigating = ref.watch(routeNavigationControllerProvider);
    final bottomOverlayHeight = useState<double?>(null);
    final zone = focusedZone;

    useEffect(() {
      if (zone == null) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        ref.read(mapFitControllerProvider.notifier).fitZone(zone);
      });
      return null;
    }, [zone?.zoneId]);

    final obscuredBottom = bottomOverlayHeight.value;
    final fitPadding = obscuredBottom == null
        ? null
        : EdgeInsets.fromLTRB(
            _fitMargin,
            MediaQuery.paddingOf(context).top + _topControlsHeight + _fitMargin,
            _fitMargin,
            obscuredBottom + _fitMargin,
          );

    return FlutterMap(
      options: MapOptions(
        initialCenter: initialCenter,
        initialZoom: initialZoom,
        onPositionChanged: (_, hasGesture) {
          if (!hasGesture) return;
          ref.read(mapFollowControllerProvider.notifier).pause();
          ref.read(mapFitControllerProvider.notifier).clear();
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'pl.edu.pwr.student.senioro_zpi',
        ),
        GeozoneCircleLayer(
          geozones: geozones,
          selectedZoneId: selectedZoneId,
          onGeozoneTap: onGeozoneTap,
        ),
        const WalkingRouteLayer(),
        HomeMarkerLayer(seniorId: seniorId),
        const CurrentLocationMarkerLayer(),
        MapFitLayer(padding: fitPadding),
        const RouteArrivalListener(),
        const MapAttribution(),
        MapBottomOverlay(
          leadingAction: bottomLeftAction,
          trailingAction: isNavigating
              ? const MapShowWholeRouteButton()
              : const MapCenterLocationButton(),
          panel: bottomPanel,
          onHeightChanged: (height) => bottomOverlayHeight.value = height,
        ),
      ],
    );
  }
}
