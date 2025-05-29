package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/repository"
	"time"
)

type ProductService interface {
	Create(*dto.CreateProductDTO) (*dto.CreatedProductResponseDTO, error)
	Delete(*dto.DeleteProductDTO) error
	GetAllProducts(limit, offset int) ([]database.Product, int64, error)
	GetFilteredSortedProducts(
		brandID, categoryID uint, name string,
		minPrice, maxPrice float64,
		sortBy, order string,
		limit, offset int,
	) ([]database.Product, int64, error)
}

type productService struct {
	repo repository.ProductRepository
}

func NewProductService(repo repository.ProductRepository) ProductService {
	return &productService{repo: repo}
}

func (s productService) Create(c *dto.CreateProductDTO) (*dto.CreatedProductResponseDTO, error) {
	product := &database.Product{
		Name:        c.Name,
		Description: c.Description,
		Price:       c.Price,
		BrandID:     c.BrandID,
		CategoryID:  c.CategoryID,
		CreatedAt:   time.Now(),
	}

	if err := s.repo.Create(product); err != nil {
		return nil, err
	}

	for _, m := range c.Media {
		media := &database.ProductMedia{
			ProductID: product.ID,
			MediaURL:  m.MediaURL,
			MediaType: m.MediaType,
		}
		if err := s.repo.AddMedia(media); err != nil {
			return nil, err
		}
	}

	return &dto.CreatedProductResponseDTO{
		Name:        c.Name,
		Description: c.Description,
		Price:       c.Price,
		BrandID:     c.BrandID,
		CategoryID:  c.CategoryID,
	}, nil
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
