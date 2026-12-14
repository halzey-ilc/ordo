/// Публичный интерфейс модуля синхронизации: подключения к серверу и
/// локальной базе, состояние синхронизации.
library;

export 'data/backend.dart' show Backend;
export 'data/backend_providers.dart'
    show
        powerSyncDatabaseProvider,
        signOutServiceProvider,
        supabaseClientProvider;
export 'data/schema.dart'
    show
        cartDraftsTable,
        documentOutboxTable,
        lastLocationTable,
        photoUploadsTable;
export 'domain/sign_out.dart' show SignOutBlocked, SignOutService;
export 'domain/sync_state.dart' show SyncState;
export 'presentation/sign_out_button.dart'
    show SignOutButton, signOutViewModelProvider;
export 'presentation/sync_status_bar.dart' show SyncStatusBar;
export 'presentation/sync_view_model.dart'
    show databaseSizeProvider, syncStateProvider;
