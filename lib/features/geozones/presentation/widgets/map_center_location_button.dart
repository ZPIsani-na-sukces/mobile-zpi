import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mobile_zpi/features/geozones/controllers/displayed_location_controller.dart';
import 'package:mobile_zpi/features/geozones/controllers/map_fit_controller.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/map_circle_button.dart';

class MapCenterLocationButton extends ConsumerWidget {
  const MapCenterLocationButton({
    super.key,
    this.obscuredInsets = EdgeInsets.zero,
  });

  final EdgeInsets obscuredInsets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = MapController.of(context);

    return MapCircleButton(
      tooltip: 'Pokaż moją lokalizację',
      onPressed: () {
        final position = ref.read(displayedLocationProvider);
        if (position == null) return;
        ref.read(mapFitControllerProvider.notifier).clear();
        controller.move(
          position.latLng,
          controller.camera.zoom,
          offset: Offset(
            (obscuredInsets.left - obscuredInsets.right) / 2,
            (obscuredInsets.top - obscuredInsets.bottom) / 2,
          ),
        );
      },
      icon: const Icon(Icons.my_location),
    );
  }
}
