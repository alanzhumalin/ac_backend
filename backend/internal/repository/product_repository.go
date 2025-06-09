package repository

import (
	"acousticsapp/internal/database"
	"context"
	"fmt"
	"strings"

	rds "acousticsapp/internal/redis"

	"gorm.io/gorm"
)

type ProductRepository interface {
	CreateWithMediaTx(product *database.Product, media []database.ProductMedia) error
	Delete(id uint) error
	GetAllProducts(limit, offset int) ([]database.Product, int64, error)
	GetFilteredSortedProducts(
		brandID, categoryID uint, name string,
		minPrice, maxPrice float64,
		sortBy, order string,
		limit, offset int,
	) ([]database.Product, int64, error)
	Update(p *database.Product,
		deleteMediaIDs []uint,
		newMedia []database.ProductMedia) error
	IncrementViewCount(productID string) error
	GetProductByID(id uint) (database.Product, error)
}

type productRepository struct {
	db *gorm.DB
}

func NewProductRepository(db *gorm.DB) ProductRepository {
	return &productRepository{db: db}
}
func (r *productRepository) IncrementViewCount(productID string) error {
	ctx := context.Background()
	key := fmt.Sprintf("product:%s:view_count", productID)
	return rds.Client.Incr(ctx, key).Err()
}
func (r *productRepository) CreateWithMediaTx(product *database.Product, media []database.ProductMedia) error {
	tx := r.db.Begin()

	if err := tx.Create(product).Error; err != nil {
		tx.Rollback()
		return err
	}

	if len(media) > 0 {
		for i := range media {
			media[i].ProductID = product.ID
		}
		if err := tx.Create(&media).Error; err != nil {
			tx.Rollback()
			return err
		}
	}

	return tx.Commit().Error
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

func (r *productRepository) GetProductByID(id uint) (database.Product, error) {
	var product database.Product
	err := r.db.
		Preload("Media").
		Preload("Brand").
		Preload("Category").
		First(&product, id).Error
	return product, err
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
		var ids []uint
		err := r.db.Raw(`
			WITH RECURSIVE subcats AS (
				SELECT id FROM categories WHERE id = ?
				UNION ALL
				SELECT c.id FROM categories c
				JOIN subcats s ON c.parent_id = s.id
			)
			SELECT id FROM subcats
		`, categoryID).Scan(&ids).Error

		if err != nil {
			return nil, 0, err
		}

		if len(ids) > 0 {
			query = query.Where("category_id IN ?", ids)
		}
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

func (r *productRepository) Update(
	p *database.Product,
	deleteMediaIDs []uint,
	newMedia []database.ProductMedia,
) error {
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
		if err := tx.Create(&newMedia).Error; err != nil {
			tx.Rollback()
			return err
		}
	}

	return tx.Commit().Error
}
