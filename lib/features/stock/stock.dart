/// Публичный интерфейс модуля склада: точки, приход, телефоны по IMEI.
library;

export 'data/powersync_stock_repository.dart'
    show addLocalStock, variantColumns, variantFrom, variantFromRow;
export 'data/stock_providers.dart' show stockRepositoryProvider;
export 'domain/imei.dart' show Imei;
export 'domain/scan_reader.dart' show ScanRead;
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
export 'presentation/count_screen.dart' show CountScreen;
export 'presentation/goods_form_screen.dart' show GoodsFormScreen;
export 'presentation/move_screen.dart' show MoveScreen;
export 'presentation/photo_codes.dart' show PhotoCodes, pickPhotoCodes;
export 'presentation/photo_receipt_screen.dart' show PhotoReceiptScreen;
export 'presentation/receipt_screen.dart' show ReceiptScreen;
export 'presentation/scan_desk.dart' show DeskSide, ScanDesk;
export 'presentation/stock_ops_screen.dart' show IncomingScreen;
export 'presentation/stock_ops_view_model.dart'
    show incomingTransfersProvider, isManagerProvider;
export 'presentation/stock_view_model.dart'
    show currentLocationProvider, seesCostsProvider, workLocationsProvider;
export 'presentation/unit_screen.dart' show UnitScreen;
export 'presentation/variant_art.dart' show VariantArt;
export 'presentation/variant_picker.dart' show showVariantPicker;
