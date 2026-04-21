# Инструкция по развертыванию окружения MAProxy

Этот документ позволит вам за 5 минут поднять среду для сборки приложения на любом чистом Linux-сервере (Ubuntu/Debian).

## 1. Системные зависимости
```bash
sudo apt-get update
sudo apt-get install -y openjdk-17-jdk wget curl xz-utils zip unzip
```

## 2. Установка Flutter SDK
```bash
cd ~
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.22.0-stable.tar.xz
tar xf flutter_linux_3.22.0-stable.tar.xz
export PATH="$PATH:$HOME/flutter/bin"
```

## 3. Установка Android SDK (Command Line Tools)
```bash
mkdir -p ~/android-sdk/cmdline-tools
cd ~/android-sdk/cmdline-tools
wget https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
unzip commandlinetools-linux-11076708_latest.zip
mv cmdline-tools latest
```

## 4. Настройка путей и лицензий
```bash
export ANDROID_HOME=$HOME/android-sdk
export PATH="$PATH:$HOME/flutter/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"

# Привязка SDK к Flutter
flutter config --android-sdk $ANDROID_HOME

# Установка компонентов (Build Tools и Platform)
sdkmanager --sdk_root=$ANDROID_HOME "platform-tools" "platforms;android-34" "build-tools;34.0.0"

# Принятие лицензий (нажимать 'y' на всё)
yes | flutter doctor --android-licenses
```

## 5. Сборка приложения
Зайдите в папку с проектом и запустите:
```bash
flutter pub get
flutter build apk --release
```

## Ошибки и решение
Если вы видите ошибку `Gradle build daemon disappeared`, это значит, что серверу **не хватает оперативной памяти** (нужно минимум 4-8 ГБ).
Решение:
1. Добавьте SWAP-файл на сервере.
2. Или собирайте на локальном компьютере, используя этот же проект.
