#!/usr/bin/env python3
"""Собирает шрифт иконок Ordo из контуров макета.

Иконки в макете — линии в сетке 24x24 со скруглёнными концами. Шрифт нужен,
чтобы обычный виджет Icon рисовал их без новых пакетов. Запуск из корня:
python3 tool/build_icons.py (только стандартная библиотека).
"""
import math
import re
import struct

EM, K, STROKE = 960, 40, 1.75
C = lambda x, y, r: f"M{x-r} {y}a{r} {r} 0 1 0 {2*r} 0a{r} {r} 0 1 0 {-2*r} 0z"


def R(x, y, w, h, r):
    return (f"M{x+r} {y}h{w-2*r}a{r} {r} 0 0 1 {r} {r}v{h-2*r}a{r} {r} 0 0 1 {-r} {r}"
            f"h{-(w-2*r)}a{r} {r} 0 0 1 {-r} {-r}v{-(h-2*r)}a{r} {r} 0 0 1 {r} {-r}z")


# имя: контур; (контур, толщина); ('fill', контур)
HOME = "M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-5v-6h-4v6H5a1 1 0 0 1-1-1z"
BOX = "M4 7l8-4 8 4v10l-8 4-8-4zM4 7l8 4 8-4M12 11v10"
CHAT = "M4 5h16v11H9l-5 4z"
CARD = R(3, 6, 18, 13, 3) + "M3 10h18"
STORE = "M4 9l1.5-5h13L20 9M4 9h16v11H4zM9 20v-6h6v6"
BAG = "M5 8h14l-1 12H6zM9 8V6a3 3 0 0 1 6 0v2"
PHONE = R(6, 2.5, 12, 19, 3.2) + "M10.5 5.3h3"
PEOPLE = C(9, 8, 3.6) + "M2.5 20c.6-3.600 3.200-5.600 6.500-5.600s5.900 2 6.500 5.600M16 4.700a3.400 3.400 0 0 1 0 6.600M18.500 15.200c1.700.8 2.700 2.400 3 4.800"
PERSON = C(12, 8, 4) + "M4 21c1-4 4-6 8-6s7 2 8 6"
CAMERA = "M2.500 9a2 2 0 0 1 2-2h3l2-3h5l2 3h3a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2h-15a2 2 0 0 1-2-2z" + C(12, 13, 3.7)
DOC = "M6 2.500h8l5 5v14H6zM14 2.500v5h5"
RECEIPT = "M5 3l2.300 1.600L9.700 3 12 4.600 14.300 3l2.400 1.600L19 3v18l-2.300-1.600-2.400 1.600-2.300-1.600L9.700 21l-2.400-1.600L5 21zM9 9h6M9 13.500h6"
LOCK = R(4.5, 10.5, 15, 10.5, 2.5) + "M8 10.500V7.500a4 4 0 0 1 8 0v3"
CLOCK = C(12, 12, 8.5) + "M12 7.500v4.800l3.200 2"
SHIELD = "M12 2.800l7.500 2.800v6c0 4.800-3.100 8-7.500 9.800-4.400-1.800-7.500-5-7.500-9.800v-6z"
SCAN = ("M4 8V5h3M17 5h3v3M20 16v3h-3M7 19H4v-3M7 12h10", 2.3)
SWAP = "M4 8.500h15M15.500 5l3.500 3.500L15.500 12M20 15.500H5M8.500 12L5 15.500 8.500 19"
CALL = "M5 3h4l2 5-2.500 1.500a11 11 0 0 0 6 6L16 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 5a2 2 0 0 1 2-2z"
BARS = ("M5 19V11M12 19V5M19 19v-6", 2.5)
TRASH = "M4 6.500h16M9 6.500V4h6v2.500M6 6.500l1 14h10l1-14M10 10.500v6M14 10.500v6"
PIN = "M12 22s7-7.600 7-13a7 7 0 0 0-14 0c0 5.400 7 13 7 13z" + C(12, 9, 2.5)
COPY = R(8.5, 8.5, 12, 12, 2.5) + "M15.500 8.500V6a2.500 2.500 0 0 0-2.500-2.500H6A2.500 2.500 0 0 0 3.500 6v7A2.500 2.500 0 0 0 6 15.500h2.500"
TABLE = R(3.5, 4, 17, 16, 3) + "M3.500 9.500h17M3.500 14.700h17M10 9.500V20"
CHECK = ("M5 12.500l4.800 4.800L19.500 7", 2.4)
SEND = "M21 3.500L3 11l6.200 2.800L12 20.500zM21 3.500L9.200 13.800"
CLOUD_OFF = "M8.500 6.600A6 6 0 0 1 18 10a4.500 4.500 0 0 1 2.600 7.600M16.500 19H7a5 5 0 0 1-1-9.900M4 4l16 16"
UNDO = "M8.500 5L4 9.500 8.500 14M4 9.500h10a5.500 5.500 0 0 1 0 11h-3"
TIMER = C(12, 13.5, 7.5) + "M12 9.500v4l2.500 1.600M9.500 2.500h5"
HAND = "M3 8l4-2 5 2.200L17 6l4 2v7l-2.500 1M3 8v7l2.500 1 5 4.300c1 .7 2 .5 2.700-.3l5-4M12 8.200L9 12c1.600 1.500 3.300 1.200 4.500 0l5 4.500"
TRUCK = "M2.500 6h11.500v11H2.500zM14 10h4l3.500 3.500V17H14" + C(7, 18, 2) + C(17.5, 18, 2)

