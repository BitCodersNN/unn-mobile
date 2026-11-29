# Инструкция по сборке Студенческого Хаба для ННГУ

Этот документ описывает настройку окружения, конфигурацию Firebase, доступные flavors и команды сборки **Студенческого Хаба для ННГУ (UNN Mobile)**.

---

## Требования

- **Flutter SDK**: `3.47.9` (актуальная версия проекта указана в [`pubspec.yaml`](../pubspec.yaml)).
  > Если на более новой версии Flutter возникают ошибки компиляции, переключитесь на версию `3.47.9` ([документация Flutter](https://docs.flutter.dev/install/upgrade#switch-to-a-specific-flutter-version)).
- **Dart SDK**: `>=3.13.0 <4.0.0` (поставляется вместе с Flutter).
- **Android**: JDK 17, Android SDK (Gradle `9.3.1`, AGP `9.1.0`, Kotlin `2.4.0`).
- **iOS**: macOS, Xcode, CocoaPods (цель сборки: iOS `15.0+`).
- **Firebase**: собственный проект в [Firebase Console](https://console.firebase.google.com/) и установленный [Firebase CLI](https://firebase.google.com/docs/cli#setup_update_cli).

---

## Настройка окружения

1. **Клонируйте репозиторий вместе с подмодулями:**
   ```bash
   git clone --recurse-submodules https://github.com/BitCodersNN/unn-mobile.git
   cd unn-mobile
   ```
   > [!NOTE]
   > В [`pubspec.yaml`](../pubspec.yaml) подключена локальная зависимость из Git-подмодуля `modules/flutter_bbcode` (и `bbob_dart`). Если репозиторий уже был клонирован без `--recurse-submodules`, выполните:
   > ```bash
   > git submodule update --init --recursive
   > ```

2. **Авторизуйтесь в Firebase CLI и активируйте `flutterfire_cli`:**
   ```bash
   firebase login
   dart pub global activate flutterfire_cli
   ```

3. **Сконфигурируйте Firebase и установите зависимости:**
   ```bash
   flutterfire configure
   flutter pub get
   ```
   Выберите созданный Firebase-проект и нужные платформы (Android и/или iOS). Команда создаст игнорируемые в [`.gitignore`](../.gitignore) файлы конфигурации:
   - `firebase.json`
   - `lib/firebase_options.dart` *(должен существовать до запуска `flutter analyze lib`)*
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist` и `ios/firebase_app_id_file.json`

---

## Android Flavors

В [`android/app/build.gradle.kts`](../android/app/build.gradle.kts) настроены две размерности (`store` × `testing`), образующие 6 сборочных вариантов:

| Flavor | Магазин / канал | `applicationId` |
| :--- | :--- | :--- |
| `defaultStable` | Прямая установка (GitHub APK), релиз | `ru.unn.unn_mobile` |
| `defaultTest` | Прямая установка (GitHub APK), тест | `ru.unn.unn_mobile` |
| `RuStoreStable` | RuStore, релиз | `ru.unn.unn_mobile` |
| `RuStoreTest` | RuStore, тест | `ru.unn.unn_mobile` |
| `GooglePlayStable` | Google Play, релиз | `ru.bitcodersnn.unnstudenthub` |
| `GooglePlayTest` | Google Play, тест | `ru.bitcodersnn.unnstudenthub` |

---

## Команды запуска и сборки

### Запуск в режиме разработки
```bash
# Android (с указанием flavor)
flutter run --flavor defaultTest

# iOS
flutter run
```

### Сборка Android (APK / App Bundle)
```bash
# APK для прямой установки (релиз)
flutter build apk --flavor defaultStable --release

# APK для RuStore
flutter build apk --flavor RuStoreStable --release

# App Bundle (AAB) для Google Play
flutter build appbundle --flavor GooglePlayStable --release
```

> [!NOTE]
> Для подписания релизной сборки создайте файл `android/key.properties` с полями `keyAlias`, `keyPassword`, `storeFile`, `storePassword`. Без него Gradle использует debug-подпись.

### Сборка iOS
```bash
# Подписанная релизная сборка (при наличии сертификатов Apple Developer)
flutter build ipa --release

# Неподписанный IPA (без сертификата подписи Apple, например для sideload / GitHub Releases)
flutter build ipa --no-codesign
```

---

## Проверка кода

Перед открытием Pull Request убедитесь, что форматирование и статический анализатор проходят без ошибок (так же, как в [CI-пайплайне](../.github/workflows/flutter.yml)):

```bash
dart format --set-exit-if-changed ./lib/
flutter analyze lib
```

> [!NOTE]
> Набор автоматических Dart-тестов (каталог `test/`) в репозитории на данный момент отсутствует; проверка в CI выполняется через `dart format` и `flutter analyze lib`.
