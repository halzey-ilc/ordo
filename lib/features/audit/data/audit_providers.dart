import 'package:ordo/features/audit/data/audit_repository.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'audit_providers.g.dart';

@Riverpod(keepAlive: true)
AuditRepository auditRepository(Ref ref) =>
    AuditRepository.supabase(ref.watch(supabaseClientProvider));
