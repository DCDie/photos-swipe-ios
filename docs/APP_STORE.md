# Swipoteka в App Store

| Поле | Значение |
|---|---|
| Bundle ID | `com.dcdie.swipoteka` |
| SKU | `swipoteka-ios` |
| Основной язык | English (U.S.), второй — русский |
| Категории | Photo & Video, вторая Utilities |
| Цена | бесплатно |
| Поддержка | https://dcdie.github.io/swipoteka/#support |
| Сайт | https://dcdie.github.io/swipoteka/ |
| Политика | https://dcdie.github.io/swipoteka/privacy.html |
| Возраст | на все вопросы «нет», ожидается 4+ |
| Шифрование | не используется (`ITSAppUsesNonExemptEncryption = false`) |
| App Privacy | Data Not Collected |
| Content Rights | чужого контента нет |
| Вход для проверяющего | не нужен |

## English

**Name:** Swipoteka

**Subtitle:** Free photo sorting by swipe

**Promotional text:** Swipe left to delete, right to keep. No ads, no subscription, no account. Your photos are never sent anywhere.

**Keywords:** cleaner,clean,declutter,storage,camera roll,gallery,videos,delete,organize,tidy,space,open source

**Description:**

Sort your camera roll one photo at a time. Swipe left to delete, right to keep.

FREE, WITH NOTHING HIDDEN
• No ads, subscription or swipe limit.
• No account and no analytics.
• The app has no network code of its own. Originals stored in iCloud are loaded by iOS.
• The source code is open.

HOW IT WORKS
• Photos and videos come up in random order, so sorting doesn't start with the same old month every time.
• Tap a card to open the photo full screen and zoom in, or to play the video.
• Changed your mind? Undo brings the last photo back.
• Your choices are saved, so you can stop at any time and continue later.

NOTHING IS DELETED BY ACCIDENT
• A left swipe only puts the photo on the To delete list.
• Look through the list, put back anything you want to keep, then delete everything at once.
• iOS asks you to confirm, and deleted items stay in Recently Deleted in the Photos app for up to 30 days.

You can also give access to selected photos only.

## Русский

**Название:** Swipoteka

**Подзаголовок:** Разбор фото свайпами

**Промотекст:** Влево — удалить, вправо — оставить. Без рекламы, подписки и регистрации. Ваши фото никуда не отправляются.

**Ключевые слова:** очистка,галерея,удалить,видео,память,место,чистка,камера,снимки,порядок,медиатека,айфон

**Описание:**

Разберите галерею по одному снимку. Свайп влево — удалить, вправо — оставить.

БЕСПЛАТНО И БЕЗ ПОДВОХА
• Нет рекламы, подписки и лимита свайпов.
• Нет регистрации и аналитики.
• Своего сетевого кода в приложении нет. Оригиналы из iCloud загружает сама iOS.
• Исходный код открыт.

КАК ЭТО РАБОТАЕТ
• Фото и видео идут в случайном порядке, поэтому разбор не начинается каждый раз с одного и того же старого месяца.
• Нажмите на карточку, чтобы открыть фото на весь экран и увеличить или посмотреть видео.
• Передумали? Отмена вернёт последний снимок.
• Решения сохраняются: можно прерваться и продолжить позже.

НИЧЕГО НЕ УДАЛИТСЯ СЛУЧАЙНО
• Свайп влево только добавляет снимок в список «К удалению».
• Просмотрите список, верните нужное и удалите остальное одним разом.
• iOS попросит подтверждение, а удалённое до 30 дней лежит в «Недавно удалённых» в приложении «Фото».

Можно открыть доступ только к выбранным фото.

## Review notes

Swipoteka sorts the user's photo library by swiping. No login is needed and nothing is locked or paid.

How to test: tap Continue, allow access to photos, swipe a card left (To delete) or right (Kept). Open the trash icon in the top right corner to review the list and delete; iOS shows its own confirmation. Nothing is deleted before that.

The app has no network code, ads, analytics or third-party SDKs. It stores only photo identifiers and the date of each choice, on the device. Source code: https://github.com/DCDie/swipoteka

What sets it apart: it is completely free with no limits, collects no data, and its source code is public.

## Автовыпуск в App Store

`.github/workflows/appstore.yml` сам прогоняет тесты, собирает, подписывает, загружает и отправляет версию на проверку; после одобрения она публикуется автоматически.

- **Когда запускается:** пуш в main с изменениями в `PhotosSwipe/`, `PhotosSwipe.xcodeproj/` или `Info.plist`; раз в день по расписанию; вручную.
- **Выпускает, только если** с последнего тега `appstore-v*` менялся код приложения (`PhotosSwipe/`, `PhotosSwipe.xcodeproj/`, `Info.plist`). Пока тега нет, код считается изменённым. Версия: патч опубликованной +1 (1.0 → 1.0.1), в репозиторий ничего не коммитится. Номер билда — дата и время UTC.
- **Идёт проверка** (или ждёт выпуска, обрабатывается): ничего не трогает, ежедневный запуск повторит.
- **Отклонено** (или у черновика уже выбран билд): останавливается с предупреждением. Разберитесь и запустите вручную с `force` — пойдёт та же версия. Если App Store Connect всё ещё держит прошлую заявку («Unresolved Issues»), сначала отмените её там.
- **Вручную:** Actions → App Store → Run workflow. `dry_run` (включён по умолчанию) собирает и проверяет ipa без загрузки; `force` — выпустить без изменений в коде; `dry_run` + `force` работает и во время проверки.
- **«Что нового»:** «Исправления ошибок и улучшения.» / «Bug fixes and improvements.» Свой текст — `fastlane/release_notes/<locale>.txt` (`ru.txt`, `en-US.txt`), берётся, если файл менялся после последнего тега.
- **Секреты** (окружение `appstore` в настройках GitHub): `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` (весь текст файла .p8). Ключ App Store Connect API нужен с ролью **Admin**: без неё облачная подпись не работает. Без секретов запуск зелёный и ничего не делает.
