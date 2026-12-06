/// Публичный интерфейс модуля склада: точки, приход, телефоны по IMEI.
library;

export 'data/powersync_stock_repository.dart'
    show addLocalStock, variantColumns, variantFrom, variantFromRow;
export 'data/stock_providers.dart' show stockRepositoryProvider;
export 'domain/imei.dart' show Imei;
export 'domain/stock.dart'
    show
        ImeiInStock,
        NewImei,
        ReceiptLine,
        ScanMatch,
        SerialUnit,
        StockFailure,
        StockVariant,
        UnitMatch,
        UnitStatus,
        UnknownCode,
        VariantMatch,
        WorkLocation;
export 'domain/stock_repository.dart' show StockRepository;
export 'presentation/code_scanner.dart' show CodeScanner, scanFeedback;
export 'presentation/imei_ocr.dart' show OcrImeiButton, readImeisFromPhoto;
export 'presentation/receipt_screen.dart' show ReceiptScreen;
export 'presentation/stock_ops_screens.dart' show StockOpsScreen;
export 'presentation/stock_ops_view_model.dart'
    show incomingTransfersProvider, isManagerProvider;
export 'presentation/stock_view_model.dart'
    show currentLocationProvider, seesCostsProvider, workLocationsProvider;
export 'presentation/unit_screen.dart' show UnitScreen;
export 'presentation/variant_picker.dart' show showVariantPicker;
