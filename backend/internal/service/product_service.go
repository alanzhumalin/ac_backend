package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/repository"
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
}

type productService struct {
	repo repository.ProductRepository
}

func NewProductService(repo repository.ProductRepository) ProductService {
	return &productService{repo: repo}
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

	if err := s.repo.Create(product); err != nil {
		return err
	}

	for _, m := range c.Media {
		media := &database.ProductMedia{
			ProductID: product.ID,
			MediaURL:  m.MediaURL,
			MediaType: m.MediaType,
		}
		if err := s.repo.AddMedia(media); err != nil {
			return err
		}
	}

	return nil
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
	return s.repo.Update(product, d.DeleteMediaIDs, d.Media)
}
