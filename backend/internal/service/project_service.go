package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/repository"
	"time"
)

type ProjectService interface {
	GetAllProjects() ([]database.Project, error)
	UpdateProject(d *dto.UpdateProjectDTO) error
	CreateNewProject(*dto.CreateNewProjectDTO) error
	DeleteProjectByID(*dto.DeleteProjectByIDDTO) error
}

type projectService struct {
	repo repository.ProjectRepository
}

func NewProjectService(r repository.ProjectRepository) ProjectService {
	return projectService{repo: r}
}

func (s projectService) GetAllProjects() ([]database.Project, error) {
	return s.repo.GetAllProjects()
}

func (s projectService) UpdateProject(d *dto.UpdateProjectDTO) error {
	project := &database.Project{
		ID:              d.ID,
		Title:           d.Title,
		Description:     d.Description,
		MiniDescription: d.MiniDescription,
		UpdatedAt:       time.Now(),
	}

	var mediaRecords []database.ProjectMedia

	for _, m := range d.Media {
		mediaRecords = append(mediaRecords, database.ProjectMedia{
			ProjectID: project.ID,
			MediaURL:  m.MediaURL,
			MediaType: m.MediaType,
		})
	}

	return s.repo.UpdateProject(project, d.DeleteMediaIDs, mediaRecords)
}

func (s projectService) CreateNewProject(d *dto.CreateNewProjectDTO) error {
	project := &database.Project{
		Title:           d.Title,
		MiniDescription: d.MiniDescription,
		Description:     d.Description,
		CreatedAt:       time.Now(),
	}

	var mediaRecords []database.ProjectMedia
	for _, m := range d.Media {
		mediaRecords = append(mediaRecords, database.ProjectMedia{
			MediaURL:  m.MediaURL,
			MediaType: m.MediaType,
		})
	}

	return s.repo.CreateNewProjectTx(project, mediaRecords)
}

func (s projectService) DeleteProjectByID(d *dto.DeleteProjectByIDDTO) error {
	return s.repo.DeleteProjectByID(d.ID)
}
