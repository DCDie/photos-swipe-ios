# Swipoteka

Free photo and video sorting for iPhone: swipe right to keep, left to delete.

Website: https://dcdie.github.io/swipoteka/ · [Android version](https://dcdie.github.io/photos-swipe/) · [Privacy](https://dcdie.github.io/swipoteka/privacy.html) · [Support](https://github.com/DCDie/swipoteka/issues)

- Unsorted items come up in random order; swipe or use the buttons, with undo.
- Tap a card to open the photo (pinch, double tap) or the video.
- Left swipes collect in “To delete” and are removed with one button and one system confirmation. Deleted items stay in Recently Deleted in Photos for up to 30 days.
- You can review the “Kept” list and send items to deletion.
- Choices are stored on the device (identifiers and dates only). No network code or analytics; iOS itself loads originals from iCloud.

## Run on an iPhone

You need a Mac with Xcode and an iPhone with iOS 17 or later.

1. Open `PhotosSwipe.xcodeproj`.
2. Target `PhotosSwipe` → Signing & Capabilities → select your Apple ID in Team (add it in Xcode → Settings → Accounts). If the Bundle Identifier is taken, change it to your own.
3. Connect the iPhone, turn on Developer Mode (Settings → Privacy & Security), select it in Xcode and press Run.
4. On first launch, trust the developer: Settings → General → VPN & Device Management.

With a free Apple ID the installed app works for 7 days; then press Run again. Your choices are kept unless you delete the app.

Tests: ⌘U in Xcode (needs a simulator or an iPhone).

## License

[MIT](LICENSE)

---

# Swipoteka по-русски

Разбор фото и видео из приложения «Фото» свайпами: вправо — оставить, влево — удалить.

Сайт: https://dcdie.github.io/swipoteka/ · [Конфиденциальность](https://dcdie.github.io/swipoteka/privacy.html) · [Поддержка](https://github.com/DCDie/swipoteka/issues)

- Неразобранное показывается в случайном порядке; свайп или кнопки, есть отмена.
- Нажатие на карточку открывает фото (щипок, двойной тап) или видео.
- Смахнутое влево копится в «К удалению» и удаляется одной кнопкой с одним системным подтверждением. Удалённое до 30 дней лежит в «Недавно удалённых» в «Фото».
- «Оставленные» можно пересмотреть и отправить на удаление.
- Решения хранятся на телефоне (только идентификаторы и время). Сетевого кода и аналитики нет; оригиналы из iCloud подгружает сама система.

## Запуск на iPhone

Нужны Mac с Xcode и iPhone с iOS 17 или новее.

1. Откройте `PhotosSwipe.xcodeproj`.
2. Цель `PhotosSwipe` → Signing & Capabilities → выберите в Team свой Apple ID (добавляется в Xcode → Settings → Accounts). Если Bundle Identifier занят, замените на свой.
3. Подключите iPhone, включите на нём режим разработчика (Настройки → Конфиденциальность и безопасность), выберите его в Xcode и нажмите Run.
4. При первом запуске доверьте разработчику: Настройки → Основные → VPN и управление устройством.

С бесплатным Apple ID установленное приложение работает 7 дней, потом нажмите Run ещё раз. Решения при этом сохраняются, если не удалять приложение.

Тесты: ⌘U в Xcode (нужен симулятор или iPhone).

## Лицензия

[MIT](LICENSE)
