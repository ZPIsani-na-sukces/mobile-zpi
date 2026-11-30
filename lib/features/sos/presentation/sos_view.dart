import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mobile_zpi/features/contacts/data/phone_call.dart';
import 'package:mobile_zpi/features/sos/controllers/sos_controller.dart';
import 'package:mobile_zpi/features/sos/data/sos_alarm.dart';
import 'package:mobile_zpi/features/sos/presentation/widgets/sos_details_card.dart';
import 'package:mobile_zpi/features/sos/presentation/widgets/sos_status.dart';
import 'package:mobile_zpi/keys.dart';
import 'package:mobile_zpi/router/app_router.gr.dart';
import 'package:mobile_zpi/theme/app_colors.dart';
import 'package:mobile_zpi/theme/app_spacing.dart';
import 'package:mobile_zpi/widgets/app_button.dart';
import 'package:mobile_zpi/widgets/back_scaffold.dart';

@RoutePage()
class SosView extends HookConsumerWidget {
  const SosView({super.key, required this.seniorId});

  final String seniorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(sosControllerProvider);
    final started = useRef(false);
    final colors = context.colors;

    void start() =>
        unawaited(ref.read(sosControllerProvider.notifier).start(seniorId));
    void close() => context.router.pop();
    void addCaretaker() =>
        unawaited(context.router.replace(CaretakersRoute(seniorId: seniorId)));

    Future<void> callEmergency() async {
      try {
        await callPhone('112');
      } on PhoneCallException {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nie udało się otworzyć telefonu.')),
        );
      }
    }

    useEffect(() {
      if (started.value) return null;
      started.value = true;
      start();
      return null;
    }, const []);

    final status = switch (flow.phase) {
      SosPhase.locating => SosStatus(
        key: keys.sos.status(SosPhase.locating),
        icon: Icons.my_location,
        color: colors.primary,
        onColor: colors.onPrimary,
        busy: true,
        title: 'Sprawdzamy, gdzie jesteś',
        body: 'Za chwilę wyślemy wezwanie do opiekuna.',
      ),
      SosPhase.sending => SosStatus(
        key: keys.sos.status(SosPhase.sending),
        icon: Icons.send,
        color: colors.primary,
        onColor: colors.onPrimary,
        busy: true,
        title: 'Wysyłamy wezwanie',
        body: 'Proszę czekać. To potrwa tylko chwilę.',
      ),
      SosPhase.waiting => SosStatus(
        key: keys.sos.status(SosPhase.waiting),
        icon: Icons.check,
        color: colors.success,
        onColor: colors.onSuccess,
        title: switch (flow.alarm) {
          SosAlarm(isNew: false) => 'Wezwanie jest aktywne',
          _ => 'Wezwanie wysłane',
        },
        body: switch (flow.alarm) {
          SosAlarm(isNew: false) => 'Pomoc jest już w drodze!',
          _ => 'Opiekun został powiadomiony.',
        },
      ),
      SosPhase.noCaretakers => SosStatus(
        key: keys.sos.status(SosPhase.noCaretakers),
        icon: Icons.person_add_alt_1,
        color: colors.primary,
        onColor: colors.onPrimary,
        title: 'Nie masz jeszcze opiekuna',
        body:
            'Wezwanie nie zostało wysłane. Dodaj opiekuna, żeby mógł '
            'otrzymywać wezwania SOS.',
      ),
      SosPhase.failed => SosStatus(
        key: keys.sos.status(SosPhase.failed),
        icon: Icons.priority_high,
        color: colors.error,
        onColor: colors.onError,
        title: 'Nie udało się wysłać wezwania',
        body:
            flow.message ??
            'Sprawdź połączenie z internetem i spróbuj ponownie.',
      ),
    };

    final actions = switch (flow.phase) {
      SosPhase.locating => [
        AppButton.secondary(label: 'Anuluj', onPressed: close),
      ],
      SosPhase.sending => const <Widget>[],
      SosPhase.waiting => [
        AppButton.primary(
          key: keys.sos.closeButton,
          label: 'Zamknij',
          onPressed: close,
        ),
      ],
      SosPhase.noCaretakers => [
        AppButton.primary(
          key: keys.sos.callEmergencyButton,
          label: 'Zadzwoń pod 112',
          icon: Icons.phone,
          onPressed: () => unawaited(callEmergency()),
        ),
        AppButton.secondary(
          key: keys.sos.addCaretakerButton,
          label: 'Dodaj opiekuna',
          onPressed: addCaretaker,
        ),
        AppButton.text(label: 'Zamknij', onPressed: close),
      ],
      SosPhase.failed => [
        AppButton.primary(
          label: 'Spróbuj ponownie',
          icon: Icons.refresh,
          onPressed: start,
        ),
        AppButton.secondary(label: 'Zamknij', onPressed: close),
      ],
    };

    return BackScaffold(
      title: 'SOS',
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - AppSpacing.lg * 2)
                          .clamp(0, double.infinity),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        status,
                        if (flow.phase == SosPhase.waiting) ...[
                          const SizedBox(height: AppSpacing.lg),
                          SosDetailsCard(
                            alarm: flow.alarm,
                            position: flow.position,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: actions,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
