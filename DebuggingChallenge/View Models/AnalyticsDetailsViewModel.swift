import Combine

class AnalyticsDetailsViewModel: ObservableObject {
    @Published var recentProjects: [Project] = []
    @Published var isLoading: Bool = false
    let projectService: ProjectService
    private var currentTask: Task<Void, Never>?

    init(projectService: ProjectService) {
        self.projectService = projectService
    }

    func loadRecentProjects() {
        // Cancel any existing task
        currentTask?.cancel()
        
        currentTask = Task {
            await MainActor.run {
                isLoading = true
            }
            
            let projects = await projectService.fetchProjects()
            
            // Check if task was cancelled
            guard !Task.isCancelled else { return }
            
            await MainActor.run {
                recentProjects = projects
                isLoading = false
            }
        }
    }
    
    deinit {
        currentTask?.cancel()
    }
}
