import Combine

class AnalyticsViewModel: ObservableObject {
    @Published var analyticsDetails: [AnalyticsDetails] = []
    @Published var recentProjects: [Project] = []
    @Published var isLoading: Bool = false
    let analyticsService: AnalyticsService
    let projectService: ProjectService
    private var currentTask: Task<Void, Never>?

    init(analyticsService: AnalyticsService, projectService: ProjectService) {
        self.analyticsService = analyticsService
        self.projectService = projectService
    }

    func loadAnalytics() {
        // Cancel any existing task
        currentTask?.cancel()
        
        currentTask = Task {
            await MainActor.run {
                isLoading = true
            }
            
            let details = await analyticsService.fetchAnalyticsDetails()
            let projects = await projectService.fetchProjects()
            
            // Check if task was cancelled
            guard !Task.isCancelled else { return }
            
            await MainActor.run {
                analyticsDetails = details
                recentProjects = projects
                isLoading = false
            }
        }
    }
    
    deinit {
        currentTask?.cancel()
    }
}
