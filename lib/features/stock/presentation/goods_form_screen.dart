import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/stock/domain/goods_draft.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/goods_form_fields.dart';
import 'package:ordo/features/stock/presentation/goods_form_view_model.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Товар вручную. На экране только нужное: название, IMEI или количество
/// и цена. Всё остальное — под «Подробнее».
///
/// Из прихода возвращает строку прихода; сам по себе ([toStock]) кладёт
/// товар на склад и готов к следующему.
class GoodsFormScreen extends ConsumerStatefulWidget {
  const new({
    this.model,
    this.imei,
    this.imei2,
    this.barcode,
    this.toStock = false,
    super.key,
  });

  /// Модель, которую сейчас принимают: остаётся вписать IMEI.
  final StockVariant? model;

  /// Уже прочитано камерой.
  final Imei? imei;
  final Imei? imei2;
  final String? barcode;
  final bool toStock;

  @override
  ConsumerState<GoodsFormScreen> createState() => _GoodsFormScreenState();
}

class _GoodsFormScreenState extends ConsumerState<GoodsFormScreen> {
  final _f = GoodsFields();
  final _scroll = ScrollController();
  bool _serial = true;
  bool _more = false;
  int _qty = 1;
  String? _categoryId;

  /// Товар выбран из каталога: цена и остальное уже известны.
  StockVariant? _known;

  @override
  void initState() {
    super.initState();
    if (widget.model case final model?) _pick(model);
    _f.imei.text = widget.imei?.display ?? '';
    _f.imei2.text = widget.imei2?.display ?? '';
    if (widget.barcode case final code?) {
      _f.barcode.text = code;
      // Без IMEI на коробке это скорее чехол, чем телефон.
      _serial = widget.imei != null;
      unawaited(_fillFromBarcode(code));
    }
  }

  @override
  void dispose() {
    _f.dispose();
    _scroll.dispose();
    super.dispose();
  }

  GoodsFormViewModel get _vm => ref.read(goodsFormViewModelProvider.notifier);

  /// Название из общей базы штрихкодов. Уже введённое не трогаем.
  Future<void> _fillFromBarcode(String code) async {
    final info = await ref.read(barcodeLookupProvider).find(code);
    if (info == null || !mounted || _f.name.text.trim().isNotEmpty) return;
    setState(() {
      _f.name.text = info.name;
      _f.brand.text = info.brand ?? '';
      if (widget.imei == null) _serial = info.serial ?? _serial;
    });
  }

  void _pick(StockVariant variant) {
    _known = variant;
    _serial = variant.isSerial;
    _f.name.text = variant.title;
    _f.price.text = '${variant.salePrice.amountMinor ~/ 100}';
  }

