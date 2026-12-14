/// Публичный интерфейс модуля продаж: касса, долги, итоги для главной.
library;

export 'data/sale_providers.dart'
    show saleRepositoryProvider, shiftRepositoryProvider;
export 'domain/cart.dart' show Customer, PaymentMethod;
export 'domain/cart_store.dart' show HeldCart;
export 'domain/sale_repository.dart'
    show DebtSummary, SaleRepository, SalesStats, ShiftAlert;
export 'domain/shift.dart'
    show CloseReason, ExpenseCategory, Shift, ShiftSummary;
export 'presentation/analytics_screen.dart' show AnalyticsScreen;
export 'presentation/cashier_pilot.dart' show cashierPilotProvider;
export 'presentation/cashier_screen.dart' show CashierScreen;
export 'presentation/cashier_view_model.dart'
    show cashierViewModelProvider, expiredHoldsProvider;
export 'presentation/close_shift_screen.dart' show closeReasonLabel;
export 'presentation/expenses_screen.dart' show ExpensesScreen;
export 'presentation/money_screen.dart' show MoneyScreen;
export 'presentation/money_view_model.dart' show openDebtsProvider;
export 'presentation/report_summary.dart' show ReportBars;
export 'presentation/reports_screen.dart' show ReportsScreen;
export 'presentation/sale_sheets.dart' show showCustomerSheet, showTradeInSheet;
export 'presentation/shift_view_model.dart'
    show currentShiftProvider, shiftSummaryProvider;
export 'presentation/shift_widgets.dart'
    show SalesHistoryScreen, ShiftCard, expenseLabel, openShiftFlow;
