import SwiftUI

struct CalendarGridView: View {
    @Environment(SupabaseRepository.self) private var repository
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang

    @State private var currentMonth = Date()
    @State private var selectedDate: Date?
    @State private var showDayDetail = false
    @State private var showSettings = false
    @State private var activities: [Attivita] = []
    @State private var isLoading = true
    @State private var viewMode: ViewMode = .calendar

    // Dati per i filtri
    @State private var orti: [Orto] = []
    @State private var piante: [PiantaColtivata] = []

    // Filtri attivi
    @State private var filterOrtoId: UUID? = nil
    @State private var filterTipologia: String? = nil
    @State private var filterPiantaId: UUID? = nil
    @State private var filterShowCompleted: Bool = false

    // Meteo
    @State private var rainDays: [String: Double] = [:]
    @State private var frostDays: [String: Double] = [:]
    @State private var rainRescheduledCount = 0
    @State private var showRainToast = false
    @State private var loadError: String?
    @State private var isOffline = false

    // Riprogrammazione data attività (agenda)
    @State private var reschedulingActivity: Attivita?
    @State private var showReschedulePicker = false
    @State private var rescheduleDate = Date()
    @State private var agendaScrollProxy: ScrollViewProxy?

    private let calendar = Calendar.current
    private var weekDays: [String] { lang.calendar.weekDays }
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    private var tipologie: [(color: String, label: String)] {
        [
            ("green",  lang.calendar.legendSeedTransplant),
            ("orange", lang.calendar.legendHarvest),
            ("blue",   lang.calendar.legendWatering),
            ("red",    lang.calendar.legendTreatment),
            ("gray",   lang.calendar.legendPruning),
            ("purple", lang.calendar.legendReminder),
        ]
    }

    enum ViewMode: String, CaseIterable {
        case calendar = "calendar"
        case agenda = "agenda"
    }

    // MARK: - Computed

    var filteredActivities: [Attivita] {
        activities.filter { att in
            if let ortoId = filterOrtoId {
                guard let pianta = piante.first(where: { $0.id == att.piantaId }),
                      pianta.ortoId == ortoId else { return false }
            }
            if let tipo = filterTipologia {
                guard att.color.lowercased() == tipo else { return false }
            }
            if let piantaId = filterPiantaId {
                guard att.piantaId == piantaId else { return false }
            }
            if !filterShowCompleted && att.done {
                return false
            }
            return true
        }
    }

    var visiblePiante: [PiantaColtivata] {
        guard let ortoId = filterOrtoId else { return piante }
        return piante.filter { $0.ortoId == ortoId }
    }

    private var activitiesByDay: [String: [Attivita]] {
        let f = ISO8601DateFormatter(); f.formatOptions = [.withFullDate]
        return Dictionary(grouping: filteredActivities) { f.string(from: $0.data) }
    }

