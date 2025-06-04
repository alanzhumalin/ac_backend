package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/redis"
	"acousticsapp/internal/repository"
	"context"
	"fmt"
	"strconv"
	"time"
)

type ProductService interface {
	Create(*dto.CreateProductDTO) error
	Delete(*dto.DeleteProductDTO) error
	GetAllProducts(limit, offset int) ([]database.Product, int64, error)
	GetFilteredSortedProducts(
		brandID, categoryID uint, name string,
		minPrice, maxPrice float64,
		sortBy, order string,
		limit, offset int,
	) ([]database.Product, int64, error)
	Update(d *dto.UpdateProductDTO) error
	IncrementViewCount(productID string) error
	GetProductByID(ID uint) (database.Product, error)
	IncrementCategoryView(userID uint, categoryID uint) error
}

type productService struct {
	repo repository.ProductRepository
}

func NewProductService(repo repository.ProductRepository) ProductService {
	return &productService{repo: repo}
}

func (s *productService) GetProductByID(ID uint) (database.Product, error) {
	return s.repo.GetProductByID(ID)
}

func (s *productService) IncrementViewCount(productID string) error {
	return s.repo.IncrementViewCount(productID)
}
func (s *productService) IncrementCategoryView(userID uint, categoryID uint) error {
	ctx := context.Background()
	key := fmt.Sprintf("user:%d:category_views", userID)
	member := strconv.FormatUint(uint64(categoryID), 10)

	return redis.Client.ZIncrBy(ctx, key, 1, member).Err()
}
func (s productService) Create(c *dto.CreateProductDTO) error {
	product := &database.Product{
		Name:        c.Name,
		Description: c.Description,
		Price:       c.Price,
		BrandID:     c.BrandID,
		CategoryID:  c.CategoryID,
		CreatedAt:   time.Now(),
	}

	var mediaRecords []database.ProductMedia
	for _, m := range c.Media {
		mediaRecords = append(mediaRecords, database.ProductMedia{
			MediaURL:  m.MediaURL,
			MediaType: m.MediaType,
		})
	}

	return s.repo.CreateWithMediaTx(product, mediaRecords)
}

func (s productService) Delete(c *dto.DeleteProductDTO) error {
	err := s.repo.Delete(c.ID)
	return err
}

func (s productService) GetAllProducts(limit, offset int) ([]database.Product, int64, error) {
	return s.repo.GetAllProducts(limit, offset)
}

func (s productService) GetFilteredSortedProducts(
	brandID, categoryID uint, name string,
	minPrice, maxPrice float64,
	sortBy, order string,
	limit, offset int,
) ([]database.Product, int64, error) {
	return s.repo.GetFilteredSortedProducts(brandID, categoryID, name, minPrice, maxPrice, sortBy, order, limit, offset)
}

func (s *productService) Update(d *dto.UpdateProductDTO) error {
	product := &database.Product{
		ID:          d.ID,
		Name:        d.Name,
		Description: d.Description,
		Price:       d.Price,
		BrandID:     d.BrandID,
		CategoryID:  d.CategoryID,
		UpdatedAt:   time.Now(),
	}

	var mediaRecords []database.ProductMedia
	for _, m := range d.Media {
		mediaRecords = append(mediaRecords, database.ProductMedia{
			ProductID: d.ID,
			MediaURL:  m.MediaURL,
			MediaType: m.MediaType,
		})
	}

	return s.repo.Update(product, d.DeleteMediaIDs, mediaRecords)
}
