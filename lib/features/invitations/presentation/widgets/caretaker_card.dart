import 'package:flutter/material.dart';
import 'package:mobile_zpi/features/invitations/data/models/care_invitation.dart';
import 'package:mobile_zpi/theme/app_colors.dart';
import 'package:mobile_zpi/theme/app_spacing.dart';
import 'package:mobile_zpi/theme/app_typography.dart';
import 'package:mobile_zpi/widgets/app_card.dart';
import 'package:mobile_zpi/widgets/app_initials_avatar.dart';

class CaretakerCard extends StatelessWidget {
  const CaretakerCard({super.key, required this.relationship});

  final CareRelationship relationship;

  @override
  Widget build(BuildContext context) {
    final caretaker = relationship.caretaker;
    final name = '${caretaker.firstName} ${caretaker.lastName}';

    return AppCard(
      child: Row(
        children: [
          AppInitialsAvatar(name: name),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              name,
              style: AppTypography.titleLarge.copyWith(
                color: context.colors.onBackground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
