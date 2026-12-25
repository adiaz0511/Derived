import SwiftUI

struct MenuBarPanel: View {
    let model: AppModel
    let softwareUpdateController: SoftwareUpdateController
    let agentToolsUpdateController: AgentToolsUpdateController

    @State private var page = Page.home
    @State private var cleanupRequest: CleanupRequest?
    @State private var isShowingAgentToolsUpdate = false
    @State private var showEstimate = true

    private enum Page: Equatable {
        case home, settings, review, category(CleanupCategory, fromReview: Bool)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 12) {
                        contents
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 10)
                    .id(PanelScrollTarget.top)
                    Color.clear.frame(height: 0).id(PanelScrollTarget.bottom)
                }
                .onChange(of: page) { proxy.scrollTo(PanelScrollTarget.top, anchor: .top) }
                #if DEBUG
                .onReceive(NotificationCenter.default.publisher(for: .panelStressScroll)) { notification in
                    if let target = notification.userInfo?["target"] as? String {
                        proxy.scrollTo(PanelScrollTarget(rawValue: target) ?? .top)
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: .panelStressDisclosure)) { notification in
                    if let raw = notification.userInfo?["category"] as? String,
                       let category = CleanupCategory(rawValue: raw) {
                        page = notification.userInfo?["isExpanded"] as? Bool == true
                            ? .category(category, fromReview: false) : .home
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: .panelStressAutomationDisclosure)) { _ in
                    page = .settings
                }
                #endif
            }
            Divider()
            if page == .settings {
                SettingsFooter(softwareUpdateController: softwareUpdateController)
            } else {
                PanelFooter(model: model, reviewing: page == .review, action: reviewOrConfirm)
            }
        }
        .frame(width: DesignMetrics.panelWidth, height: DesignMetrics.panelHeight)
        .background(.regularMaterial)
        .cleanupExecution(model: model, request: $cleanupRequest)
        .onChange(of: model.lastCleanupReport?.id) { page = .home }
        .sheet(isPresented: $isShowingAgentToolsUpdate) {
            AgentToolsUpdateView(controller: agentToolsUpdateController) { isShowingAgentToolsUpdate = false }
        }
        .task {
            if model.report == nil { await model.scan() }
            await agentToolsUpdateController.checkIfNeeded()
        }
    }

    @ViewBuilder private var header: some View {
        switch page {
        case .home:
            PanelHeader(model: model) { page = .settings }
        case .review:
            PanelBackButton(title: "Review cleanup") { page = .home }
        case .settings:
            PanelBackButton(title: "Settings") { page = .home }
        case .category(let category, let review):
            PanelBackButton(title: category.title, backTitle: review ? "Review" : "Derived") {
                page = review ? .review : .home
            }
        }
    }

    @ViewBuilder private var contents: some View {
        switch page {
        case .home:
            StorageSummaryCard(snapshot: model.storageSnapshot)
            AgentToolsUpdateCard(controller: agentToolsUpdateController) { isShowingAgentToolsUpdate = true }
            PanelStatusBanner(report: model.report)
            CleanupOverview(model: model) { page = .category($0, fromReview: false) }
        case .category(let category, _):
            CleanupCategoryDetail(category: category, model: model).id(category)
        case .review:
            StorageSummaryCard(snapshot: model.storageSnapshot, selectedBytes: model.selectedBytes, estimate: $showEstimate)
            CleanupReview(model: model) { page = .category($0, fromReview: true) }
        case .settings:
            PanelSettings(model: model, agentToolsUpdateController: agentToolsUpdateController) { isShowingAgentToolsUpdate = true }
        }
    }

    private func reviewOrConfirm() {
        guard !model.isCleaning, !model.isScanning, !model.selectedItems.isEmpty else { return }
        guard page == .review else {
            showEstimate = true
            page = .review
            return
        }
        cleanupRequest = CleanupRequest(
            scope: .selectedItemsAcrossAllCategories,
            preview: model.cleanupPreview(for: model.selectedItems)
        )
    }
}
