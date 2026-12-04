import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/env.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Временный стартовый экран Фазы 0. Заменится экраном входа в Фазе 1.
class PlaceholderScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(appEnvProvider);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.appTitle, style: textTheme.displaySmall),
            Text(l10n.placeholderMessage, textAlign: TextAlign.center),
            Text(l10n.placeholderEnvironment(env.environment.name)),
          ],
        ),
      ),
    );
  }
}
