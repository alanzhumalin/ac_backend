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
	if err := r.db.Where("parent_id IS NULL").Find(&categories).Error; err != nil {
		return nil, err
	}
	for i := range categories {
		if err := loadChildren(r.db, &categories[i]); err != nil {
			return nil, err
		}
	}
	return categories, nil
}

func loadChildren(db *gorm.DB, category *database.Category) error {
	if err := db.Where("parent_id = ?", category.ID).Find(&category.Children).Error; err != nil {
		return err
	}
	for i := range category.Children {
		if err := loadChildren(db, &category.Children[i]); err != nil {
			return err
		}
	}
	return nil
}
