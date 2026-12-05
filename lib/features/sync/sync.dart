/// Публичный интерфейс модуля синхронизации: подключения к серверу и
/// локальной базе, состояние синхронизации.
library;

export 'data/backend.dart' show Backend;
export 'data/backend_providers.dart'
    show powerSyncDatabaseProvider, supabaseClientProvider;
export 'domain/sync_state.dart' show SyncState;
export 'presentation/sync_status_bar.dart' show SyncStatusBar;
