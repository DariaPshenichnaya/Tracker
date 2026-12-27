final class ScheduleViewModel {
    struct Row {
        let title: String
        let isSelected: Bool
    }

    private var selectedDays: Set<Weekday>
    private let onDone: (Set<Weekday>) -> Void
    var onRowChange: ((Int, Row) -> Void)?
    var numberOfDays: Int { Weekday.allCases.count }

    init(selectedDays: Set<Weekday>, onDone: @escaping (Set<Weekday>) -> Void) {
        self.selectedDays = selectedDays
        self.onDone = onDone
    }

    func row(at index: Int) -> Row {
        let day = Weekday.allCases[index]
        return Row(title: day.title, isSelected: selectedDays.contains(day))
    }

    func setSelected(_ selected: Bool, at index: Int) {
        let day = Weekday.allCases[index]
        if selected {
            selectedDays.insert(day)
        } else {
            selectedDays.remove(day)
        }
        onRowChange?(index, row(at: index))
    }

    func finish() {
        onDone(selectedDays)
    }
}
