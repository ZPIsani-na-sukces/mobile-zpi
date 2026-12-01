import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mobile_zpi/features/geozones/controllers/map_fit_controller.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/map_circle_button.dart';

class MapShowWholeRouteButton extends ConsumerWidget {
  const MapShowWholeRouteButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MapCircleButton(
      tooltip: 'Pokaż całą trasę',
      onPressed: ref.read(mapFitControllerProvider.notifier).fitRoute,
      icon: const Icon(Icons.zoom_out_map),
    );
  }
}
