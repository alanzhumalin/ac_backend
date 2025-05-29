package repository

import (
	"acousticsapp/internal/database"
	"strings"

	"gorm.io/gorm"
)

type ProductRepository interface {
	Create(*database.Product) error
	Delete(id uint) error
	AddMedia(*database.ProductMedia) error
	GetAllProducts(limit, offset int) ([]database.Product, int64, error)
	GetFilteredSortedProducts(
		brandID, categoryID uint, name string,
		minPrice, maxPrice float64,
		sortBy, order string,
		limit, offset int,
	) ([]database.Product, int64, error)
}

type productRepository struct {
	db *gorm.DB
}

func NewProductRepository(db *gorm.DB) ProductRepository {
	return &productRepository{db: db}
}

func (r *productRepository) Create(p *database.Product) error {
	err := r.db.Create(p).Error
	return err
}

func (r *productRepository) Delete(id uint) error {
	return r.db.Delete(&database.Product{}, id).Error
}
func (r *productRepository) AddMedia(media *database.ProductMedia) error {
	return r.db.Create(media).Error
}
func (r *productRepository) GetAllProducts(limit, offset int) ([]database.Product, int64, error) {
	var products []database.Product
	var total int64

	r.db.Model(&database.Product{}).Count(&total)

	err := r.db.
		Preload("Media").
		Preload("Brand").
		Preload("Category").
		Limit(limit).
		Offset(offset).
		Find(&products).Error

	return products, total, err
}

func (r *productRepository) GetFilteredSortedProducts(
	brandID, categoryID uint, name string,
	minPrice, maxPrice float64,
	sortBy, order string,
	limit, offset int,
) ([]database.Product, int64, error) {
	var products []database.Product
	var total int64

	query := r.db.Model(&database.Product{})

	if brandID > 0 {
		query = query.Where("brand_id = ?", brandID)
	}
	if categoryID > 0 {
		query = query.Where("category_id = ?", categoryID)
	}
	if name != "" {
		query = query.Where("LOWER(name) LIKE ?", "%"+strings.ToLower(name)+"%")
	}
	if minPrice > 0 {
		query = query.Where("price >= ?", minPrice)
	}
	if maxPrice > 0 {
		query = query.Where("price <= ?", maxPrice)
	}

	query.Count(&total)

	if sortBy != "" {
		query = query.Order(sortBy + " " + order)
	}

	err := query.
		Preload("Media").
		Preload("Brand").
		Preload("Category").
		Limit(limit).
		Offset(offset).
		Find(&products).Error

	return products, total, err
}