ICONS = {
    'chevron_left': ("M14.800 4.800L7.600 12l7.200 7.200", 2.5),
    'chevron_right': ("M9.200 4.800l7.200 7.200-7.200 7.200", 2.2),
    'expand_more': ("M5 9l7 7 7-7", 2.2), 'expand_less': ("M5 15l7-7 7 7", 2.2),
    'arrow_back': ("M14.800 4.800L7.600 12l7.200 7.200", 2.5),
    'arrow_back_ios_new': ("M14.800 4.800L7.600 12l7.200 7.200", 2.5),
    'arrow_upward': ("M12 20V4.500M5.500 11L12 4.500l6.500 6.500", 2.2),
    'inventory_2_outlined': BOX, 'inventory_2': ('fill', "M4 8.300l7.200 3.600v9.300L4 17.500zM20 8.300l-7.200 3.600v9.300L20 17.500zM12 2.800l7.400 3.700L12 10.200 4.600 6.500z"),
    'close': ("M6 6l12 12M18 6L6 18", 2.4), 'add': ("M12 5v14M5 12h14", 2.2), 'remove': ("M5 12h14", 2.2),
    'smartphone': PHONE, 'smartphone_outlined': PHONE,
    'qr_code_scanner': SCAN, 'document_scanner_outlined': "M4 8V5h3M17 5h3v3M20 16v3h-3M7 19H4v-3M8.500 9.500h7M8.500 14.500h4.500",
    'storefront_outlined': STORE, 'search': (C(11, 11, 7) + "M20.500 20.500l-4.500-4.500", 2.3),
    'shopping_bag_outlined': BAG, 'shopping_basket_outlined': BAG, 'shopping_bag': ('fill', "M5 8h3V6a4 4 0 0 1 8 0v2h3l-1 13H6zM9.800 8h4.400V6a2.200 2.200 0 0 0-4.400 0z"),
    'receipt_long_outlined': RECEIPT, 'request_quote_outlined': DOC + "M9 12h6M9 16h4",
    'photo_camera_outlined': CAMERA, 'cameraswitch_outlined': "M4 11a8 8 0 0 1 14-4.500l2 2M20 4v4.500h-4.500M20 13a8 8 0 0 1-14 4.500l-2-2M4 20v-4.500h4.500",
    'check': CHECK, 'done': CHECK, 'done_all': ("M2 12.500l4.500 4.500L15.500 7M11 15.800l1.400 1.400L22 7", 2),
    'show_chart': ("M3 12h4l3-7 4 14 3-7h4", 2.2),
    'check_circle': ('fill', C(12, 12, 9.5), "M7.500 12.300l3.100 3.100 6-6.600"),
    'chat_bubble_outline': CHAT, 'chat_outlined': CHAT, 'chat_bubble': ('fill', "M4 4.500h16a1 1 0 0 1 1 1V16a1 1 0 0 1-1 1H9.500L4.600 21A1 1 0 0 1 3 20.200V5.500a1 1 0 0 1 1-1z"),
    'table_chart_outlined': TABLE, 'lock_outline': LOCK, 'lock_clock_outlined': LOCK + "M12 14v2.500l1.500 1",
    'delete_outline': TRASH, 'verified_user_outlined': SHIELD + "M8.500 11.800l2.500 2.500 4.500-4.800", 'shield_outlined': SHIELD,
    'verified_outlined': C(12, 12, 9) + "M8 12.300l2.800 2.800 5.400-5.800",
    'swap_horiz': SWAP, 'swap_horiz_rounded': SWAP,
    'priority_high': ("M12 4.500v9.500M12 19v.2", 2.8),
    'photo_library_outlined': R(3, 4, 18, 16, 3) + C(9, 10, 2) + "M21 16l-5-5-9 9", 'image_outlined': R(3, 4, 18, 16, 3) + C(9, 10, 2) + "M21 16l-5-5-9 9",
    'person_outline': PERSON, 'person': ('fill', C(12, 7.8, 4.4) + "M3.500 21c.6-4.600 4-7 8.500-7s7.900 2.400 8.500 7z"),
    'headphones_outlined': "M4 15v-2.500a8 8 0 0 1 16 0V15" + R(3, 14, 4.5, 6.5, 2) + R(16.5, 14, 4.5, 6.5, 2),
    'group_outlined': PEOPLE, 'groups_outlined': PEOPLE,
    'fact_check_outlined': R(3.5, 4, 17, 16, 3) + "M7 10l1.500 1.500L11 9M14 10h3M7 15.500l1.500 1.500L11 14.500M14 15.500h3",
    'timer_outlined': TIMER, 'schedule': CLOCK, 'history': "M4 5v4.500h4.500M4.300 9.500a8.500 8.500 0 1 1-.6 4.500M12 8v4.500l3 1.800", 'history_outlined': "M4 5v4.500h4.500M4.300 9.500a8.500 8.500 0 1 1-.6 4.500M12 8v4.500l3 1.800",
    'place_outlined': PIN, 'payments_outlined': CARD + "M7 15h4",
    'move_to_inbox_outlined': "M12 3v9.500M8 9l4 4 4-4M4 13.500V18a2.500 2.500 0 0 0 2.500 2.500h11A2.500 2.500 0 0 0 20 18v-4.500",
    'mic_none': R(8.5, 2.5, 7, 12, 3.5) + "M5.500 11.500a6.500 6.500 0 0 0 13 0M12 18v3.500",
    'home_outlined': HOME, 'home': ('fill', HOME), 'handshake_outlined': HAND,
    'flashlight_on': "M7 2.500h10v5l-3 4v10h-4v-10l-3-4zM7 6.500h10M12 14.500v.2", 'flashlight_off': "M7 2.500h10v5l-3 4v10h-4v-10l-3-4zM7 6.500h10",
    'error_outline': C(12, 12, 9) + "M12 7.500v5.500M12 16.300v.2",
    'edit_outlined': "M4 20l1.200-4.800L16.500 4a2.300 2.300 0 0 1 3.400 3.400L8.800 18.800zM14.500 6l3.500 3.500",
    'description_outlined': DOC + "M9 12.500h6M9 16.500h6", 'copy_outlined': COPY, 'circle_outlined': C(12, 12, 9), 'radio_button_unchecked': C(12, 12, 9),
    'call_outlined': CALL, 'bar_chart': BARS, 'bar_chart_rounded': BARS,
    'account_balance_wallet_outlined': CARD, 'account_balance_wallet': ('fill', "M6 5.500h12a3 3 0 0 1 3 3v.7H3v-.7a3 3 0 0 1 3-3zM3 11h18v5.500a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3z"),
    'widgets_outlined': R(4, 4, 7, 7, 2) + R(13, 4, 7, 7, 2) + R(4, 13, 7, 7, 2) + R(13, 13, 7, 7, 2),
    'grid_view_rounded': ('fill', R(3.5, 3.5, 7.7, 7.7, 2.2) + R(12.8, 3.5, 7.7, 7.7, 2.2) + R(3.5, 12.8, 7.7, 7.7, 2.2) + R(12.8, 12.8, 7.7, 7.7, 2.2)),
    'grid_view_outlined': R(4, 4, 7, 7, 2) + R(13, 4, 7, 7, 2) + R(4, 13, 7, 7, 2) + R(13, 13, 7, 7, 2),
    'videocam_outlined': R(2.5, 6, 13, 12, 3) + "M15.500 10.500l6-3v9l-6-3",
    'upload_file_outlined': DOC + "M12 18v-6M9.500 14l2.500-2.500 2.500 2.500", 'undo': UNDO, 'reply': UNDO,
    'tune': "M4 7h9M18 7h2M4 17h2M11 17h9" + C(15.5, 7, 2.5) + C(8.5, 17, 2.5),
    'stop': ('fill', R(6, 6, 12, 12, 2.5)), 'pause': ('fill', R(6, 5, 4, 14, 1.5) + R(14, 5, 4, 14, 1.5)),
    'play_arrow': ('fill', "M7 4.800a1 1 0 0 1 1.500-.9l11 7.200a1 1 0 0 1 0 1.700l-11 7.200a1 1 0 0 1-1.500-.9z"), 'play_arrow_rounded': ('fill', "M7 4.800a1 1 0 0 1 1.500-.9l11 7.200a1 1 0 0 1 0 1.700l-11 7.200a1 1 0 0 1-1.500-.9z"),
    'settings_outlined': C(12, 12, 3.2) + "M12 2.500v3M12 18.500v3M2.500 12h3M18.500 12h3M5.300 5.300l2.100 2.100M16.600 16.600l2.100 2.100M5.300 18.700l2.100-2.100M16.600 7.400l2.100-2.100",
    'send_outlined': SEND, 'remove_circle_outline': C(12, 12, 9) + "M8 12h8", 'add_circle_outline': C(12, 12, 9) + "M8 12h8M12 8v8",
    'push_pin_outlined': "M9 3h6l-1 6 3.500 3.500H6.500L10 9zM12 12.500V21",
    'person_add_alt_outlined': C(10, 8, 4) + "M3 20c.8-3.500 3.500-6 7-6M18 14v6M15 17h6", 'person_add_alt_1_outlined': C(10, 8, 4) + "M3 20c.8-3.500 3.500-6 7-6M18 14v6M15 17h6", 'group_add_outlined': C(10, 8, 4) + "M3 20c.8-3.500 3.500-6 7-6M18 14v6M15 17h6",
    'percent': ("M19 5L5 19" + C(7, 7, 2) + C(17, 17, 2), 2.3),
    'pending_actions_outlined': CLOCK, 'open_in_full': ("M14 4h6v6M20 4l-7 7M10 20H4v-6M4 20l7-7", 2.2), 'close_fullscreen': ("M20 10h-6V4M14 10l6.500-6.500M4 14h6v6M10 14l-6.500 6.500", 2.2),
    'more_horiz': ('fill', C(5, 12, 1.9) + C(12, 12, 1.9) + C(19, 12, 1.9)),
    'logout': "M10 4H6.500A2.500 2.500 0 0 0 4 6.500v11A2.500 2.500 0 0 0 6.500 20H10M9.500 12H20M16 8l4 4-4 4",
    'local_shipping_outlined': TRUCK, 'local_offer_outlined': "M3.500 4.500a1 1 0 0 1 1-1H12l8.500 8.500-8.500 8.500L3.500 12z" + C(8, 8, 1.4),
    'ios_share': "M12 15V3M7 8l5-5 5 5M5 12v7a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-7",
    'graphic_eq': ("M4 10v4M9 6v12M14 9v6M19 4v16", 2.3), 'gavel_outlined': "M10.500 3.500l7 7-4 4-7-7zM9.500 12L3.500 18l2.200 2.200 6-6M13 20.500h7",
    'edit_square': "M12 4H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-6M17.500 3.500a2.100 2.100 0 0 1 3 3L12 15l-4 1 1-4z",
    'cloud_off': CLOUD_OFF, 'cloud_off_outlined': CLOUD_OFF, 'circle': ('fill', C(12, 12, 9.5)),
    'checkroom': "M12 8.500V7.300a2.300 2.300 0 1 0-2.300-2.300M12 8.500l9 7.500a1.500 1.500 0 0 1-1 2.700H4A1.500 1.500 0 0 1 3 16z",
    'campaign_outlined': "M3 10v4l11 5V5zM17.500 9a4 4 0 0 1 0 6", 'bubble_chart_outlined': C(8, 9, 4.5) + C(17, 7, 2.5) + C(15.5, 16, 3.8),
    'attach_file': "M20 11.500l-8.200 8.200a5 5 0 0 1-7.100-7.100l8.500-8.500a3.300 3.300 0 0 1 4.700 4.700l-8.500 8.500a1.700 1.700 0 0 1-2.400-2.400l7.800-7.800",
    'archive_outlined': R(3, 4, 18, 5, 1.5) + "M5 9v9a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V9M10 13h4",
    'north_east': ("M7 17L17 7M8 7h9v9", 2.3),
    # Чаты: отметки на сообщениях и оформление.
    'favorite': ('fill', "M12 20.300C7.500 16.700 3.200 13.200 3.200 8.900 3.200 6.200 5.300 4.200 7.800 4.200 9.500 4.200 11.100 5.100 12 6.600 12.900 5.100 14.500 4.200 16.200 4.200 18.700 4.200 20.800 6.200 20.800 8.900 20.800 13.200 16.500 16.700 12 20.300z"), 'favorite_border': "M12 20.300C7.500 16.700 3.200 13.200 3.200 8.900 3.200 6.200 5.300 4.200 7.800 4.200 9.500 4.200 11.100 5.100 12 6.600 12.900 5.100 14.500 4.200 16.200 4.200 18.700 4.200 20.800 6.200 20.800 8.900 20.800 13.200 16.500 16.700 12 20.300z",
    'thumb_up_outlined': "M7.500 10.500V20H4.500a1 1 0 0 1-1-1v-7.500a1 1 0 0 1 1-1zM7.500 10.500L11.500 3a2.300 2.300 0 0 1 2.500 2.500L13.500 9h5a2 2 0 0 1 2 2.300l-1.200 7A2 2 0 0 1 17.300 20H7.500",
    'local_fire': "M12 21a6.800 6.800 0 0 0 6.800-6.800C18.800 10 15.500 8.500 14.500 3 11 4.800 10.200 7.800 10.400 10.200 9.300 9.800 8.600 8.900 8.300 7.800 6.300 9.600 5.200 11.800 5.200 14.200A6.800 6.800 0 0 0 12 21zM12 21a3 3 0 0 0 3-3c0-1.800-1.600-2.600-2.600-4.500C10.600 14.800 9 16 9 18a3 3 0 0 0 3 3",
    'sentiment_smile': C(12, 12, 9) + "M7.800 13.500C9 16.800 15 16.800 16.200 13.500M9 9.200v.5M15 9.200v.5",
    'help_outline': C(12, 12, 9) + "M9.300 9.500C9.300 6.400 14.700 6.400 14.700 9.500 14.700 11.500 12 11.500 12 13.800M12 16.600v.2",
    'palette_outlined': "M12 3a9 9 0 0 0 0 18c1.500 0 2.200-1 2-2.200-.3-1.700.8-2.800 2.400-2.800H18a3 3 0 0 0 3-3C21 6.800 17 3 12 3z" + C(7.5, 12, 0.9) + C(10, 7.800, 0.9) + C(15, 7.800, 0.9),
    'notifications_outlined': "M6 10a6 6 0 0 1 12 0v4l2 3.500H4L6 14zM10 20.500h4",
    'notifications_off_outlined': "M7 6.800A6 6 0 0 1 18 10v4l1 1.800M6 10.500V14l-2 3.500h13M10 20.500h4M4 3.500l16.500 17",
    'alternate_email': C(12, 12, 3.8) + "M15.800 8.500v5C15.800 17 21 16.500 21 12A9 9 0 1 0 16.500 19.800",
    'dark_mode_outlined': "M20 14.500A8.500 8.500 0 1 1 10 3.800 7 7 0 0 0 20 14.500z",
    'dark_mode': ('fill', "M20 14.500A8.500 8.500 0 1 1 10 3.800 7 7 0 0 0 20 14.500z"),
    'star': ('fill', "M12 2.800l2.800 6 6.500.8-4.800 4.500 1.300 6.500L12 17.300l-5.800 3.300 1.300-6.500L2.700 9.600l6.500-.8z"),
    'whatsapp': "M4 20l1.400-4.200A8 8 0 1 1 8.500 19zM9.300 9c0 3 2.700 5.700 5.700 5.700l.6-1.600-1.900-.9-.8.9c-1-.5-1.700-1.200-2.200-2.200l.9-.8-.9-1.900z",
    'telegram': "M21 4L3 11l6 2.500L18 7l-7 8 7 5z",
}


