import Combine

class ProjectsViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var isLoading: Bool = false
    let projectService: ProjectService

    init(projectService: ProjectService) {
        self.projectService = projectService
    }

    func loadProjects() {
        Task {
            await MainActor.run{
                isLoading = true
            }
            let fetchedProjects = await projectService.fetchProjects()
            await MainActor.run {
                projects = fetchedProjects
                
                isLoading = false
            }
        }
    }
}
