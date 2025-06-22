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
	UserID   uint                `json:"user_id"`
	Total    float64             `json:"total"`
	Items    []CreateRequestItem `json:"items"`
	Address  string              `json:"address"`
	CityID   uint                `json:"city_id"`
	Comments string              `json:"comments"`
}
type RequestSimpleDTO struct {
	ID        uint             `json:"id"`
	Total     float64          `json:"total"`
	Status    string           `json:"status"`
	Address   string           `json:"address"`
	Comments  string           `json:"comments"`
	Items     []RequestItemDTO `json:"items"`
	CreatedAt time.Time        `json:"created_at"`
}
type RequestItemDTO struct {
	ID        uint             `json:"id"`
	ProductID uint             `json:"product_id"`
	Product   SimpleProductDTO `json:"product"`
	Count     uint             `json:"count"`
	Price     float64          `json:"price"`
}

func ToRequestResponseDTO(d database.Request) RequestSimpleDTO {
	return RequestSimpleDTO{
		ID:        d.ID,
		Total:     d.Total,
		Status:    d.Status,
		Address:   d.Address,
		CreatedAt: d.CreatedAt,
		Comments:  *d.Comments,
		Items:     toRequestItemDTO(d.Items),
	}
}

func toRequestItemDTO(items []database.RequestItem) []RequestItemDTO {
	var result []RequestItemDTO
	for _, item := range items {
		result = append(result, RequestItemDTO{
			ID:        item.ID,
			ProductID: item.ProductID,
			Product:   ToSimpleProductDTO(item.Product),
			Count:     item.Count,
			Price:     item.Price,
		})
	}
	return result
}
