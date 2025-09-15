import Combine

class ProjectsViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var isLoading: Bool = false
    let projectService: ProjectService
    private var currentTask: Task<Void, Never>?

    init(projectService: ProjectService) {
        self.projectService = projectService
    }

    func loadProjects() {
        // Cancel any existing task
        currentTask?.cancel()
        
        currentTask = Task {
            await MainActor.run {
                isLoading = true
            }
            
            let fetchedProjects = await projectService.fetchProjects()
            
            // Check if task was cancelled
            guard !Task.isCancelled else { return }
            
            await MainActor.run {
                projects = fetchedProjects
                isLoading = false
            }
        }
    }
    
    deinit {
        currentTask?.cancel()
    }
}
