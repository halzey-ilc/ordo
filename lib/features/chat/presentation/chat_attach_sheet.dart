import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_attach_grid.dart';
import 'package:ordo/features/chat/presentation/chat_attach_widgets.dart';
import 'package:ordo/features/chat/presentation/chat_invoice_sheet.dart';
import 'package:ordo/features/market/market.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Что приложили к сообщению.
sealed class ChatAttachment {
  const new();
}

/// Текст в поле ввода: его можно дописать перед отправкой.
final class AttachedText extends ChatAttachment {
  const new(this.text);

  final String text;
}

final class AttachedItem extends ChatAttachment {
  const new(this.item);

  final ChatItem item;
}

final class AttachedPhotos extends ChatAttachment {
  const new(this.photos, this.caption);

  final List<Uint8List> photos;
  final String caption;
}

final class AttachedFile extends ChatAttachment {
  const new(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

final class AttachedInvoice extends ChatAttachment {
  const new(this.invoice);

  final ChatItem invoice;
}

final class AttachedPassport extends ChatAttachment {
  const new(this.passport);

  final ChatPassport passport;
}

/// Вложения: фото с подписью, товар, бронь, файл, точка, счёт, контакт
/// клиента, паспорт телефона. Покупателю ([chat].iAmBuyer) — фото и файл.
Future<ChatAttachment?> showAttachSheet(
  BuildContext context, {
  required ChatSummary chat,
  VoidCallback? onOffer,
}) => showOrdoSheet<ChatAttachment>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: OrdoColors.surface,
  shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
  builder: (_) => _AttachSheet(chat: chat, onOffer: onOffer),
);

class _AttachSheet extends ConsumerStatefulWidget {
  const new({required this.chat, required this.onOffer});

  final ChatSummary chat;
  final VoidCallback? onOffer;

  @override
  ConsumerState<_AttachSheet> createState() => _AttachSheetState();
}

class _AttachSheetState extends ConsumerState<_AttachSheet> {
  /// Больше за раз не шлём: на слабой сети альбом уходил бы минутами.
  static const _maxPhotos = 10;

  /// Порциями: в галерее бывают десятки тысяч снимков.
  static const _page = 60;

  DeviceGallery get _device => ref.read(deviceGalleryProvider);

  final _caption = TextEditingController();
  final _scroll = ScrollController();

  /// Снятое и выбранное в системном окне: стоит первым в сетке.
  final _shots = <AttachPhoto>[];
  final _picked = <AttachPhoto>[];
  var _gallery = const <AttachPhoto>[];
  var _albums = const <GalleryAlbum>[];
  GalleryAlbum? _album;
  bool? _access;
  bool _loading = false;
  bool _sending = false;

  /// Сетку листают: она занимает место действий.
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    unawaited(_open());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _caption.dispose();
    super.dispose();
  }

  void _onScroll() {
    final expanded = _scroll.offset > OrdoSpacing.sm;
    if (expanded != _expanded) setState(() => _expanded = expanded);
  }

  Future<void> _open() async {
    final access = await _device.open();
    if (!mounted) return;
    setState(() => _access = access);
    if (!access) return;
    final albums = await _device.albums();
    if (!mounted || albums.isEmpty) return;
    _albums = albums;
    await _show(albums.first);
  }

