/// Публичный интерфейс модуля каталога.
library;

export 'data/catalog_providers.dart' show catalogRepositoryProvider;
export 'domain/catalog_repository.dart' show CatalogRepository;
export 'domain/product.dart'
    show
        CatalogFailure,
        CatalogNotAllowed,
        ProductDraft,
        ProductTracking,
        VariantDraft;
export 'domain/stock_pace.dart' show StockAdvice;
export 'presentation/catalog_screen.dart' show CatalogScreen, StockMenuAction;
export 'presentation/catalog_view_model.dart'
    show productDetailsProvider, stockAdviceProvider;
export 'presentation/product_editor_screen.dart' show ProductEditorScreen;
export 'presentation/product_screen.dart' show ProductScreen;