def parse(d):
    """Ломаные: список (точки, замкнута)."""
    tok = re.findall(r'[A-Za-z]|-?(?:\d+\.\d*|\.\d+|\d+)', d)
    i, x, y, sx, sy, cmd, subs, cur = 0, 0., 0., 0., 0., '', [], []

    def num():
        nonlocal i
        i += 1
        return float(tok[i - 1])
    while i < len(tok):
        if tok[i].isalpha():
            cmd = tok[i]
            i += 1
        rel, c = cmd.islower(), cmd.upper()
        ox, oy = (x, y) if rel else (0., 0.)
        if c == 'M':
            if cur:
                subs.append((cur, False))
            x, y = ox + num(), oy + num()
            sx, sy, cur = x, y, [(x, y)]
            cmd = 'l' if rel else 'L'
        elif c == 'Z':
            subs.append((cur, True))
            x, y, cur = sx, sy, []
        else:
            if not cur:
                cur = [(x, y)]
            if c == 'L':
                x, y = ox + num(), oy + num()
                cur.append((x, y))
            elif c == 'H':
                x = ox + num()
                cur.append((x, y))
            elif c == 'V':
                y = oy + num()
                cur.append((x, y))
            elif c in 'CS':
                p = [num() for _ in range(6 if c == 'C' else 4)]
                q = [(ox + p[j], oy + p[j + 1]) for j in range(0, len(p), 2)]
                if c == 'S':
                    q = [(2 * x - last[0], 2 * y - last[1])] + q
                for k in range(1, 13):
                    t = k / 12
                    u = 1 - t
                    cur.append(tuple(u**3 * a + 3*u*u*t * b + 3*u*t*t * e + t**3 * f for a, b, e, f in zip((x, y), *q)))
                last, (x, y) = q[1], q[2]
                continue
            elif c == 'A':
                rx, ry, _, fa, fs = (num() for _ in range(5))
                nx, ny = ox + num(), oy + num()
                arc(cur, x, y, rx, fa, fs, nx, ny)
                x, y = nx, ny
            else:
                raise ValueError(cmd)
        # Отражать опорную точку можно только сразу после кривой.
        last = (x, y)
    if cur:
        subs.append((cur, False))
    return subs


