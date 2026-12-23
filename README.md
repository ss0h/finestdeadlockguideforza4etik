# Deadlock Guide

Фанатская шпаргалка по Deadlock на Flutter. Внутри 44 играбельных героя с портретами, четырьмя основными способностями, коротким советом и идеями по предметам. Отдельно есть каталог из 156 обычных магазинных предметов и 17 легендарных для Street Brawl. В разделе «Предметы» есть отдельная вкладка «Ивент · Брокер» с 67 временными новогодними предметами, их эффектами и фильтром по тирам. Это архив зимнего события декабря 2026 года, а не часть постоянного магазина.

Справочник работает с локальными JSON и изображениями, не требует аккаунта или сервера. Избранные герои сохраняются через shared_preferences. Имена героев и предметов можно искать на английском и русском, у героев учтены популярные варианты названий. Иконки и игровые данные сверены по сборке 6916 (22 декабря 2026 года). Предметы Брокера сверены по игровым ресурсам сборки 6938, от 22 декабря 2026 года. Русские названия и описания ивентовых предметов — неофициальные. Рекомендации по покупкам ситуационные, не рейтинг и не готовый билд.
## Запуск

В PowerShell, из папки с pubspec.yaml:

    flutter pub get
    flutter run -d chrome

Для Android нужен установленный Android SDK. Если папки android нет:

    flutter create --platforms=android --no-pub .
    flutter pub get
    flutter run

## Что лежит в проекте

- lib/main.dart: экран каталога, профиль героя, профиль предмета и переходы.
- lib/models.dart: объекты данных и загрузка JSON.
- lib/atmosphere.dart: кадры локаций игровой карты из обновления City Never Sleeps, затемнённые средствами Flutter.
- assets/heroes.json, assets/items.json и assets/event_items.json: локальные данные. Рекомендации сопоставляются с ID существующих предметов.
- assets/portraits, assets/abilities, assets/items, assets/event: изображения WebP. assets/scene и assets/ui: игровые фоны и интерфейсные изображения.
- test/guide_test.dart: проверка полноты данных, поиска, избранного, переходов, узкого экрана и отдельного каталога Брокера.

    flutter analyze
    flutter test

## Источники

[Deadlock API](https://api.deadlock-api.com/docs/) — данные и извлечённые из игры изображения. [Deadlock Wiki](https://deadlock.wiki/Deadlock_heroes) — дополнительная сверка механик. Описания и советы написаны своими словами; баланс меняется с патчами. Изображения и торговая марка Deadlock принадлежат Valve. Фоны — игровые кадры Greenwich/Central Park из [City Never Sleeps](https://www.playdeadlock.com/cityneversleeps), размещённые также в [обзоре Lockbuilds](https://lockbuilds.com/updates/city-never-sleeps). Иконка валюты — icon_soul из игровых ресурсов через Deadlock API. Дополнительное изображение предоставлено автором проекта. Проект не связан с Valve.

Предметы ивента: [анонс Valve от 22 декабря](https://store.steampowered.com/news/app/1422450/view/675140507765047883), [английские строки игры](https://github.com/SteamTracking/GameTracking-Deadlock/blob/67e466e84973bf2c19dd629fb84605a5e1a111ee/game/citadel/resource/localization/citadel_christmas_items/citadel_christmas_items_english.txt), [ограничения режимов](https://deadlock.one/en/news/deadlock-winter-event-2026-all-67-broker-items-explained). Иконки и метаданные получены через Deadlock API.
