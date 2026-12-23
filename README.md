# Deadlock Guide

Учебный справочник по Deadlock на Flutter. В нём собраны 44 героя с портретами, описанием четырёх способностей, советами по игре и подборками предметов. В магазине 156 обычных предметов и 17 легендарных для Street Brawl. В отдельной вкладке «Ивент · Брокер» можно посмотреть 67 временных предметов зимнего события декабря 2026 года.

Поиск работает на русском и английском. Любимых героев можно добавить в избранное, оно сохраняется через shared_preferences. Все данные и изображения хранятся внутри приложения, для работы справочника не нужен отдельный сервер. Советы по предметам зависят от ситуации в матче, готовых билдов в приложении нет.

## Запуск

В PowerShell из папки с pubspec.yaml:

    flutter pub get
    flutter run -d chrome

Для запуска на Android понадобится Android SDK. Если папки android нет, сначала создай её:

    flutter create --platforms=android --no-pub .
    flutter pub get
    flutter run

## Структура проекта

- `lib/main.dart`: каталог, страницы героев и предметов, переходы между ними.
- `lib/models.dart`: модели данных и загрузка JSON.
- `lib/atmosphere.dart`: фоны с кадрами карты из обновления City Never Sleeps.
- `assets/heroes.json`, `assets/items.json`, `assets/event_items.json`: данные справочника. Рекомендации привязаны к ID предметов.
- `assets/portraits`, `assets/abilities`, `assets/items`, `assets/event`: портреты и иконки в WebP.
- `assets/scene`, `assets/ui`: фоны и элементы интерфейса.
- `test/guide_test.dart`: тесты данных, поиска, избранного, переходов, узкого экрана и каталога Брокера.

Проверка проекта:

    flutter analyze
    flutter test

## Источники

- [Deadlock API](https://api.deadlock-api.com/docs/): данные и изображения из игры. Герои и обычные предметы сверены со сборкой 6916, предметы Брокера со сборкой 6938.
- [Deadlock Wiki](https://deadlock.wiki/Deadlock_heroes): дополнительная информация о механиках.
- [City Never Sleeps](https://www.playdeadlock.com/cityneversleeps) и [обзор Lockbuilds](https://lockbuilds.com/updates/city-never-sleeps): кадры Greenwich и Central Park. Иконка душ и [эмблема Deadlock](https://assets-bucket.deadlock-api.com/assets-api-res/images/main_menu/logo_icon.png) взяты из игровых ресурсов через Deadlock API.
- Ивент Брокера: [анонс Valve от 22 декабря](https://store.steampowered.com/news/app/1422450/view/675140507765047883), [английские строки игры](https://github.com/SteamTracking/GameTracking-Deadlock/blob/67e466e84973bf2c19dd629fb84605a5e1a111ee/game/citadel/resource/localization/citadel_christmas_items/citadel_christmas_items_english.txt), [ограничения режимов](https://deadlock.one/en/news/deadlock-winter-event-2026-all-67-broker-items-explained).

Русские названия и описания ивентовых предметов неофициальные. Механики могут меняться с патчами. Изображения и торговая марка Deadlock принадлежат Valve. Дополнительное изображение предоставлено автором проекта. Это фанатский проект, не связанный с Valve.
