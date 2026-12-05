import 'package:ordo/features/market/data/market_repository.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'market_providers.g.dart';

@Riverpod(keepAlive: true)
MarketRepository marketRepository(Ref ref) =>
    MarketRepository.supabase(ref.watch(supabaseClientProvider));