    private var agendaSortedDates: [Date] {
        let grouped = Dictionary(grouping: filteredActivities) { calendar.startOfDay(for: $0.data) }
        return grouped.keys.sorted()
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    ForEach(ViewMode.allCases, id: \.self) { mode in
                        pillSegmentButton(mode: mode)
                    }
                }
                .padding(3)
                .background(AppTheme.cardSecondaryWarm)
                .clipShape(RoundedRectangle(cornerRadius: 11))
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 4)

                filterBar

                if isOffline {
                    HStack(spacing: 8) {
                        Image(systemName: "icloud.slash")
                            .foregroundStyle(AppTheme.textSecondary)
                        Text(lang.calendar.offlineBanner)
                            .font(.dmSans(12, weight: .medium))
                            .foregroundStyle(AppTheme.textSecondary)
                        Spacer()
                        Button(lang.common.retry) {
                            Task { await fullRefresh() }
                        }
                        .font(.dmSans(12, weight: .semibold))
                        .foregroundStyle(AppTheme.primaryGreen)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(AppTheme.cardSecondaryWarm)
                } else if let loadError {
                    HStack(spacing: 8) {
                        Image(systemName: "wifi.exclamationmark")
                            .foregroundStyle(.orange)
                        Text(loadError)
                            .font(.dmSans(12, weight: .medium))
                            .foregroundStyle(AppTheme.textSecondary)
                        Spacer()
                        Button(lang.common.retry) {
                            Task { await fullRefresh() }
                        }
                        .font(.dmSans(12, weight: .semibold))
                        .foregroundStyle(AppTheme.primaryGreen)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color.orange.opacity(0.08))
                }

                if viewMode == .calendar {
                    calendarContent
                } else {
                    agendaContent
                }
            }
            .background(AppTheme.backgroundCream)
            .navigationTitle(lang.calendar.navTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(lang.calendar.todayButton) {
                        withAnimation {
                            currentMonth = Date()
                            selectedDate = Date()
                        }
                        if viewMode == .agenda, let proxy = agendaScrollProxy {
                            let today = calendar.startOfDay(for: Date())
                            let dates = agendaSortedDates
                            if let target = dates.first(where: { $0 >= today }) ?? dates.last {
                                withAnimation { proxy.scrollTo(target, anchor: .top) }
                            }
                        }
                    }
                    .font(.dmSans(14, weight: .semibold))
                    .foregroundStyle(AppTheme.primaryGreen)
                    .disabled(viewMode == .calendar && calendar.isDate(currentMonth, equalTo: Date(), toGranularity: .month))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .foregroundStyle(AppTheme.primaryGreen)
                    .accessibilityLabel(lang.tabs.settings)
                }
            }
            .navigationDestination(isPresented: $showDayDetail) {
                if let date = selectedDate {
                    DayDetailView(
                        selectedDate: date,
                        activities: filteredActivities.filter { calendar.isDate($0.data, inSameDayAs: date) },
                        filterPiantaIds: {
                            let byOrto = filterOrtoId.map { ortoId in Set(piante.filter { $0.ortoId == ortoId }.map(\.id)) }
                            let byPianta = filterPiantaId.map { Set([$0]) }
                            if let a = byOrto, let b = byPianta { return a.intersection(b) }
                            return byOrto ?? byPianta
                        }(),
                        filterTipologia: filterTipologia,
                        filterShowCompleted: filterShowCompleted
                    )
                }
            }
        }
        .task { await loadFiltersData() }
        .task { await fullRefresh() }
        .onChange(of: currentMonth) { _, _ in Task { await fullRefresh() } }
        .onChange(of: viewMode) { _, mode in Task { mode == .agenda ? await loadAllActivities() : await loadMonth() } }
        .onChange(of: showDayDetail) { _, isShowing in
            if !isShowing { Task { await fullRefresh() } }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showReschedulePicker) {
            agendaRescheduleSheet
        }
        .onChange(of: filterOrtoId) { _, _ in
            if let piantaId = filterPiantaId,
               !visiblePiante.contains(where: { $0.id == piantaId }) {
                filterPiantaId = nil
            }
        }
        .overlay(alignment: .top) {
            if showRainToast {
                HStack(spacing: 8) {
                    Image(systemName: "cloud.rain.fill")
                        .foregroundStyle(AppTheme.rainBlue)
                    Text(rainRescheduledCount == 1
                        ? lang.calendar.rainToastSingular
                        : String(format: lang.calendar.rainToastPlural, rainRescheduledCount))
                        .font(.dmSans(14, weight: .medium))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.regularMaterial, in: Capsule())
                .padding(.top, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.4), value: showRainToast)
    }

    // MARK: - Pill Segment Button

    @ViewBuilder
    private func pillSegmentButton(mode: ViewMode) -> some View {
        let isSelected = viewMode == mode
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { viewMode = mode }
        } label: {
            Text(mode == .calendar ? lang.calendar.viewCalendar : lang.calendar.viewAgenda)
                .font(.dmSans(14, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? AppTheme.textPrimary : AppTheme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isSelected ? AppTheme.cardBackground : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Menu {
                    Button(lang.calendar.filterAllGardens) {
                        filterOrtoId = nil
                        filterPiantaId = nil
                    }
                    ForEach(orti) { orto in
                        Button(orto.nome) {
                            filterOrtoId = orto.id
                            filterPiantaId = nil
                        }
                    }
                } label: {
                    filterChip(
                        label: orti.first(where: { $0.id == filterOrtoId })?.nome ?? lang.calendar.filterGardenDefault,
                        isActive: filterOrtoId != nil
                    )
                }

                Menu {
                    Button(lang.calendar.filterAllTypes) { filterTipologia = nil }
                    ForEach(tipologie, id: \.color) { tipo in
                        Button(tipo.label) { filterTipologia = tipo.color }
                    }
                } label: {
                    filterChip(
                        label: tipologie.first(where: { $0.color == filterTipologia })?.label ?? lang.calendar.filterTypeDefault,
                        isActive: filterTipologia != nil
                    )
                }

                Menu {
                    Button(lang.calendar.filterAllPlants) { filterPiantaId = nil }
                    ForEach(visiblePiante) { pianta in
                        Button(pianta.nomePersonalizzato) { filterPiantaId = pianta.id }
                    }
                } label: {
                    filterChip(
                        label: piante.first(where: { $0.id == filterPiantaId })?.nomePersonalizzato ?? lang.calendar.filterPlantDefault,
                        isActive: filterPiantaId != nil
                    )
                }

                Menu {
                    Button(lang.calendar.filterHideCompleted) { filterShowCompleted = false }
                    Button(lang.calendar.filterShowCompleted) { filterShowCompleted = true }
                } label: {
                    filterChip(
                        label: filterShowCompleted ? lang.calendar.filterShowCompleted : lang.calendar.filterCompletedDefault,
                        isActive: filterShowCompleted
                    )
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
        }
    }

    private func filterChip(label: String, isActive: Bool) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.dmSans(11, weight: isActive ? .semibold : .regular))
            Image(systemName: "chevron.down")
                .font(.system(size: 9, weight: .medium))
        }
        .foregroundColor(isActive ? .white : AppTheme.textPrimary)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(isActive ? AppTheme.primaryGreen : AppTheme.cardBackground)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(isActive ? Color.clear : Color.secondary.opacity(0.3), lineWidth: 1)
        )
    }

    // MARK: - Calendar Content

    private var calendarContent: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                monthNavigator
                weekDayHeader
                calendarGrid(rowHeight: rowHeight(in: geo.size.height))
                legendView
            }
            .background(AppTheme.cardSecondaryWarm)
        }
    }

    /// Numero di righe della griglia per il mese corrente (usato per dimensionare le celle).
    private var gridRowCount: Int {
        let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))!
        let range = calendar.range(of: .day, in: .month, for: currentMonth)!
        let firstWeekday = (calendar.component(.weekday, from: firstDay) - 2 + 7) % 7
        let daysInMonth = range.count
        return (firstWeekday + daysInMonth + 6) / 7
    }

    /// Altezza cella calcolata per riempire lo spazio verticale disponibile invece di lasciarlo vuoto sotto la legenda.
    private func rowHeight(in containerHeight: CGFloat) -> CGFloat {
        let navigatorHeight: CGFloat = 60
        let weekdayHeaderHeight: CGFloat = 24
        let legendHeight: CGFloat = 80
        let available = containerHeight - navigatorHeight - weekdayHeaderHeight - legendHeight
        let rows = CGFloat(gridRowCount)
        guard rows > 0, available > 0 else { return 52 }
        return min(92, max(52, available / rows))
    }

    // MARK: - Month Navigator

    private var monthNavigator: some View {
        HStack {
            Button {
                withAnimation { currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth }
            } label: {
                Image(systemName: "chevron.left").font(.title3)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(lang.calendar.previousMonth)

            Spacer()

            Text(monthYearString)
                .font(.lora(20))
                .foregroundStyle(AppTheme.textPrimary)

            Spacer()

            Button {
                withAnimation { currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth }
            } label: {
                Image(systemName: "chevron.right").font(.title3)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(lang.calendar.nextMonth)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    // MARK: - Weekday Header

    private var weekDayHeader: some View {
        LazyVGrid(columns: columns, spacing: 0) {
            ForEach(weekDays.indices, id: \.self) { index in
                Text(weekDays[index])
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
            }
        }
    }

    // MARK: - Calendar Grid

    private func calendarGrid(rowHeight: CGFloat) -> some View {
        let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))!
        let range = calendar.range(of: .day, in: .month, for: currentMonth)!
        let firstWeekday = (calendar.component(.weekday, from: firstDay) - 2 + 7) % 7
        let daysInMonth = range.count
        let totalCells = firstWeekday + daysInMonth
        let rows = (totalCells + 6) / 7
        let byDay = activitiesByDay

        return LazyVGrid(columns: columns, spacing: 0) {
            ForEach(0..<(rows * 7), id: \.self) { index in
                let day = index - firstWeekday + 1
                if day >= 1 && day <= daysInMonth {
                    cellView(day: day, activitiesByDay: byDay, rowHeight: rowHeight)
                } else {
                    Color.clear.frame(height: rowHeight)
                }
            }
        }
    }

    // MARK: - Day Cell

    private func cellView(day: Int, activitiesByDay: [String: [Attivita]], rowHeight: CGFloat) -> some View {
        let date = calendar.date(from: DateComponents(
            year: calendar.component(.year, from: currentMonth),
            month: calendar.component(.month, from: currentMonth),
            day: day
        ))!
        let isToday = calendar.isDateInToday(date)
        let dateStr = String(
            format: "%04d-%02d-%02d",
            calendar.component(.year, from: currentMonth),
            calendar.component(.month, from: currentMonth),
            day
        )
        let dayActivities = activitiesByDay[dateStr] ?? []
        let hasRain = dayActivities.contains { $0.rainAdjusted || $0.rainRescheduled } || rainDays[dateStr] != nil

        return Button {
            selectedDate = date
            showDayDetail = true
        } label: {
            VStack(spacing: 0) {
                Spacer(minLength: 4)

                Text("\(day)")
                    .font(.callout)
                    .fontWeight(isToday ? .bold : .regular)
                    .foregroundColor(isToday ? .white : .primary)
                    .frame(width: 30, height: 30)
                    .background(isToday ? AppTheme.primaryGreen : Color.clear)
                    .clipShape(Circle())

                Spacer(minLength: 6)

                if !dayActivities.isEmpty {
                    HStack(spacing: 3) {
                        ForEach(Array(dayActivities.prefix(3)), id: \.id) { activity in
                            Circle()
                                .fill(activity.colorValue)
                                .frame(width: 6, height: 6)
                        }
                        if dayActivities.count > 3 {
                            Text("+\(dayActivities.count - 3)")
                                .font(.dmSans(7, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(height: 8)
                }

                if hasRain || frostDays[dateStr] != nil {
                    Spacer(minLength: 4)
                    HStack(spacing: 3) {
                        if hasRain {
                            VStack(spacing: 0) {
                                Image(systemName: "cloud.rain.fill")
                                    .font(.system(size: 9))
                                    .symbolRenderingMode(.monochrome)
                                    .foregroundStyle(AppTheme.rainBlue)
                                if let mm = rainDays[dateStr] {
                                    Text(String(format: "%.0fmm", mm))
                                        .font(.dmSans(6, weight: .medium))
                                        .foregroundStyle(AppTheme.rainBlue)
                                }
                            }
                        }
                        if let tMin = frostDays[dateStr] {
                            VStack(spacing: 0) {
                                Image(systemName: "snowflake")
                                    .font(.system(size: 9))
                                    .foregroundStyle(AppTheme.frostBlue)
                                Text(String(format: "%.0f°", tMin))
                                    .font(.dmSans(6, weight: .medium))
                                    .foregroundStyle(AppTheme.frostBlue)
                            }
                        }
                    }
                }

                Spacer(minLength: 6)
            }
            .frame(height: rowHeight)
            .frame(maxWidth: .infinity)
            .background(dateColor(date))
            .overlay(alignment: .top) {
                Rectangle().fill(AppTheme.textSecondary.opacity(0.1)).frame(height: 0.5)
            }
            .overlay(alignment: .leading) {
                Rectangle().fill(AppTheme.textSecondary.opacity(0.1)).frame(width: 0.5)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(dayAccessibilityLabel(day: day, date: date, isToday: isToday, dayActivities: dayActivities, hasRain: hasRain, dateStr: dateStr))
        .accessibilityAddTraits(selectedDate.map { calendar.isDate($0, inSameDayAs: date) } == true ? .isSelected : [])
    }

    private func dayAccessibilityLabel(day: Int, date: Date, isToday: Bool, dayActivities: [Attivita], hasRain: Bool, dateStr: String) -> String {
        var parts: [String] = [DateFormatter.localizedString(from: date, dateStyle: .full, timeStyle: .none)]
        if isToday { parts.append(lang.calendar.todayLabel) }
        if !dayActivities.isEmpty { parts.append("\(dayActivities.count)") }
        if hasRain { parts.append(lang.calendar.rainToastSingular) }
        if let tMin = frostDays[dateStr] { parts.append(String(format: "%.0f°", tMin)) }
        return parts.joined(separator: ", ")
    }

    private func dateColor(_ date: Date) -> Color {
        guard let selected = selectedDate else { return .clear }
        return calendar.isDate(date, inSameDayAs: selected) ? AppTheme.primaryGreen.opacity(0.1) : .clear
    }

    // MARK: - Legend

    private var legendView: some View {
        let items: [(Color, String)] = [
            (AppTheme.activityGreen,  lang.calendar.legendSeedTransplant),
            (AppTheme.activityOrange, lang.calendar.legendHarvest),
            (AppTheme.activityBlue,   lang.calendar.legendWatering),
            (AppTheme.activityRed,    lang.calendar.legendTreatment),
            (AppTheme.activityGray,   lang.calendar.legendPruning),
            (AppTheme.activityPurple, lang.calendar.legendReminder),
        ]
        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 4) {
            ForEach(items, id: \.1) { color, label in
                HStack(spacing: 6) {
                    Circle().fill(color).frame(width: 8, height: 8)
                    Text(label)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(AppTheme.backgroundCream)
    }

    // MARK: - Agenda Content

    private var agendaContent: some View {
        let upcoming = filteredActivities
            .sorted { $0.data < $1.data }

        let grouped = Dictionary(grouping: upcoming) { calendar.startOfDay(for: $0.data) }
        let sortedDates = agendaSortedDates

        return Group {
            if upcoming.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text(lang.calendar.noActivitiesAgenda)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                ScrollViewReader { proxy in
                    List {
                        ForEach(sortedDates, id: \.self) { date in
                            Section(header: agendaDateHeader(date)) {
                                ForEach(grouped[date] ?? []) { activity in
                                    DayActivityRow(
                                        activity: activity,
                                        piantaNome: piante.first(where: { $0.id == activity.piantaId })?.nomePersonalizzato,
                                        onToggle: { toggleDoneLocally(activity.id) },
                                        onError: { loadError = lang.calendar.loadErrorMsg }
                                    )
                                    .swipeActions(edge: .trailing) {
                                        Button {
                                            reschedulingActivity = activity
                                            rescheduleDate = activity.data
                                            showReschedulePicker = true
                                        } label: {
                                            Label(lang.dayDetail.rescheduleTitle, systemImage: "calendar")
                                        }
                                        .tint(.blue)
                                    }
                                }
                            }
                            .id(date)
                        }
                    }
                    .listStyle(.plain)
                    .refreshable { await fullRefresh() }
                    .onAppear { agendaScrollProxy = proxy }
                }
            }
        }
    }

    private var agendaRescheduleSheet: some View {
        NavigationStack {
            Form {
                Section(lang.dayDetail.rescheduleSection) {
                    DatePicker(lang.dayDetail.newDateLabel, selection: $rescheduleDate, displayedComponents: .date)
                }
                Section {
                    Button(action: confirmAgendaReschedule) {
                        Text(lang.dayDetail.rescheduleConfirm)
                            .frame(maxWidth: .infinity)
                            .fontWeight(.semibold)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.primaryGreen)
                }
            }
            .navigationTitle(lang.dayDetail.rescheduleTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(lang.common.cancel) { showReschedulePicker = false }
                }
            }
        }
        .presentationDetents([.height(250)])
    }

    private func toggleDoneLocally(_ id: UUID) {
        if let idx = activities.firstIndex(where: { $0.id == id }) {
            activities[idx].done.toggle()
        }
    }

    private func confirmAgendaReschedule() {
        guard let activity = reschedulingActivity else { return }
        let newDate = rescheduleDate
        showReschedulePicker = false
        reschedulingActivity = nil
        if let idx = activities.firstIndex(where: { $0.id == activity.id }) {
            activities[idx] = Attivita(
                id: activity.id, piantaId: activity.piantaId, nome: activity.nome,
                data: newDate, done: activity.done, rainAdjusted: activity.rainAdjusted,
                rainRescheduled: activity.rainRescheduled, userEvent: activity.userEvent,
                sourceAction: activity.sourceAction, note: activity.note, color: activity.color,
                recurrenceDays: activity.recurrenceDays, createdAt: activity.createdAt
            )
        }
        Task {
            do {
                try await repository.rescheduleAttivita(id: activity.id, date: newDate)
            } catch {
                if let idx = activities.firstIndex(where: { $0.id == activity.id }) {
                    activities[idx] = activity
                }
                loadError = lang.calendar.loadErrorMsg
            }
        }
    }

    private func agendaDateHeader(_ date: Date) -> some View {
        let isToday = calendar.isDateInToday(date)
        let isTomorrow = calendar.isDateInTomorrow(date)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: lang.dayDetail.dateLocale)
        formatter.dateFormat = "EEEE d MMMM"
        let label: String
        if isToday { label = lang.calendar.todayLabel }
        else if isTomorrow { label = lang.calendar.tomorrowLabel }
        else { label = formatter.string(from: date).capitalized }

        return HStack {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundColor(isToday ? AppTheme.primaryGreen : .secondary)
            Spacer()
        }
    }

    // MARK: - Helpers

    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: lang.dayDetail.dateLocale)
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonth).capitalized
    }

    /// Meteo del mese visualizzato (solo badge pioggia/gelo del calendario, nessuna scrittura).
    private func loadMonthWeather() async {
        let cal = Calendar.current
        let components = cal.dateComponents([.year, .month], from: currentMonth)
        guard let monthStart = cal.date(from: components),
              let to = cal.date(byAdding: .month, value: 1, to: monthStart),
              let from = cal.date(byAdding: .day, value: -7, to: monthStart) else { return }

        var fetched: [String: Double] = [:]
        var frost: [String: Double] = [:]
        for orto in orti {
            if orto.interno { continue }
            guard let lat = orto.latitudine, let lon = orto.longitudine else { continue }
            let weather = (try? await OpenMeteoClient.shared.fetchDaily(
                latitude: lat, longitude: lon, from: from, to: to,
                rainThreshold: OpenMeteoClient.configuredRainThreshold)) ?? DailyWeather()
            for (k, v) in weather.rainDays { fetched[k] = max(fetched[k] ?? 0, v) }
            for (k, v) in weather.frostDays { frost[k] = min(frost[k] ?? v, v) }
        }
        rainDays = fetched
        frostDays = frost
    }

    /// Assorbimento pioggia su finestra fissa [oggi-7, oggi], indipendente dal mese mostrato.
    /// Usa solo pioggia osservata (giorni <= oggi). Non scrive se offline.
    private func applyRainRescheduling() async {
        guard !isOffline else { return }
        if orti.isEmpty { await loadFiltersData() }
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        guard let windowStart = cal.date(byAdding: .day, value: -7, to: today),
              let weatherFrom = cal.date(byAdding: .day, value: -8, to: today) else { return }

        guard let windowActivities = try? await repository.fetchAttivita(from: windowStart, to: today) else { return }

        var observed: [String: Double] = [:]
        for orto in orti {
            // Giardini interni: nessuna riprogrammazione irrigazione in base alla pioggia
            if orto.interno { continue }
            guard let lat = orto.latitudine, let lon = orto.longitudine else { continue }
            let weather = (try? await OpenMeteoClient.shared.fetchDaily(
                latitude: lat, longitude: lon, from: weatherFrom, to: today,
                rainThreshold: OpenMeteoClient.configuredRainThreshold)) ?? DailyWeather()
            for (k, v) in weather.rainDays { observed[k] = max(observed[k] ?? 0, v) }
        }

        let actions = RainAdjuster.computeRescheduling(activities: windowActivities, rainDays: observed)
        guard !actions.isEmpty else { return }

        // Per serie (pianta + nome) si sposta la serie una sola volta, in base all'occorrenza assorbita più recente.
        var bySeries: [String: [RescheduleAction]] = [:]
        for action in actions {
            bySeries["\(action.piantaId.uuidString)|\(action.nome)", default: []].append(action)
        }

        var successCount = 0
        for (_, group) in bySeries {
            let sorted = group.sorted { $0.absorbedDate < $1.absorbedDate }
            guard let latest = sorted.last else { continue }
            do {
                try await repository.shiftSeries(
                    piantaId: latest.piantaId, nome: latest.nome,
                    after: latest.absorbedDate, firstNewDate: latest.newDate)
            } catch { continue }
            for action in sorted {
                if (try? await repository.markRainAbsorbed(id: action.absorbedId)) != nil {
                    successCount += 1
                }
            }
        }

        await reloadActivitiesForMode()

        if successCount > 0 {
            rainRescheduledCount = successCount
            withAnimation { showRainToast = true }
            Task {
                try? await Task.sleep(for: .seconds(4))
                withAnimation { showRainToast = false }
            }
        }
    }

    /// Ricarica le attività visibili dopo scritture in background (senza rilanciare meteo/promemoria).
    private func reloadActivitiesForMode() async {
        if viewMode == .agenda {
            let today = calendar.startOfDay(for: Date())
            if let from = calendar.date(byAdding: .day, value: -30, to: today),
               let to = calendar.date(byAdding: .day, value: 365, to: today),
               let fresh = try? await repository.fetchAttivita(from: from, to: to) {
                activities = fresh
            }
        } else if let refreshed = try? await repository.fetchAttivita(date: currentMonth) {
            activities = refreshed
            LocalCache.save(refreshed, key: LocalCache.monthKey(for: currentMonth))
        }
    }

    /// Promemoria (prossimi 7 giorni) e widget, alimentati da una query per intervallo
    /// indipendente dal mese mostrato. Se la rete manca, si lasciano invariati.
    private func refreshReminders() async {
        let today = calendar.startOfDay(for: Date())
        guard let end = calendar.date(byAdding: .day, value: 7, to: today),
              let upcoming = try? await repository.fetchAttivita(from: today, to: end) else { return }
        await NotificationManager.shared.reschedule(activities: upcoming)
        WidgetDataExporter.export(activities: upcoming, piante: piante)
    }

    /// Caricamento completo: attività della vista, assorbimento pioggia e promemoria.
    /// Usato all'apertura del tab e su pull-to-refresh / Riprova (non ad ogni cambio mese).
    private func fullRefresh() async {
        if viewMode == .agenda { await loadAllActivities() } else { await loadMonth() }
        await applyRainRescheduling()
        await refreshReminders()
    }

    private func loadAllActivities() async {
        isLoading = true
        if orti.isEmpty { await loadFiltersData() }
        let today = calendar.startOfDay(for: Date())
        do {
            guard let from = calendar.date(byAdding: .day, value: -30, to: today),
                  let to = calendar.date(byAdding: .day, value: 365, to: today) else { throw RepositoryError.invalidDate }
            activities = try await repository.fetchAttivita(from: from, to: to)
            loadError = nil
            isOffline = false
        } catch {
            loadError = lang.calendar.loadErrorMsg
        }
        isLoading = false
    }

    private func loadFiltersData() async {
        guard let userId = authManager.user?.id else { return }
        if let fetchedOrti = try? await repository.fetchOrti(userId: userId) {
            orti = fetchedOrti
            LocalCache.save(fetchedOrti, key: LocalCache.ortiKey)
        } else {
            orti = LocalCache.load([Orto].self, key: LocalCache.ortiKey) ?? []
        }
        if let fetchedPiante = try? await repository.fetchAllPiante(userId: userId) {
            piante = fetchedPiante
            LocalCache.save(fetchedPiante, key: LocalCache.pianteKey)
        } else {
            piante = LocalCache.load([PiantaColtivata].self, key: LocalCache.pianteKey) ?? []
        }
    }

    private func loadMonth() async {
        isLoading = true
        if orti.isEmpty { await loadFiltersData() }
        let cacheKey = LocalCache.monthKey(for: currentMonth)
        do {
            activities = try await repository.fetchAttivita(date: currentMonth)
            LocalCache.save(activities, key: cacheKey)
            loadError = nil
            isOffline = false
        } catch {
            if let cached = LocalCache.load([Attivita].self, key: cacheKey) {
                activities = cached
                isOffline = true
                loadError = nil
            } else {
                loadError = lang.calendar.loadErrorMsg
                isOffline = false
            }
        }
        await loadMonthWeather()
        isLoading = false
        await refreshReminders()
    }
}

#Preview {
    CalendarGridView()
        .environment(SupabaseRepository.shared)
        .environment(AuthManager.shared)
        .environment(LanguageManager.shared)
}
