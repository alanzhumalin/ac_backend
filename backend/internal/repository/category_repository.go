package repository

import (
	"acousticsapp/internal/database"

	"gorm.io/gorm"
)

type CategoryRepository interface {
	Create(*database.Category) error
	Delete(id uint) error
	GetAllCategory() ([]database.Category, error)
}

type categoryRepository struct {
	db *gorm.DB
}

func NewCategoryRepository(db *gorm.DB) CategoryRepository {
	return &categoryRepository{db: db}
}

func (r *categoryRepository) Create(c *database.Category) error {
	return r.db.Create(c).Error
}

func (r *categoryRepository) Delete(id uint) error {
	return r.db.Delete(&database.Category{}, id).Error
}

func (r *categoryRepository) GetAllCategory() ([]database.Category, error) {
	var categories []database.Category
	err := r.db.Preload("Children").Where("parent_id IS NULL").Find(&categories).Error
	return categories, err
}