  Future<void> _show(GalleryAlbum album) async {
    setState(() {
      _album = album;
      _gallery = const [];
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    await _more();
  }

  Future<void> _more() async {
    final album = _album;
    if (album == null || _loading || _gallery.length >= album.count) return;
    _loading = true;
    final from = _gallery.length;
    final next = await _device.photos(album.id, from, from + _page);
    _loading = false;
    if (!mounted) return;
    // Пока читали, человек мог открыть другой альбом.
    if (album != _album) return await _more();
    if (next.isEmpty) return;
    setState(
      () => _gallery = [..._gallery, for (final p in next) GalleryShot(p)],
    );
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void _toggle(AttachPhoto photo) {
    if (_picked.contains(photo)) {
      setState(() => _picked.remove(photo));
    } else if (_picked.length == _maxPhotos) {
      _say(AppLocalizations.of(context).chatAttachMax(_maxPhotos));
    } else {
      setState(() => _picked.add(photo));
    }
  }

  Future<void> _camera() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80,
      requestFullMetadata: false,
    );
    if (file != null) await _add([file]);
  }

  /// Системное окно: в нём поиск, облако и все папки, доступ не нужен.
  Future<void> _system() async => await _add(
    await ImagePicker().pickMultiImage(
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80,
      requestFullMetadata: false,
    ),
  );

  Future<void> _add(List<XFile> files) async {
    final free = _maxPhotos - _picked.length;
    final shots = [
      for (final f in files.take(free)) CameraShot(await f.readAsBytes()),
    ];
    if (!mounted || shots.isEmpty) return;
    setState(() {
      _shots.insertAll(0, shots);
      _picked.addAll(shots);
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final bytes = <Uint8List>[];
    for (final photo in _picked) {
      final data = switch (photo) {
        CameraShot(:final bytes) => bytes,
        GalleryShot(:final photo) => await _device.forSending(photo),
      };
      if (!mounted) return;
      if (data == null) {
        // Молча отправить меньше, чем отметили, нельзя.
        setState(() {
          _sending = false;
          _picked.remove(photo);
        });
        return _say(AppLocalizations.of(context).chatAttachFailed);
      }
      bytes.add(data);
    }
    _close(AttachedPhotos(bytes, _caption.text));
  }

  Future<void> _pickAlbum() async {
    final album = await showOrdoSheet<GalleryAlbum>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AttachAlbums(albums: _albums, current: _album),
    );
    if (album != null && mounted) await _show(album);
  }

  void _close(ChatAttachment attachment) =>
      Navigator.of(context).pop(attachment);

  Future<void> _pickItem() async {
    final variant = await showVariantPicker(context);
    if (variant == null || !mounted) return;
    _close(
      AttachedItem(
        ChatItem(
          title: variant.title,
          price: variant.salePrice,
          photoPath: variant.photoPath,
        ),
      ),
    );
  }

  Future<void> _pickOrder(String orgId) async {
    final l10n = AppLocalizations.of(context);
    final text = await showOrdoSheet<String>(
      context: context,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
      builder: (_) => AttachOrderPicker(orgId: orgId, l10n: l10n),
    );
    if (text != null && mounted) _close(AttachedText(text));
  }

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context);
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'xlsx', 'docx', 'csv', 'txt', 'png'],
    );
    if (files.isEmpty || !mounted) return;
    final bytes = await files.first.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 20 * 1024 * 1024) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.chatFileTooBig)));
      return;
    }
    _close(AttachedFile(files.first.name, bytes));
  }

  Future<void> _pickInvoice() async {
    final invoice = await showInvoiceSheet(context);
    if (invoice != null && mounted) _close(AttachedInvoice(invoice));
  }

  Future<void> _pickPassport() async {
    final l10n = AppLocalizations.of(context);
    final passport = await Navigator.of(context).push<ItemPassport>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PassportScreen(attachLabel: l10n.chatPassportAttach),
      ),
    );
    if (passport == null || !mounted) return;
    _close(
      AttachedPassport(
        ChatPassport(
          title: [?passport.productName, ?passport.variantName].join(' '),
          imei: passport.imeiMasked ?? '',
          lines: passportFacts(context, passport),
        ),
      ),
    );
  }

  Future<void> _pickContact() async {
    final l10n = AppLocalizations.of(context);
    final customer = await showCustomerSheet(context, null);
    if (customer == null || !mounted) return;
    final phone = customer.phone;
    if (phone == null || phone.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.chatNoPhone)));
      return;
    }
    _close(AttachedText(l10n.chatAttachContactText(customer.name, phone)));
  }

  List<Widget> _actions(AppLocalizations l10n) {
    final place = ref.watch(currentLocationProvider);
    final staff = !widget.chat.iAmBuyer;
    return [
      AttachTile(
        icon: OrdoIcons.photoLibraryOutlined,
        label: l10n.chatAttachGallery,
        color: OrdoColors.tileBlue,
        iconColor: OrdoColors.onTileBlue,
        onTap: _system,
      ),
      if (staff)
        AttachTile(
          icon: OrdoIcons.smartphone,
          label: l10n.chatAttachProduct,
          onTap: _pickItem,
        ),
      if (staff && place != null)
        AttachTile(
          icon: OrdoIcons.shoppingBagOutlined,
          label: l10n.chatAttachOrder,
          color: OrdoColors.warningContainer,
          iconColor: OrdoColors.warning,
          onTap: () => _pickOrder(place.orgId),
        ),
      AttachTile(
        icon: OrdoIcons.descriptionOutlined,
        label: l10n.chatAttachFile,
        color: OrdoColors.tileViolet,
        iconColor: OrdoColors.onTileViolet,
        onTap: _pickFile,
      ),
      if (staff && place != null)
        AttachTile(
          icon: OrdoIcons.placeOutlined,
          label: l10n.chatAttachPlace,
          color: OrdoColors.dangerContainer,
          iconColor: OrdoColors.danger,
          onTap: () =>
              _close(AttachedText(l10n.chatAttachPlaceText(place.name))),
        ),
      if (staff) ...[
        AttachTile(
          icon: OrdoIcons.requestQuoteOutlined,
          label: l10n.chatAttachInvoice,
          color: OrdoColors.successContainer,
          iconColor: OrdoColors.success,
          onTap: _pickInvoice,
        ),
        AttachTile(
          icon: OrdoIcons.personOutline,
          label: l10n.chatAttachContact,
          color: OrdoColors.offlineContainer,
          iconColor: OrdoColors.offline,
          onTap: _pickContact,
        ),
        AttachTile(
          icon: OrdoIcons.verifiedUserOutlined,
          label: l10n.chatAttachPassport,
          color: OrdoColors.offlineContainer,
          iconColor: OrdoColors.offline,
          onTap: _pickPassport,
        ),
      ],
      if (widget.onOffer case final offer?)
        AttachTile(
          icon: OrdoIcons.handshakeOutlined,
          label: l10n.chatAttachOffer,
          color: OrdoColors.successContainer,
          iconColor: OrdoColors.success,
          onTap: () {
            Navigator.of(context).pop();
            offer();
          },
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final actions = _actions(l10n);
    final photos = [..._shots, ..._gallery];
    // Без доступа и снимков хватает одного ряда: камера и «Открыть доступ».
    final rows = photos.length + (_access == false ? 2 : 1) > 3 ? 2 : 1;
    final shown = _expanded && keyboard == 0 ? 4 : rows;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AttachHeader(
              title: _picked.isEmpty
                  ? l10n.chatAttach
                  : l10n.chatAttachSelected(_picked.length),
              onCancel: () => Navigator.of(context).pop(),
              onAlbum: _albums.length > 1 ? _pickAlbum : null,
            ),
            Flexible(
              // Ширина шторки, а не экрана: на планшете она уже.
              child: LayoutBuilder(
                builder: (context, box) => AnimatedContainer(
                  duration: OrdoMotion.of(context, OrdoMotion.base),
                  curve: OrdoMotion.curve,
                  height:
                      (box.maxWidth - OrdoSpacing.sm * 2) /
                      AttachPhotoGrid.columns *
                      shown,
                  child: AttachPhotoGrid(
                    photos: photos,
                    picked: _picked,
                    access: _access,
                    controller: _scroll,
                    onCamera: _camera,
                    onAccess: () => unawaited(_device.openSettings()),
                    onToggle: _toggle,
                    onMore: () => unawaited(_more()),
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: OrdoMotion.of(context, OrdoMotion.base),
              curve: OrdoMotion.curve,
              alignment: Alignment.topCenter,
              child: _expanded || keyboard > 0
                  ? const SizedBox(width: double.infinity)
                  : AttachActions(actions),
            ),
            if (_picked.isNotEmpty)
              AttachCaptionBar(
                controller: _caption,
                count: _picked.length,
                sending: _sending,
                onSend: () => unawaited(_send()),
              ),
          ],
        ),
      ),
    );
  }
}
