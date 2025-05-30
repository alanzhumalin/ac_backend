package dto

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
