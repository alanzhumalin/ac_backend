package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/repository"
)

type BrandService interface {
	CreateBrand(c *dto.CreateNewBrandDTO) error
	DeleteBrand(d *dto.DeleteBrandDTO) error
	GetAllBrand() ([]database.Brand, error)
}

type brandService struct {
	repo repository.BrandRepository
}

func NewBrandService(repo repository.BrandRepository) BrandService {
	return &brandService{repo: repo}
}

func (s *brandService) CreateBrand(c *dto.CreateNewBrandDTO) error {
	brand := &database.Brand{Name: c.Name, ImageURL: c.ImageURL}

	return s.repo.Create(brand)
}

func (s *brandService) GetAllBrand() ([]database.Brand, error) {
	brands, err := s.repo.GetAllBrand()
	return brands, err
}

func (s *brandService) DeleteBrand(d *dto.DeleteBrandDTO) error {
	return s.repo.Delete(d.ID)
}
