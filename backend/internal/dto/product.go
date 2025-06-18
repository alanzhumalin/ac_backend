package dto

import (
	"acousticsapp/internal/database"
	"time"
)

type CreateProductDTO struct {
	Name        string         `json:"name"`
	Description string         `json:"description"`
	Price       float64        `json:"price"`
	BrandID     uint           `json:"brand_id"`
	CategoryID  uint           `json:"category_id"`
	Media       []ProductMedia `json:"media"`
}

type DeleteProductDTO struct {
	ID uint `json:"id"`
}

type ChangeProductDetailDTO struct {
	ID          uint    `json:"id"`
	Name        string  `json:"name"`
	Description string  `json:"description"`
	Price       float64 `json:"price"`
	BrandID     uint    `json:"brand_id"`
	CategoryID  uint    `json:"category_id"`
}

type NewProductMediaRequest struct {
	MediaURL  string `json:"media_url"`
	MediaType string `json:"media_type"`
}

type UpdateProductDTO struct {
	ID             uint           `json:"id"`
	Name           string         `json:"name"`
	Description    string         `json:"description"`
	Price          float64        `json:"price"`
	BrandID        uint           `json:"brand_id"`
	CategoryID     uint           `json:"category_id"`
	DeleteMediaIDs []uint         `json:"delete_media_ids"`
	Media          []ProductMedia `json:"media"`
}

type ProductMedia struct {
	MediaURL  string
	MediaType string
}

type PaginatedProductsResponse struct {
	TotalCount int64              `json:"total_count"`
	Page       int                `json:"page"`
	Limit      int                `json:"limit"`
	Products   []SimpleProductDTO `json:"products"`
}

type CreatedProductResponseDTO struct {
	Name        string  `json:"name"`
	Description string  `json:"description"`
	Price       float64 `json:"price"`
	BrandID     uint    `json:"brand_id"`
	CategoryID  uint    `json:"category_id"`
}

type SimpleProductDTO struct {
	ID          uint                    `json:"id"`
	Name        string                  `json:"name"`
	Description string                  `json:"description"`
	Price       float64                 `json:"price"`
	BrandID     uint                    `json:"brand_id"`
	Brand       database.Brand          `json:"brand"`
	CategoryID  uint                    `json:"category_id"`
	Category    SimpleCategoryDTO       `json:"category"`
	Media       []database.ProductMedia `json:"media"`
	ViewCount   uint                    `json:"view_count"`
	CreatedAt   time.Time               `json:"created_at"`
	UpdatedAt   time.Time               `json:"updated_at"`
}

type GetProductByIDDTO struct {
	ID uint `json:"id"`
}

func ToSimpleProductDTO(d database.Product) SimpleProductDTO {
	return SimpleProductDTO{
		ID:          d.ID,
		Name:        d.Name,
		Description: d.Description,
		Price:       d.Price,
		BrandID:     d.BrandID,
		Brand:       d.Brand,
		CategoryID:  d.CategoryID,
		Category:    toSimpleCategoryDTO(d.Category),
		Media:       d.Media,
		ViewCount:   d.ViewCount,
		CreatedAt:   d.CreatedAt,
		UpdatedAt:   d.UpdatedAt,
	}
}
func ToSimpleProductDTOs(products []database.Product) []SimpleProductDTO {
	result := make([]SimpleProductDTO, len(products))
	for i, p := range products {
		result[i] = ToSimpleProductDTO(p)
	}
	return result
}
