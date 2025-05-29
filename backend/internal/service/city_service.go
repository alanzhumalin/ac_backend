package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/repository"
)

type CityService interface {
	Create(c *dto.CreateNewCityDTO) error
	Delete(d *dto.DeleteCityDTO) error
	GetAllCities() ([]database.City, error)
}

type cityService struct {
	repo repository.CityRepository
}

func NewCityService(c repository.CityRepository) CityService {
	return &cityService{repo: c}
}

func (s *cityService) Create(c *dto.CreateNewCityDTO) error {
	city := database.City{Name: c.Name}

	err := s.repo.Create(&city)

	return err
}

func (s *cityService) Delete(d *dto.DeleteCityDTO) error {
	return s.repo.Delete(d.ID)
}

func (s *cityService) GetAllCities() ([]database.City, error) {
	return s.repo.GetAllCities()
}
