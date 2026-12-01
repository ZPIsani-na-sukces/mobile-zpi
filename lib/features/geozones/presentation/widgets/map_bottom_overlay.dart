import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:mobile_zpi/features/geozones/presentation/widgets/map_compass.dart';
import 'package:mobile_zpi/theme/app_spacing.dart';
import 'package:mobile_zpi/widgets/measure_size.dart';

class MapBottomOverlay extends HookWidget {
  const MapBottomOverlay({
    super.key,
    required this.trailingAction,
    required this.onHeightChanged,
    this.leadingAction,
    this.panel,
  });

  final Widget trailingAction;
  final ValueChanged<double> onHeightChanged;
  final Widget? leadingAction;
  final Widget? panel;

  static const Duration _panelAnimationDuration = Duration(milliseconds: 350);
  static const Offset _panelSlideOffset = Offset(0, 0.25);

  @override
  Widget build(BuildContext context) {
    final controlsHeight = useState<double?>(null);
    final panelHeight = useState<double?>(null);

    final controls = controlsHeight.value;
    final panelExtent = panel == null ? 0.0 : panelHeight.value;
    final height = controls == null || panelExtent == null
        ? null
        : MediaQuery.paddingOf(context).bottom +
              AppSpacing.md +
              controls +
              panelExtent;

    useEffect(() {
      if (height == null) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) onHeightChanged(height);
      });
      return null;
    }, [height]);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MeasureSize(
                onChange: (size) => controlsHeight.value = size.height,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerRight,
                      child: MapCompass(),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        ?leadingAction,
                        const Spacer(),
                        trailingAction,
                      ],
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: _panelAnimationDuration,
                curve: Curves.easeOut,
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                child: AnimatedSwitcher(
                  duration: _panelAnimationDuration,
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  layoutBuilder: (currentChild, previousChildren) => Stack(
                    fit: StackFit.passthrough,
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      for (final child in previousChildren)
                        Positioned(left: 0, right: 0, bottom: 0, child: child),
                      ?currentChild,
                    ],
                  ),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: _panelSlideOffset,
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: panel == null
                      ? const SizedBox.shrink()
                      : MeasureSize(
                          onChange: (size) => panelHeight.value = size.height,
                          child: Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.md),
                            child: panel,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
