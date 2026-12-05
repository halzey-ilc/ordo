import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'stock_ops_view_model.g.dart';

@riverpod
Stream<bool> isManager(Ref ref) =>
    ref.watch(stockOpsRepositoryProvider).watchIsManager();

@riverpod
Stream<List<WorkLocation>> orgLocations(Ref ref) =>
    ref.watch(stockOpsRepositoryProvider).watchOrgLocations();

@riverpod
Stream<List<IncomingTransfer>> incomingTransfers(Ref ref) =>
    ref.watch(stockOpsRepositoryProvider).watchIncoming();
