# Tracker

Учебное приложение для iPhone из курса iOS-разработки Яндекс Практикума.
Помогает планировать привычки по дням недели и отмечать их выполнение.

[Техническое задание](https://github.com/yandex-praktikum/iOS-TrackerApp-Public) · [Макет в Figma](https://www.figma.com/design/owAO4CAPTJdpM1BZU5JHv7/Tracker)

## Запуск

Откройте `Tracker.xcodeproj` в Xcode 16 или новее. Выберите схему `Tracker` и симулятор iPhone с iOS 17.0 или новее.
Для запуска приложения нажмите ⌘R, для запуска модульных и UI-тестов — ⌘U.

## Спринт 16

При первом запуске можно пролистать две страницы онбординга или сразу нажать «Вот это технологии!». После этого приложение открывается на вкладке «Трекеры».

Нажмите «+», введите название привычки, выберите категорию, расписание, эмодзи и цвет. Карточка появится в выбранной категории в дни, указанные в расписании.

Чтобы создать категорию, нажмите «Добавить категорию», введите название до 38 символов и нажмите «Готово». Затем выберите её в списке. Долгое нажатие открывает меню переименования и удаления. При подтверждении удаления категории удаляются также её трекеры и отметки.

Календарь и поиск работают вместе. Кнопка на карточке ставит или снимает отметку за выбранный день. Счётчик показывает общее число выполнений. Для будущих дат кнопка недоступна.

### Задача со звёздочкой — MVVM

Контроллеры отвечают за интерфейс UIKit и переходы между экранами. Они передают действия пользователя во ViewModel и подписываются на изменения через замыкания.

- [OnboardingViewModel](Tracker/Onboarding/OnboardingViewModel.swift) хранит текущую страницу и сохраняет завершение онбординга в `UserDefaults`.
- [MainTabBarViewModel](Tracker/App/MainTabBarViewModel.swift) задаёт состав вкладок. [StatisticsViewModel](Tracker/Statistics/StatisticsViewController.swift) пока предоставляет только заголовок пустой вкладки.
- [TrackersViewModel](Tracker/Trackers/TrackersViewModel.swift) фильтрует привычки по дате и поиску, обрабатывает отметки и обновляет счётчики.
- [NewHabitViewModel](Tracker/Creation/NewHabitViewModel.swift) проверяет поля и создаёт привычку. [ScheduleViewModel](Tracker/Creation/ScheduleViewModel.swift) передаёт выбранные дни в форму только после нажатия «Готово».
- [CategoriesViewModel](Tracker/Categories/CategoriesViewModel.swift) получает названия из `TrackerCategoryStore`, готовит строки таблицы и сообщает форме привычки о выборе категории. [CategoryFormViewModel](Tracker/Categories/CategoryFormViewModel.swift) проверяет и сохраняет введённое название.

Привычки, категории и отметки сохраняются в Core Data и доступны после перезапуска. В папке [Storage](Tracker/Storage) находятся модель и три хранилища, которые используют один `NSPersistentContainer`. Обновления списка и отметок приходят через `NSFetchedResultsController`.

Реализован основной вариант задания с привычками. Статистика запланирована на следующие спринты.

Иллюстрации и значки взяты из [публичного экспорта графики учебного макета](https://github.com/EduardPtushko/Tracker/tree/main/Tracker/Resources/Assets.xcassets).
