package repository

import (
	"acousticsapp/internal/database"

	"gorm.io/gorm"
)

type ProjectRepository interface {
	GetAllProjects() ([]database.Project, error)
	UpdateProject(p *database.Project,
		deleteMediaIDs []uint,
		newMedia []database.ProjectMedia) error
	CreateNewProjectTx(project *database.Project, media []database.ProjectMedia) error
	DeleteProjectByID(id uint) error
}

type projectRepository struct {
	db *gorm.DB
}

func NewProjectRepository(db *gorm.DB) ProjectRepository {
	return &projectRepository{db: db}
}

func (r projectRepository) GetAllProjects() ([]database.Project, error) {
	var project []database.Project
	err := r.db.Preload("Media").Find(&project).Error
	return project, err
}

func (r projectRepository) UpdateProject(p *database.Project, deleteMediaIDs []uint, newMedia []database.ProjectMedia) error {
	tx := r.db.Begin()

	if err := tx.Model(&database.Project{}).Where("id = ?", p.ID).Updates(p).Error; err != nil {
		tx.Rollback()
		return err
	}

	if len(deleteMediaIDs) > 0 {
		if err := tx.Where("id IN ?", deleteMediaIDs).Delete(&database.ProjectMedia{}).Error; err != nil {
			tx.Rollback()
			return err
		}
	}

	if len(newMedia) > 0 {
		if err := tx.Create(&newMedia).Error; err != nil {
			tx.Rollback()
			return err
		}
	}

	return tx.Commit().Error
}

func (r projectRepository) CreateNewProjectTx(project *database.Project, media []database.ProjectMedia) error {
	tx := r.db.Begin()

	if err := tx.Create(project).Error; err != nil {
		tx.Rollback()
		return err
	}

	if len(media) > 0 {
		for i := range media {
			media[i].ProjectID = project.ID
		}
		if err := tx.Create(&media).Error; err != nil {
			tx.Rollback()
			return err
		}
	}

	return tx.Commit().Error
}

func (r projectRepository) DeleteProjectByID(id uint) error {
	return r.db.Delete(&database.Project{}, id).Error
}