def arc(out, x0, y0, r, fa, fs, x1, y1):
    dx, dy = (x0 - x1) / 2, (y0 - y1) / 2
    half = math.hypot(dx, dy)
    if half == 0:
        return
    r = max(r, half)
    k = math.sqrt(max(0, r * r - half * half)) / half * (-1 if fa == fs else 1)
    cx, cy = k * dy + (x0 + x1) / 2, -k * dx + (y0 + y1) / 2
    a0, a1 = math.atan2(y0 - cy, x0 - cx), math.atan2(y1 - cy, x1 - cx)
    if fs and a1 <= a0:
        a1 += 2 * math.pi
    if not fs and a1 >= a0:
        a1 -= 2 * math.pi
    n = max(2, math.ceil(abs(a1 - a0) / math.radians(12)))
    out += [(cx + r * math.cos(a0 + (a1 - a0) * j / n), cy + r * math.sin(a0 + (a1 - a0) * j / n)) for j in range(1, n + 1)]


def area(p):
    return sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(p, p[1:] + p[:1])) / 2


def clean(p):
    out = []
    for q in p:
        if not out or math.hypot(q[0] - out[-1][0], q[1] - out[-1][1]) > 1e-3:
            out.append(q)
    return out


def strokes(pts, closed, w):
    """Гладкие куски линии обводим одной капсулой, на углах — новая:
    скруглённые концы сами дают скруглённый угол."""
    pts = clean(pts + pts[:1] if closed else pts)
    if len(pts) == 1:
        pts = [pts[0], (pts[0][0] + .01, pts[0][1])]
    runs, run = [], [pts[0]]
    for a, b in zip(pts, pts[1:]):
        if len(run) > 1:
            p = run[-2]
            turn = math.atan2(b[1] - a[1], b[0] - a[0]) - math.atan2(a[1] - p[1], a[0] - p[0])
            turn = abs((turn + math.pi) % (2 * math.pi) - math.pi)
            # Полный круг режем пополам: иначе капсула ляжет сама на себя.
            if turn > math.radians(26) or len(run) > 14:
                runs.append(run)
                run = [a]
        run.append(b)
    runs.append(run)
    h, out = w / 2, []
    for run in runs:
        def normal(j):
            a, b = run[max(j - 1, 0)], run[min(j + 1, len(run) - 1)]
            n = math.hypot(b[0] - a[0], b[1] - a[1]) or 1
            return (b[1] - a[1]) / n, -(b[0] - a[0]) / n
        left = [(p[0] + h * normal(j)[0], p[1] + h * normal(j)[1]) for j, p in enumerate(run)]
        right = [(p[0] - h * normal(j)[0], p[1] - h * normal(j)[1]) for j, p in enumerate(run)]

        def cap(j, sign):
            nx, ny = normal(j)
            a0 = math.atan2(ny * sign, nx * sign)
            return [(run[j][0] + h * math.cos(a0 + math.pi * k / 8), run[j][1] + h * math.sin(a0 + math.pi * k / 8)) for k in range(1, 8)]
        out.append(left + cap(-1 % len(run), 1) + right[::-1] + cap(0, -1))
    return out


