package repository

import (
	"acousticsapp/internal/database"

	"gorm.io/gorm"
)

type BrandRepository interface {
	Create(*database.Brand) error
	Delete(id uint) error
	GetAllBrand() ([]database.Brand, error)
}

type brandRepository struct {
	db *gorm.DB
}

func NewBrandRepository(db *gorm.DB) BrandRepository {
	return &brandRepository{db: db}
}

func (r *brandRepository) Create(brand *database.Brand) error {
	return r.db.Create(brand).Error
}

func (r *brandRepository) Delete(id uint) error {
	return r.db.Delete(&database.Brand{}, id).Error
}
func (r *brandRepository) GetAllBrand() ([]database.Brand, error) {
	var brands []database.Brand
	err := r.db.Find(&brands).Error
	return brands, err
}
