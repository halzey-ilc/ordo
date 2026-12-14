import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Цвета одной переписки: фон, свои и чужие пузыри, текст на них.
///
/// Готовые наборы ниже — темы чата, из которых человек выбирает. Каждая
/// пара «текст на фоне» проверена тестом на контраст 4.5:1.
@immutable
final class ChatPalette {
  const new({
    required this.background,
    required this.backgroundEnd,
    required this.pattern,
    required this.bar,
    required this.line,
    required this.mine,
    required this.mineEnd,
    required this.other,
    required this.text,
    required this.dim,
    required this.action,
    required this.field,
    this.dark = false,
  });

  /// Фон переписки мягко переходит сверху вниз.
  final Color background;
  final Color backgroundEnd;

  /// Рисунок на фоне.
  final Color pattern;

  /// Шапка и полоса ввода.
  final Color bar;
  final Color line;

  /// Свой пузырь: переход по диагонали.
  final Color mine;
  final Color mineEnd;
  final Color other;
  final Color text;

  /// Время, галочки, подписи.
  final Color dim;

  /// Ссылки, прочитанные галочки, кнопки.
  final Color action;
  final Color field;

  /// Тёмная тема: значки состояния сверху экрана светлые.
  final bool dark;

  LinearGradient get backdrop => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [background, backgroundEnd],
  );

  LinearGradient get mineGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mine, mineEnd],
  );

  static const mint = ChatPalette(
    background: Color(0xFFEEF5F0),
    backgroundEnd: Color(0xFFDFECE5),
    pattern: Color(0xFFCFE1D7),
    bar: Color(0xFFFCFDFB),
    line: Color(0xFFE1EAE4),
    mine: Color(0xFFD3F1E3),
    mineEnd: Color(0xFFBFE7D5),
    other: OrdoColors.surface,
    text: OrdoColors.graphite,
    dim: Color(0xFF4D645D),
    action: OrdoColors.primary,
    field: Color(0xFFEFF4F0),
  );

  static const sky = ChatPalette(
    background: Color(0xFFEFF5FC),
    backgroundEnd: Color(0xFFDCE8F7),
    pattern: Color(0xFFCADBF0),
    bar: Color(0xFFFBFDFF),
    line: Color(0xFFE0E9F4),
    mine: Color(0xFFD5E7FF),
    mineEnd: Color(0xFFBFD9FB),
    other: OrdoColors.surface,
    text: Color(0xFF17212E),
    dim: Color(0xFF46586F),
    action: Color(0xFF1B5AA3),
    field: Color(0xFFEDF3FA),
  );

  static const lavender = ChatPalette(
    background: Color(0xFFF4F1FC),
    backgroundEnd: Color(0xFFE6E0F6),
    pattern: Color(0xFFD7CFEE),
    bar: Color(0xFFFDFCFF),
    line: Color(0xFFE8E3F4),
    mine: Color(0xFFE5DCFF),
    mineEnd: Color(0xFFD4C8FB),
    other: OrdoColors.surface,
    text: Color(0xFF221C33),
    dim: Color(0xFF5A5273),
    action: Color(0xFF583BAF),
    field: Color(0xFFF2EFFA),
  );

  static const rose = ChatPalette(
    background: Color(0xFFFDF3F4),
    backgroundEnd: Color(0xFFF8E3E7),
    pattern: Color(0xFFF0D0D7),
    bar: Color(0xFFFFFCFC),
    line: Color(0xFFF3E3E6),
    mine: Color(0xFFFFE0E6),
    mineEnd: Color(0xFFFBCDD7),
    other: OrdoColors.surface,
    text: Color(0xFF2E1A1F),
    dim: Color(0xFF6E5057),
    action: Color(0xFFA42E4A),
    field: Color(0xFFFAF0F2),
  );

  static const apricot = ChatPalette(
    background: Color(0xFFFEF6EC),
    backgroundEnd: Color(0xFFFAE8D5),
    pattern: Color(0xFFF2D8BB),
    bar: Color(0xFFFFFDFA),
    line: Color(0xFFF2E7DA),
    mine: Color(0xFFFFE7CA),
    mineEnd: Color(0xFFFDD8AE),
    other: OrdoColors.surface,
    text: Color(0xFF2B2013),
    dim: Color(0xFF695542),
    action: Color(0xFF8F480A),
    field: Color(0xFFFBF3E9),
  );

  static const sand = ChatPalette(
    background: OrdoColors.background,
    backgroundEnd: Color(0xFFE9E6DD),
    pattern: Color(0xFFDBD6C9),
    bar: Color(0xFFFDFCFA),
    line: Color(0xFFE8E5DC),
    mine: Color(0xFFECE5D5),
    mineEnd: Color(0xFFDFD6C1),
    other: OrdoColors.surface,
    text: OrdoColors.graphite,
    dim: Color(0xFF5D584C),
    action: Color(0xFF5E4A22),
    field: Color(0xFFF2F0EA),
  );

  static const night = ChatPalette(
    background: Color(0xFF101C22),
    backgroundEnd: Color(0xFF0A1318),
    pattern: Color(0xFF1B2B33),
    bar: Color(0xFF152229),
    line: Color(0xFF22333B),
    mine: Color(0xFF1F5C57),
    mineEnd: Color(0xFF174947),
    other: Color(0xFF1D2C34),
    text: Color(0xFFE9F1F1),
    dim: Color(0xFFC4D5D7),
    action: Color(0xFF86DCCB),
    field: Color(0xFF1E2E36),
    dark: true,
  );

  /// Инкогнито — «лунная ночь». Ни одна обычная тема так не выглядит:
  /// секретный чат не спутать, даже мельком взглянув на экран.
  static const moon = ChatPalette(
    background: Color(0xFF211B3A),
    backgroundEnd: Color(0xFF100D1E),
    pattern: Color(0xFF3A3160),
    bar: Color(0xFF1C1731),
    line: Color(0xFF2F284B),
    mine: Color(0xFF57448F),
    mineEnd: Color(0xFF433472),
    other: Color(0xFF2A2442),
    text: Color(0xFFF2EEFD),
    dim: Color(0xFFCABFE6),
    action: Color(0xFFCBBBFF),
    field: Color(0xFF2A2442),
    dark: true,
  );

  /// Время и галочки поверх фото и видео: всегда белые, под ними тёмная
  /// капсула.
  static const onMedia = ChatPalette(
    background: OrdoColors.night,
    backgroundEnd: OrdoColors.night,
    pattern: OrdoColors.night,
    bar: OrdoColors.night,
    line: OrdoColors.night,
    mine: OrdoColors.night,
    mineEnd: OrdoColors.night,
    other: OrdoColors.night,
    text: OrdoColors.onGraphite,
    dim: OrdoColors.onGraphite,
    action: OrdoColors.onGraphite,
    field: OrdoColors.night,
    dark: true,
  );
}
