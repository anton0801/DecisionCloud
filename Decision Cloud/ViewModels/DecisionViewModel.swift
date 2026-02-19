
import SwiftUI
import Combine

final class DecisionViewModel: ObservableObject {
    @Published var decisions: [Decision] = []
    @Published var settings: AppSettings = AppSettings()
    @Published var isSpinning = false
    @Published var showResult = false
    @Published var currentDecision: Decision?
    
    // Build screen state
    @Published var questionText = ""
    @Published var options: [DecisionOption] = [
        DecisionOption(text: ""), DecisionOption(text: "")
    ]
    
    private var spinTimer: Timer?
    
    init() {
        decisions = UserDefaultsManager.shared.loadDecisions()
        settings = UserDefaultsManager.shared.loadSettings()
        scheduleMonthlyCleanupIfNeeded()
    }
    
    func spinWheel(for decision: Decision, completion: @escaping (Decision) -> Void) {
        guard !decision.options.filter({ !$0.text.isEmpty }).isEmpty else { return }
        isSpinning = true
        HapticManager.shared.medium()
        
        // Capture a local mutable copy — safe to use in escaping closure
        var localDecision = decision
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) { [weak self] in
            guard let self else { return }
            let validOptions = localDecision.options.filter { !$0.text.isEmpty }
            localDecision.result = self.selectOption(from: validOptions)  // ✅ mutating local copy
            self.isSpinning = false
            HapticManager.shared.heavy()
            completion(localDecision)  // ✅ return the finished value
        }
    }

    func buildAndSpinDecision(completion: @escaping (Decision) -> Void) {
        let validOptions = options.filter { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }
        guard !questionText.trimmingCharacters(in: .whitespaces).isEmpty,
              validOptions.count >= 2 else { return }
        
        let d = Decision(question: questionText, options: validOptions)  // no longer needs `var`
        
        spinWheel(for: d) { [weak self] completed in   // ✅ pass by value, receive mutated copy back
            self?.saveDecision(completed)
            completion(completed)
        }
    }
    
    private func selectOption(from options: [DecisionOption]) -> String {
        switch settings.selectionMode {
        case .random:
            return options.randomElement()?.text ?? ""
        case .balanced:
            let pool = options.flatMap { Array(repeating: $0.text, count: $0.weight) }
            return pool.randomElement() ?? options.randomElement()?.text ?? ""
        }
    }
    
    func quickDecision(options: [String]) -> Decision {
        let opts = options.map { DecisionOption(text: $0) }
        var d = Decision(
            question: "Quick choice",
            options: opts,
            result: opts.randomElement()?.text,
            isQuick: true
        )
        d.result = selectOption(from: opts)
        saveDecision(d)
        HapticManager.shared.heavy()
        return d
    }
    
    // MARK: - CRUD
    
    func saveDecision(_ decision: Decision) {
        if let idx = decisions.firstIndex(where: { $0.id == decision.id }) {
            decisions[idx] = decision
        } else {
            decisions.insert(decision, at: 0)
        }
        persist()
    }
    
    func toggleFavorite(_ decision: Decision) {
        guard let idx = decisions.firstIndex(where: { $0.id == decision.id }) else { return }
        decisions[idx].isFavorite.toggle()
        persist()
    }
    
    func releaseDecision(_ id: UUID) {
        guard let idx = decisions.firstIndex(where: { $0.id == id }) else { return }
        decisions[idx].isReleased = true
        persist()
    }
    
    func deleteDecision(_ id: UUID) {
        decisions.removeAll { $0.id == id }
        persist()
    }
    
    func updateNote(for id: UUID, note: String) {
        guard let idx = decisions.firstIndex(where: { $0.id == id }) else { return }
        decisions[idx].note = note
        persist()
    }
    
    func clearAll() {
        decisions.removeAll()
        persist()
    }
    
    func saveSettings() {
        UserDefaultsManager.shared.saveSettings(settings)
    }
    
    private func persist() {
        UserDefaultsManager.shared.saveDecisions(decisions)
    }
    
    // MARK: - Computed
    
    var favoriteDecisions: [Decision] { decisions.filter { $0.isFavorite && !$0.isReleased } }
    var activeDecisions: [Decision] { decisions.filter { !$0.isReleased } }
    var releasedDecisions: [Decision] { decisions.filter { $0.isReleased } }
    var totalConfirmed: Int { decisions.filter { $0.result != nil }.count }
    
    var frequentTypes: String {
        let quick = decisions.filter { $0.isQuick }.count
        let normal = decisions.filter { !$0.isQuick }.count
        return quick > normal ? "Quick" : "Thoughtful"
    }
    
    // MARK: - Builder helpers
    
    func addOption() {
        guard options.count < 8 else { return }
        withAnimation(.spring()) { options.append(DecisionOption(text: "")) }
    }
    
    func removeOption(at id: UUID) {
        guard options.count > 2 else { return }
        withAnimation(.spring()) { options.removeAll { $0.id == id } }
    }
    
    func resetBuilder() {
        questionText = ""
        options = [DecisionOption(text: ""), DecisionOption(text: "")]
    }
    
    // MARK: - Notifications
    
    private func scheduleMonthlyCleanupIfNeeded() {
        guard settings.historyRetention == .monthly else { return }
        let month: TimeInterval = 30 * 24 * 3600
        decisions = decisions.filter { Date().timeIntervalSince($0.date) < month }
        persist()
    }
}
