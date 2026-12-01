# Участие в разработке Студенческого Хаба для ННГУ (UNN Mobile)

Мы рады новым участникам, предложениям и Pull Request! Перед началом работы ознакомьтесь с инструкцией по сборке и настройке окружения:

- 🛠️ **[Инструкция по сборке, настройке Firebase и flavors](docs/BUILDING.md)**

---

## Как предложить задачу или сообщить о баге

Используйте шаблоны в [GitHub Issues](https://github.com/BitCodersNN/unn-mobile/issues/new/choose):
- **Bug Report** — опишите шаги воспроизведения, версию приложения, платформу (Android/iOS) и приложите скриншот, если возможно.
- **UI Feature / Backend Feature** — опишите сценарий использования и ожидаемый результат.

---

## Процесс разработки и ветки

1. Создайте issue или выберите существующую задачу.
2. Отведите ветку от `develop`:
   - `feature/<номер-issue>` — новая функциональность
   - `bugfix/<номер-issue>` — исправление ошибки
3. Внесите изменения, следуя архитектуре и правилам кода ниже.
4. Проверьте форматирование и статический анализатор перед отправкой (так же, как в [CI-пайплайне](.github/workflows/flutter.yml)):
   ```bash
   dart format --set-exit-if-changed ./lib/
   flutter analyze lib
   ```
5. Откройте Pull Request в ветку `develop` с понятным описанием изменений (для UI-правок желательно приложить скриншоты в светлой и тёмной темах).

---

## Архитектура и правила кода

- **Лицензионный заголовок**: каждый Dart-файл в `lib/` начинается с SPDX-заголовка [Apache 2.0](LICENSE) (можно расставлять через [`file_header_script.py`](file_header_script.py)):
  ```dart
  // SPDX-License-Identifier: Apache-2.0
  // Copyright 2026 BitCodersNN
  ```
- **Разделение слоёв (MVVM и Clean Architecture)**:
  - `lib/core/` — модели, сервисы, провайдеры, репозитории, утилиты и ViewModel (`lib/core/viewmodels/`); слой `lib/core/` не должен импортировать `lib/ui/`.
  - `lib/ui/` — экраны (`lib/ui/views/`), переиспользуемые виджеты (`lib/ui/widgets/`) и темы.
  - `lib/app/` — [запуск](lib/app/bootstrap.dart), [маршрутизация](lib/app/navigation/app_router.dart), сборка зависимостей и оболочка с Tab Bar.
- **Интерфейсы и DI**. Регистрируйте зависимости в соответствующих модулях [`lib/app/di/`](lib/app/di/). Передавайте зависимости новым компонентам через конструкторы.
- **Чистота анализатора**: не добавляйте `// ignore:` без согласования с мейнтейнерами.
- **Общие константы**: регулярные выражения выносите в [`lib/core/constants/regular_expressions.dart`](lib/core/constants/regular_expressions.dart), паттерны дат — в [`lib/core/constants/date_pattern.dart`](lib/core/constants/date_pattern.dart).
- **Обработка ошибок**: держите блоки `try` максимально короткими (в идеале — один вызов внутри `try`) и логируйте ошибки через `LoggerService`.

---

## Связь с командой

Вопросы по архитектуре и задачам можно задать в [Telegram-канале @unn_mobile](https://t.me/unn_mobile) или в комментариях к соответствующей issue на GitHub.
