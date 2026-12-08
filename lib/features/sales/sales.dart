/// Публичный интерфейс модуля продаж: касса, долги, итоги для главной.
library;

export 'data/sale_providers.dart' show saleRepositoryProvider;
export 'domain/cart.dart' show PaymentMethod;
export 'domain/sale_repository.dart'
    show DebtSummary, SaleRepository, SalesStats, ShiftAlert;
export 'domain/shift.dart' show CloseReason, Shift, ShiftSummary;
export 'presentation/cashier_screen.dart' show CashierScreen;
export 'presentation/cashier_view_model.dart' show cashierViewModelProvider;
export 'presentation/close_shift_screen.dart' show closeReasonLabel;
export 'presentation/debts_screen.dart' show DebtsScreen;
export 'presentation/reports_screen.dart' show ReportsScreen;
export 'presentation/sale_sheets.dart' show showScannerSheet, showTradeInSheet;
export 'presentation/shift_view_model.dart'
    show currentShiftProvider, shiftSummaryProvider;
export 'presentation/shift_widgets.dart'
    show ExpensesScreen, SalesHistoryScreen, ShiftCard, openShiftFlow;
