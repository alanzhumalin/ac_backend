package repository

import (
	"acousticsapp/internal/database"

	"gorm.io/gorm"
)

type CityRepository interface {
	Create(*database.City) error
	Delete(id uint) error
	GetAllCities() ([]database.City, error)
}

type cityRepository struct {
	db *gorm.DB
}

func NewCityRepository(db *gorm.DB) CityRepository {
	return &cityRepository{db: db}
}

func (r *cityRepository) Create(city *database.City) error {
	return r.db.Create(city).Error
}
func (r *cityRepository) Delete(id uint) error {
	return r.db.Delete(&database.City{}, id).Error
}
func (r *cityRepository) GetAllCities() ([]database.City, error) {
	var cities []database.City

	err := r.db.Find(&cities).Error

	return cities, err
}