  void _onName(String text) {
    _vm.clearProblem();
    // Поправили название выбранного товара — это уже другой товар.
    if (_known != null) setState(() => _known = null);
    unawaited(_vm.suggest(text, serial: _serial));
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final input = GoodsDraft.create(
      name: _f.name.text,
      serial: _serial,
      known: _known != null,
      price: _f.price.text,
      minPrice: _f.minPrice.text,
      cost: _f.cost.text,
      imei: _f.imei.text,
      imei2: _f.imei2.text,
      qty: _qty,
      variantName: _f.variant.text,
      brand: _f.brand.text,
      barcode: _f.barcode.text,
      warranty: _f.warranty.text,
      categoryId: _categoryId,
    );
    final line = await _vm.submit(input, serial: _serial, known: _known);
    if (line == null || !mounted) {
      _showProblem();
      return;
    }
    if (!widget.toStock) return Navigator.of(context).pop(line);
    if (!await _vm.post(line) || !mounted) return _showProblem();
    unawaited(HapticFeedback.mediumImpact());
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.goodsAdded(line.variant.title))),
      );
    _next(line.variant);
  }

  /// Ошибка в спрятанном поле: раскрываем, чтобы её было видно.
  void _showProblem() {
    if (!mounted) return;
    final hidden = switch (ref.read(goodsFormViewModelProvider).problem) {
      GoodsProblem.minPrice ||
      GoodsProblem.warranty ||
      GoodsProblem.imei2 => true,
      _ => false,
    };
    if (hidden && !_more) setState(() => _more = true);
  }

  /// Телефоны приходят одной модели: её оставляем, IMEI ждём новый.
  /// Штучный товар каждый раз другой: форма чистая.
  void _next(StockVariant last) => setState(() {
    if (last.isSerial) {
      _pick(last);
      _f.imei.clear();
      _f.imei2.clear();
      _f.imeiFocus.requestFocus();
    } else {
      _known = null;
      _f.clear();
      _qty = 1;
      _categoryId = null;
      _f.nameFocus.requestFocus();
    }
    _more = false;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(goodsFormViewModelProvider);
    final seesCosts = ref.watch(seesCostsProvider).value ?? false;
    String? errorOf(Set<GoodsProblem> fields) => fields.contains(state.problem)
        ? goodsProblemText(l10n, state.problem!)
        : null;
    final general = errorOf({
      GoodsProblem.notAllowed,
      GoodsProblem.noLocation,
      GoodsProblem.failed,
    });
    final known = _known;
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(l10n.goodsFormTitle),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.sm),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.lg,
                  ),
                  child: OrdoSegmentedControl<bool>(
                    segments: [
                      OrdoSegment(value: true, label: l10n.goodsPhone),
                      OrdoSegment(value: false, label: l10n.goodsOther),
                    ],
                    selected: _serial,
                    onChanged: (value) {
                      _vm.clearProblem();
                      setState(() {
                        _serial = value;
                        if (_known?.isSerial != value) _known = null;
                      });
                      unawaited(_vm.suggest(_f.name.text, serial: value));
                    },
                  ),
                ),
                const SizedBox(height: OrdoSpacing.md),
                OrdoGroup(
                  children: [
                    OrdoFieldRow(
                      label: l10n.catalogProductName,
                      hint: _serial ? l10n.goodsPhoneHint : l10n.goodsOtherHint,
                      controller: _f.name,
                      focusNode: _f.nameFocus,
                      autofocus: known == null && widget.barcode == null,
                      wide: true,
                      textCapitalization: TextCapitalization.sentences,
                      error: errorOf({GoodsProblem.name}),
                      onChanged: _onName,
                    ),
                    if (_serial)
                      GoodsImeiRow(
                        label: l10n.goodsImei,
                        controller: _f.imei,
                        focusNode: _f.imeiFocus,
                        autofocus: known != null && widget.imei == null,
                        error: errorOf({
                          GoodsProblem.imei,
                          GoodsProblem.imeiTaken,
                        }),
                        onChanged: _vm.clearProblem,
                      )
                    else
                      GoodsQtyRow(
                        value: _qty,
                        onChanged: (v) => setState(() => _qty = v),
                      ),
                  ],
                ),
                if (known == null)
                  GoodsSuggestions(
                    items: state.suggestions,
                    onPick: (v) => setState(() {
                      _pick(v);
                      FocusScope.of(context).nextFocus();
                    }),
                  ),
                const SizedBox(height: OrdoSpacing.md),
                OrdoGroup(
                  children: [
                    if (known == null)
                      GoodsMoneyRow(
                        label: l10n.goodsPrice,
                        controller: _f.price,
                        error: errorOf({GoodsProblem.price}),
                        onChanged: _vm.clearProblem,
                      )
                    else
                      OrdoRow(
                        title: l10n.goodsPrice,
                        trailing: Text(
                          known.salePrice.format(),
                          style: OrdoTypography.head,
                        ),
                      ),
                    if (seesCosts)
                      GoodsMoneyRow(
                        label: l10n.goodsCost,
                        hint: l10n.goodsLater,
                        controller: _f.cost,
                        error: errorOf({GoodsProblem.cost}),
                        onChanged: _vm.clearProblem,
                      ),
                  ],
                ),
                GoodsMoreButton(
                  open: _more,
                  onTap: () => setState(() => _more = !_more),
                ),
                OrdoAnimatedSize(
                  alignment: Alignment.topCenter,
                  child: !_more
                      ? const SizedBox(width: double.infinity)
                      : GoodsDetails(
                          fields: _f,
                          serial: _serial,
                          known: known != null,
                          categoryId: _categoryId,
                          onCategory: (id) => setState(() => _categoryId = id),
                          errorOf: errorOf,
                        ),
                ),
                if (general != null)
                  Padding(
                    padding: const EdgeInsets.all(OrdoSpacing.lg),
                    child: Text(
                      general,
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.danger,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.lg,
                OrdoSpacing.sm,
                OrdoSpacing.lg,
                OrdoSpacing.md,
              ),
              child: OrdoButton(
                label: widget.toStock ? l10n.goodsToStock : l10n.goodsAdd,
                loading: state.busy,
                onPressed: _submit,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
