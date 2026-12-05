import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Первая загрузка данных после входа.
class LoadingScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const OrdoMark(size: 64),
            const SizedBox(height: OrdoSpacing.lg),
            Text(
              l10n.syncStatusLoading,
              style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
