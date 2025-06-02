package dto

import (
	"acousticsapp/internal/database"
	"time"
)

type ChangeRequestStatus struct {
	ID     uint   `json:"id"`
	Status string `json:"status"`
}
type CreateRequestItem struct {
	ProductID uint    `json:"product_id"`
	Count     uint    `json:"count"`
	Price     float64 `json:"price"`
}

type CreateRequest struct {
	UserID  uint                `json:"user_id"`
	Total   float64             `json:"total"`
	Items   []CreateRequestItem `json:"items"`
	Address string              `json:"address"`
	CityID  uint                `json:"city_id"`
}
type RequestSimpleDTO struct {
	ID      uint             `json:"id"`
	Total   float64          `json:"total"`
	Status  string           `json:"status"`
	Address string           `json:"address"`
	Items   []RequestItemDTO `json:"items"`

	CreatedAt time.Time `json:"created_at"`
}
type RequestItemDTO struct {
	ID        uint    `json:"id"`
	ProductID uint    `json:"product_id"`
	Count     uint    `json:"count"`
	Price     float64 `json:"price"`
}

func toRequestItemDTO(d database.RequestItem) RequestItemDTO {
	return RequestItemDTO{
		ID:        d.ID,
		ProductID: d.ProductID,
		Count:     d.Count,
		Price:     d.Price,
	}
}

func toRequestResponseDTO(d database.Request) RequestSimpleDTO {
	return RequestSimpleDTO{
		ID:        d.ID,
		Total:     d.Total,
		Status:    d.Status,
		Address:   d.Address,
		CreatedAt: d.CreatedAt,
		Items:     d.Items,
	}
}
