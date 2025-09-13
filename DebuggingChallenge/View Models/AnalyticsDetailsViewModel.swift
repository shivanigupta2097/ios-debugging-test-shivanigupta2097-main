import Combine

class AnalyticsDetailsViewModel: ObservableObject {
    @Published var recentProjects: [Project] = []
    @Published var isLoading: Bool = false
    let projectService: ProjectService

    init(projectService: ProjectService) {
        self.projectService = projectService
    }

    func loadRecentProjects() {
        Task {
            await MainActor.run {
                isLoading = true
            }
            let projects = await projectService.fetchProjects()
            await MainActor.run {
                recentProjects = projects
                isLoading = false
            }
        }
    }
}
