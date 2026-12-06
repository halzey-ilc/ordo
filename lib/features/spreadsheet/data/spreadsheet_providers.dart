import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/spreadsheet/data/spreadsheet_service.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'spreadsheet_providers.g.dart';

@riverpod
SpreadsheetService spreadsheetService(Ref ref) => SpreadsheetService(
  db: ref.watch(powerSyncDatabaseProvider),
  catalog: ref.watch(catalogRepositoryProvider),
  stock: ref.watch(stockRepositoryProvider),
);
