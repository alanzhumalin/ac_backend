package repository

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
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
	ChangeProductDetails(d dto.ChangeProductDetailDTO) error
	Update(p *database.Product, deleteMediaIDs []uint, newMedia []dto.ProductMedia) error
}

type productRepository struct {
	db *gorm.DB
}

func NewProductRepository(db *gorm.DB) ProductRepository {
	return &productRepository{db: db}
}

func (r *productRepository) ChangeProductDetails(d dto.ChangeProductDetailDTO) error {
	return r.db.Model(&database.Product{}).Where("id = ?", d.ID).Updates(database.Product{
		Name:        d.Name,
		Description: d.Description,
		Price:       d.Price,
		BrandID:     d.BrandID,
		CategoryID:  d.CategoryID,
	}).Error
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
func (r *productRepository) Update(p *database.Product, deleteMediaIDs []uint, newMedia []dto.ProductMedia) error {
	tx := r.db.Begin()

	if err := tx.Model(&database.Product{}).Where("id = ?", p.ID).Updates(p).Error; err != nil {
		tx.Rollback()
		return err
	}

	if len(deleteMediaIDs) > 0 {
		if err := tx.Where("id IN ?", deleteMediaIDs).Delete(&database.ProductMedia{}).Error; err != nil {
			tx.Rollback()
			return err
		}
	}

	if len(newMedia) > 0 {
		var records []database.ProductMedia
		for _, m := range newMedia {
			records = append(records, database.ProductMedia{
				ProductID: p.ID,
				MediaURL:  m.MediaURL,
				MediaType: m.MediaType,
			})
		}
		if err := tx.Create(&records).Error; err != nil {
			tx.Rollback()
			return err
		}
	}

	return tx.Commit().Error
}
