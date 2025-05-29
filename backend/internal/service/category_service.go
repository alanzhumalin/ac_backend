package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/repository"
)

type CategoryService interface {
	Create(*dto.CreateNewCategoryDTO) (*database.Category, error)
	Delete(*dto.DeleteNewCategoryDTO) error
	Get() ([]database.Category, error)
}

type categoryService struct {
	repo repository.CategoryRepository
}

func NewCategoryService(repo repository.CategoryRepository) CategoryService {
	return &categoryService{repo: repo}
}

func (s *categoryService) Create(c *dto.CreateNewCategoryDTO) (*database.Category, error) {
	category := &database.Category{
		Name:     c.Name,
		ImageURL: c.ImageURL,
		ParentID: c.ParentID,
	}
	err := s.repo.Create(category)
	return category, err
}

func (s *categoryService) Delete(c *dto.DeleteNewCategoryDTO) error {
	return s.repo.Delete(c.ID)
}

func (s *categoryService) Get() ([]database.Category, error) {
	return s.repo.GetAllCategory()
}