def contours(spec):
    if isinstance(spec, str):
        spec = (spec, STROKE)
    if spec[0] == 'fill':
        shapes = [clean(p) for p, _ in parse(spec[1])]
        out = []
        for i, p in enumerate(shapes):
            # Вырез внутри фигуры обходим в обратную сторону.
            inside = any(j != i and contains(q, p[0]) and abs(area(q)) > abs(area(p)) for j, q in enumerate(shapes))
            out.append(orient(p, not inside))
        # Галочка в круге — вырез: линию обходим против направления круга.
        for d in spec[2:]:
            out += [orient(c, False) for c in checkmark(d)]
        return out
    return [orient(c, True) for p, closed in parse(spec[0]) for c in strokes(p, closed, spec[1])]


def checkmark(d):
    """Вырез должен быть одним контуром: наложение двух дало бы дыру."""
    (a, b, c), w = parse(d)[0][0][:3], 2.2
    u1 = (b[0] - a[0], b[1] - a[1])
    u2 = (c[0] - b[0], c[1] - b[1])
    n1, n2 = math.hypot(*u1), math.hypot(*u2)
    u1, u2 = (u1[0] / n1, u1[1] / n1), (u2[0] / n2, u2[1] / n2)
    h = w / 2
    off = lambda p, u, s: (p[0] - u[1] * h * s, p[1] + u[0] * h * s)
    cross = u1[0] * u2[1] - u1[1] * u2[0]
    bis = lambda s: ((u2[0] - u1[0]) * h * s / cross + b[0], (u2[1] - u1[1]) * h * s / cross + b[1])
    return [[off(a, u1, 1), bis(1), off(c, u2, 1), off(c, u2, -1), bis(-1), off(a, u1, -1)]]


