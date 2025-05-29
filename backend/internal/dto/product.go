package dto

import (
	"acousticsapp/internal/database"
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

type ChangeProductDTO struct {
}

type ProductMedia struct {
	MediaURL  string
	MediaType string
}

type PaginatedProductsResponse struct {
	TotalCount int64              `json:"total_count"`
	Page       int                `json:"page"`
	Limit      int                `json:"limit"`
	Products   []database.Product `json:"products"`
}

type CreatedProductResponseDTO struct {
	Name        string  `json:"name"`
	Description string  `json:"description"`
	Price       float64 `json:"price"`
	BrandID     uint    `json:"brand_id"`
	CategoryID  uint    `json:"category_id"`
}
