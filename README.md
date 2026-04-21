# MAProxy - Selective Proxy for Android

Приложение для выборочного проксирования трафика конкретных приложений.

## Основные функции
- **Выбор приложений**: Проксируйте только Telegram/YouTube или исключайте конкретные приложения.
- **Стелс-режим**: Поддержка VLESS REALITY, uTLS и DoH (через ядро sing-box).
- **Импорт**: Вставка конфигураций из буфера обмена (vless://, socks5://).
- **Пинг**: Встроенная проверка задержки до сервера.

## Как собрать (Android)
1. Установите Flutter SDK и Android SDK (инструкция в INSTALL_ENV.md).
2. Выполните `flutter pub get`.
3. Подключите телефон и запустите `flutter run`.
4. Для сборки APK: `flutter build apk --release`.

## Технологии
- **Frontend**: Flutter
- **VPN Core**: Android VpnService (Java/Kotlin) + интеграция с sing-box.