def contains(poly, p):
    c = False
    for a, b in zip(poly, poly[1:] + poly[:1]):
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]:
            c = not c
    return c


def orient(p, positive):
    return p if (area(p) > 0) == positive else p[::-1]


def glyph(conts):
    conts = [clean([(round(x * K), round(EM - y * K)) for x, y in c]) for c in conts]
    conts = [c for c in conts if len(c) > 2]
    xs, ys = [p[0] for c in conts for p in c], [p[1] for c in conts for p in c]
    data = struct.pack('>hhhhh', len(conts), min(xs), min(ys), max(xs), max(ys))
    n = -1
    for c in conts:
        n += len(c)
        data += struct.pack('>H', n)
    flags, dx, dy, px, py = b'', b'', b'', 0, 0
    for c in conts:
        for x, y in c:
            # 0x40 — контуры намеренно накладываются друг на друга.
            flags += b'\x41' if not flags else b'\x01'
            dx += struct.pack('>h', x - px)
            dy += struct.pack('>h', y - py)
            px, py = x, y
    data += struct.pack('>H', 0) + flags + dx + dy
    return data + b'\0' * (-len(data) % 4), n + 1, len(conts), (min(xs), min(ys), max(xs), max(ys))


def build(path):
    names = sorted(ICONS)
    made = [glyph(contours(ICONS[n])) for n in names]
    glyf, loca = b'', [0, 0]
    for g in made:
        glyf += g[0]
        loca.append(len(glyf))
    count = len(names) + 1
    box = [f(g[3][i] for g in made) for i, f in enumerate((min, min, max, max))]
    first, last = 0xE000, 0xE000 + len(names) - 1
    segs = struct.pack('>HHHHHHH', 4, 32, 0, 4, 4, 1, 0) + struct.pack('>HHHHH', last, 0xFFFF, 0, first, 0xFFFF)
    segs += struct.pack('>HHHH', (1 - first) & 0xFFFF, 1, 0, 0)
    name_recs, strings = b'', b''
    for nid, text in ((1, 'OrdoIcons'), (2, 'Regular'), (4, 'OrdoIcons'), (6, 'OrdoIcons')):
        raw = text.encode('utf-16-be')
        name_recs += struct.pack('>HHHHHH', 3, 1, 0x409, nid, len(raw), len(strings))
        strings += raw
    tables = {
        b'OS/2': struct.pack('>HhHHH11h10s4I4sHHHhhhHHIIhhHHH', 4, EM, 400, 5, 0, *([0] * 10), 0, b'\0' * 10, 0, 0, 0, 0, b'ORDO', 0x40, first, last, EM, 0, 0, EM, 0, 0, 0, 0, 0, 0, 0, 0),
        b'cmap': struct.pack('>HHHHI', 0, 1, 3, 1, 12) + segs,
        b'glyf': glyf,
        b'head': struct.pack('>IIIIHHqqhhhhHHhhh', 0x10000, 0x10000, 0, 0x5F0F3CF5, 0xB, EM, 0, 0, *box, 0, 8, 2, 1, 0),
        b'hhea': struct.pack('>IhhhHhhhhhhhhhhhH', 0x10000, EM, 0, 0, EM, 0, 0, box[2], 1, *([0] * 7), count),
        b'hmtx': struct.pack('>Hh', EM, 0) + b''.join(struct.pack('>Hh', EM, g[3][0]) for g in made),
        b'loca': b''.join(struct.pack('>I', o) for o in loca),
        b'maxp': struct.pack('>IHHHHHHHHHHHHHH', 0x10000, count, max(g[1] for g in made), max(g[2] for g in made), 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0),
        b'name': struct.pack('>HHH', 0, 4, 6 + len(name_recs)) + name_recs + strings,
        b'post': struct.pack('>IIhhIIIII', 0x30000, 0, 0, 0, 1, 0, 0, 0, 0),
    }
    pad = lambda b: b + b'\0' * (-len(b) % 4)
    total = lambda b: sum(struct.unpack(f'>{len(b)//4}I', b)) & 0xFFFFFFFF
    p2 = 2 ** int(math.log2(len(tables)))
    head = struct.pack('>IHHHH', 0x10000, len(tables), p2 * 16, int(math.log2(p2)), (len(tables) - p2) * 16)
    offset, body, where = 12 + 16 * len(tables), b'', 0
    for tag in sorted(tables):
        t = tables[tag]
        if tag == b'head':
            where = offset + len(body) + 8
        head += struct.pack('>4sIII', tag, total(pad(t)), offset + len(body), len(t))
        body += pad(t)
    font = bytearray(head + body)
    font[where:where + 4] = struct.pack('>I', (0xB1B0AFBA - total(bytes(font))) & 0xFFFFFFFF)
    open(path, 'wb').write(font)
    dart = ["// Собрано tool/build_icons.py, руками не правим.",
            "import 'package:flutter/widgets.dart';", "",
            "/// Иконки Ordo: тонкие линии со скруглёнными концами, как в макете.",
            "/// Имена привычные, из набора Material.",
            "@staticIconProvider", "abstract final class OrdoIcons {"]
    dart += [f"  static const IconData {camel(n)} = IconData({hex(first + i)}, fontFamily: 'OrdoIcons');" for i, n in enumerate(names)]
    open('lib/design_system/tokens/icons.dart', 'w').write('\n'.join(dart + ['}', '']))


def camel(n):
    a, *rest = n.split('_')
    return a + ''.join(r.capitalize() for r in rest)


if __name__ == '__main__':
    build('assets/fonts/icons/OrdoIcons.ttf')
    print(len(ICONS), 'иконок')
