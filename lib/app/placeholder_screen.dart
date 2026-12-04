import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/env.dart';
import 'package:ordo/app/router.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Временный стартовый экран Фазы 0. Заменится экраном входа в Фазе 1.
class PlaceholderScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(appEnvProvider);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          child: Column(
            children: [
              const Spacer(),
              const OrdoMark(size: 72),
              const SizedBox(height: OrdoSpacing.lg),
              Text(l10n.appTitle, style: OrdoTypography.logo),
              const SizedBox(height: OrdoSpacing.sm),
              Text(
                l10n.placeholderMessage,
                textAlign: TextAlign.center,
                style: OrdoTypography.body,
              ),
              const SizedBox(height: OrdoSpacing.xs),
              Text(
                l10n.placeholderEnvironment(env.environment.name),
                style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
              ),
              const Spacer(),
              if (env.isDev)
                OrdoButton.secondary(
                  label: l10n.devShowcaseOpen,
                  onPressed: () => context.push(AppRoutes.devComponents),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
