import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Настройки»: связь с сервером и выход. Команда, склад, деньги и Маркет
/// живут на своих экранах, здесь их не повторяем.
class MoreScreen extends StatelessWidget {
  const new({this.showcasePath, super.key});

  /// Витрина компонентов, только в dev-сборке.
  final String? showcasePath;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountSettings)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
        children: [
          OrdoSectionHeader(l10n.moreSync),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
            child: SyncStatusBar(),
          ),
          if (showcasePath case final path?) ...[
            const SizedBox(height: OrdoSpacing.xlg),
            OrdoGroup(
              children: [
                OrdoRow(
                  leading: const OrdoIconTile(
                    OrdoIcons.widgetsOutlined,
                    color: OrdoColors.offline,
                  ),
                  title: l10n.catalogOpenShowcase,
                  onTap: () => context.push(path),
                ),
              ],
            ),
          ],
          const SizedBox(height: OrdoSpacing.xlg),
          const OrdoGroup(children: [SignOutButton(asRow: true)]),
        ],
      ),
    );
  }
}
