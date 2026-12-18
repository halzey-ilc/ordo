part of 'product_editor_screen.dart';

// Редактор варианта и поля ниши.

class _VariantEditor extends StatelessWidget {
  const new({
    required this.form,
    required this.fields,
    required this.hasError,
    required this.onRemove,
    required this.onAttributeChanged,
    required this.onBarcode,
  });

  /// Штрихкод введён: заполнить новый товар из общей базы.
  final ValueChanged<String> onBarcode;

  final _VariantForm form;
  final List<CustomField> fields;
  final bool hasError;
  final VoidCallback? onRemove;
  final VoidCallback onAttributeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(OrdoRadii.lg),
        border: Border.all(
          color: hasError ? OrdoColors.danger : const Color(0x00000000),
          width: 1.5,
        ),
      ),
      child: OrdoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: OrdoTextField(
                    label: l10n.catalogVariantName,
                    hint: l10n.catalogVariantNameHint,
                    controller: form.name,
                  ),
                ),
                if (onRemove case final remove?)
                  IconButton(
                    tooltip: l10n.catalogRemoveVariant,
                    onPressed: remove,
                    icon: const Icon(OrdoIcons.close),
                  ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OrdoTextField(
                    label: l10n.catalogProductPrice,
                    controller: form.price,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                  ),
                ),
                const SizedBox(width: OrdoSpacing.sm),
                Expanded(
                  child: OrdoTextField(
                    label: l10n.catalogMinPriceInput,
                    controller: form.minPrice,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                  ),
                ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OrdoTextField(
                    label: l10n.catalogBarcode,
                    controller: form.barcode,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    onSubmitted: onBarcode,
                  ),
                ),
                const SizedBox(width: OrdoSpacing.sm),
                Expanded(
                  child: OrdoTextField(
                    label: l10n.catalogWarrantyInput,
                    controller: form.warranty,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                  ),
                ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.sm),
            OrdoTextField(label: l10n.catalogSku, controller: form.sku),
            for (final field in fields) ...[
              const SizedBox(height: OrdoSpacing.sm),
              _FieldInput(
                field: field,
                attributes: form.attributes,
                onChanged: onAttributeChanged,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ввод кастомного поля. Значение пишется прямо в [attributes].
class _FieldInput extends StatelessWidget {
  const new({
    required this.field,
    required this.attributes,
    required this.onChanged,
  });

  final CustomField field;
  final Map<String, Object?> attributes;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = attributes[field.key];
    switch (field.type) {
      case CustomFieldType.select:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(field.label, style: OrdoTypography.label),
            const SizedBox(height: OrdoSpacing.xs),
            Wrap(
              spacing: OrdoSpacing.sm,
              runSpacing: OrdoSpacing.sm,
              children: [
                for (final option in field.options)
                  OrdoChip(
                    label: option,
                    selected: value == option,
                    onSelected: (on) {
                      attributes[field.key] = on ? option : null;
                      onChanged();
                    },
                  ),
              ],
            ),
          ],
        );
      case CustomFieldType.boolean:
        return OrdoChip(
          label: field.label,
          selected: value == true,
          onSelected: (on) {
            attributes[field.key] = on ? true : null;
            onChanged();
          },
        );
      case CustomFieldType.number || CustomFieldType.percent:
        return _TextFieldInput(
          field: field,
          attributes: attributes,
          numeric: true,
          hint: l10n.catalogOptional,
        );
      case CustomFieldType.text || CustomFieldType.date:
        return _TextFieldInput(
          field: field,
          attributes: attributes,
          numeric: false,
          hint: l10n.catalogOptional,
        );
    }
  }
}

class _TextFieldInput extends StatefulWidget {
  const new({
    required this.field,
    required this.attributes,
    required this.numeric,
    required this.hint,
  });

  final CustomField field;
  final Map<String, Object?> attributes;
  final bool numeric;
  final String hint;

  @override
  State<_TextFieldInput> createState() => _TextFieldInputState();
}

class _TextFieldInputState extends State<_TextFieldInput> {
  late final _controller = TextEditingController(
    text: widget.attributes[widget.field.key]?.toString() ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OrdoTextField(
    label: widget.field.label,
    hint: widget.hint,
    controller: _controller,
    keyboardType: widget.numeric ? TextInputType.number : null,
    inputFormatters: widget.numeric
        ? [FilteringTextInputFormatter.digitsOnly]
        : null,
    onChanged: (text) {
      final trimmed = text.trim();
      widget.attributes[widget.field.key] = trimmed.isEmpty
          ? null
          : widget.numeric
          ? int.tryParse(trimmed)
          : trimmed;
    },
  );
}
