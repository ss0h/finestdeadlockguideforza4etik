# Deadlock Guide

Фанатская шпаргалка по Deadlock на Flutter. Внутри 44 играбельных героя с портретами, четырьмя основными способностями, коротким советом и идеями по предметам. Отдельно есть каталог из 156 обычных магазинных предметов и 17 легендарных для Street Brawl.

Справочник работает с локальными JSON и изображениями, не требует аккаунта или сервера. Избранные герои сохраняются через shared_preferences. Имена героев и предметов можно искать на английском и русском, у героев учтены популярные варианты названий. Иконки и игровые данные сверены по сборке 6916 (22 декабря 2026 года). Рекомендации по покупкам ситуационные, не рейтинг и не готовый билд.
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
- assets/heroes.json и assets/items.json: локальные данные. Рекомендации сопоставляются с ID существующих предметов.
- assets/portraits, assets/abilities, assets/items: изображения WebP. assets/scene и assets/ui: игровые фоны и интерфейсные изображения.
- test/guide_test.dart: проверка полноты данных, поиска, избранного, переходов и узкого экрана.

    flutter analyze
    flutter test

## Источники

[Deadlock API](https://api.deadlock-api.com/docs/) — данные и извлечённые из игры изображения. [Deadlock Wiki](https://deadlock.wiki/Deadlock_heroes) — дополнительная сверка механик. Описания и советы написаны своими словами; баланс меняется с патчами. Изображения и торговая марка Deadlock принадлежат Valve. Фоны — игровые кадры Greenwich/Central Park из [City Never Sleeps](https://www.playdeadlock.com/cityneversleeps), размещённые также в [обзоре Lockbuilds](https://lockbuilds.com/updates/city-never-sleeps). Иконка валюты — icon_soul из игровых ресурсов через Deadlock API. Дополнительное изображение предоставлено автором проекта. Проект не связан с Valve.
