import XCTest

@MainActor
final class TrackerUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launch(onboarding: Bool = false) {
        app.launchEnvironment["TRACKER_UI_TEST_STORE"] = UUID().uuidString
        app.launchArguments = ["-hasCompletedOnboarding", onboarding ? "NO" : "YES"]
        app.launch()
    }

    func testOnboardingPagesAndNextLaunch() {
        launch(onboarding: true)
        let first = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Отслеживайте'")).firstMatch
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        app.swipeLeft()
        let second = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Даже если'")).firstMatch
        XCTAssertTrue(second.waitForExistence(timeout: 3))
        app.swipeRight()
        XCTAssertTrue(first.waitForExistence(timeout: 3))
        app.buttons["Вот это технологии!"].tap()
        XCTAssertTrue(app.buttons["Добавить трекер"].waitForExistence(timeout: 5))
        app.terminate()
        app.launchArguments = []
        app.launch()
        XCTAssertTrue(app.staticTexts["Что будем отслеживать?"].waitForExistence(timeout: 5))
        app.tabBars.buttons["Статистика"].tap()
        XCTAssertFalse(app.buttons["Добавить трекер"].exists)
        app.tabBars.buttons["Трекеры"].tap()
        XCTAssertTrue(app.buttons["Добавить трекер"].exists)
    }

    func testKeyboardValidationAndCancel() {
        launch()
        app.buttons["Добавить трекер"].tap()
        let field = app.textFields["habitName"]
        let create = app.buttons["Создать"]
        XCTAssertFalse(create.isEnabled)
        field.tap()
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.waitForExistence(timeout: 3))
        field.typeText(String(repeating: "a", count: 38))
        XCTAssertFalse(app.staticTexts["Ограничение 38 символов"].exists)
        field.typeText("b")
        XCTAssertTrue(app.staticTexts["Ограничение 38 символов"].exists)
        XCTAssertFalse(create.isEnabled)
        XCTAssertLessThanOrEqual(field.frame.maxY, keyboard.frame.minY)
        XCTAssertLessThanOrEqual(create.frame.maxY, keyboard.frame.minY)
        XCTAssertTrue(app.buttons["schedule"].isHittable)
        field.typeText("\n")
        XCTAssertTrue(keyboard.waitForNonExistence(timeout: 3))
        app.buttons["Отменить"].tap()
        XCTAssertTrue(app.staticTexts["Что будем отслеживать?"].waitForExistence(timeout: 3))
    }

    func testCreateDailyHabitToggleAndSearch() {
        launch()
        createDailyHabit()
        app.buttons["Отметить выполнение"].tap()
        XCTAssertTrue(app.staticTexts["1 день"].waitForExistence(timeout: 3))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["Run"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Sport"].exists)
        XCTAssertTrue(app.staticTexts["❤️"].exists)
        XCTAssertTrue(app.staticTexts["1 день"].exists)
        app.buttons["Снять отметку"].tap()
        XCTAssertTrue(app.staticTexts["0 дней"].waitForExistence(timeout: 3))
        let search = app.textFields["trackerSearch"]
        search.tap()
        search.typeText("xyz")
        XCTAssertTrue(app.staticTexts["Ничего не найдено"].exists)
        search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 3) + "run\n")
        XCTAssertTrue(app.staticTexts["Run"].waitForExistence(timeout: 3))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["0 дней"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Отметить выполнение"].exists)
    }

    func testFiltersStatisticsAndTrackerMenu() {
        launch()
        XCTAssertFalse(app.buttons["filters"].exists)
        createDailyHabit()
        app.buttons["filters"].tap()
        app.tables.staticTexts["Завершённые"].tap()
        XCTAssertTrue(app.staticTexts["Ничего не найдено"].waitForExistence(timeout: 4))
        app.buttons["filters"].tap()
        app.tables.staticTexts["Все трекеры"].tap()
        app.buttons["Отметить выполнение"].tap()
        app.tabBars.buttons["Статистика"].tap()
        let count = app.staticTexts["completedCount"]
        XCTAssertTrue(count.waitForExistence(timeout: 4))
        XCTAssertEqual(count.label, "1")
        app.tabBars.buttons["Трекеры"].tap()

        let habit = app.staticTexts["Run"]
        habit.press(forDuration: 1)
        app.buttons["Закрепить"].tap()
        XCTAssertTrue(app.staticTexts["Закреплённые"].waitForExistence(timeout: 4))
        habit.press(forDuration: 1)
        app.buttons["Редактировать"].tap()
        let field = app.textFields["habitName"]
        XCTAssertTrue(field.waitForExistence(timeout: 4))
        XCTAssertEqual(field.value as? String, "Run")
        field.tap()
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 3))
        field.typeText("Walk\n")
        app.buttons["Сохранить"].tap()
        let renamed = app.staticTexts["Walk"]
        XCTAssertTrue(renamed.waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["1 день"].exists)
        renamed.press(forDuration: 1)
        app.buttons["Удалить"].tap()
        app.sheets.buttons["Удалить"].tap()
        XCTAssertTrue(app.staticTexts["Что будем отслеживать?"].waitForExistence(timeout: 4))
        app.tabBars.buttons["Статистика"].tap()
        XCTAssertTrue(app.staticTexts["Анализировать пока нечего"].waitForExistence(timeout: 4))
    }

    private func createDailyHabit() {
        app.buttons["Добавить трекер"].tap()
        let field = app.textFields["habitName"]
        field.tap()
        field.typeText("Run")
        XCTAssertFalse(app.buttons["Создать"].isEnabled)
        app.buttons["category"].tap()
        app.buttons["Добавить категорию"].tap()
        XCTAssertFalse(app.buttons["saveCategory"].isEnabled)
        let categoryField = app.textFields["categoryName"]
        categoryField.tap()
        categoryField.typeText("Sport")
        app.buttons["saveCategory"].tap()
        app.tables.staticTexts["Sport"].tap()
        XCTAssertTrue(app.buttons["category"].label.contains("Sport"))
        app.buttons["schedule"].tap()
        let switches = app.tables.switches
        XCTAssertTrue(switches.firstMatch.waitForExistence(timeout: 3))
        XCTAssertEqual(switches.count, 7)
        for index in 0..<7 {
            let toggle = switches.element(boundBy: index)
            if !toggle.isHittable { app.tables.firstMatch.swipeUp() }
            toggle.tap()
        }
        app.buttons["Готово"].tap()
        let schedule = app.buttons["schedule"]
        XCTAssertTrue(schedule.waitForExistence(timeout: 3))
        XCTAssertTrue(schedule.label.contains("Каждый день"))
        schedule.tap()
        XCTAssertEqual(switches.firstMatch.value as? String, "1")
        app.buttons["Готово"].tap()
        selectHabitStyle()
        app.buttons["Создать"].tap()
        XCTAssertTrue(app.staticTexts["Run"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["0 дней"].exists)
    }

    private func selectHabitStyle() {
        let create = app.buttons["Создать"]
        XCTAssertFalse(create.isEnabled)
        let smile = app.cells["🙂"]
        let heart = app.cells["❤️"]
        smile.tap()
        XCTAssertFalse(create.isEnabled)
        heart.tap()
        XCTAssertFalse(smile.isSelected)
        XCTAssertTrue(heart.isSelected)

        let red = app.cells["Красный"]
        let green = app.cells["Зелёный"]
        if !green.isHittable { app.scrollViews.firstMatch.swipeUp() }
        red.tap()
        green.tap()
        XCTAssertFalse(red.isSelected)
        XCTAssertTrue(green.isSelected)
        XCTAssertTrue(create.isEnabled)
    }
}
