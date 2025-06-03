package repository

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"

	"gorm.io/gorm"
)

type RequestRepository interface {
	CreateNewRequest(*database.Request) error
	AddItemsToRequest(items []database.RequestItem) error
	GetAllRequests() ([]dto.RequestSimpleDTO, error)
	ChangeStatusRequest(*dto.ChangeRequestStatus) error
	GetRequestByID(id uint) ([]dto.RequestSimpleDTO, error)
}

type requestRepository struct {
	db *gorm.DB
}

func NewRequestRepository(db *gorm.DB) RequestRepository {
	return &requestRepository{db: db}
}

func (r *requestRepository) CreateNewRequest(d *database.Request) error {
	return r.db.Create(d).Error
}

func (r *requestRepository) GetAllRequests() ([]dto.RequestSimpleDTO, error) {
	var requests []database.Request
	err := r.db.
		Preload("User").
		Preload("Items.Product").
		Preload("Items.Product.Brand").
		Preload("Items.Product.Category").
		Preload("Items.Product.Media").
		Preload("City").
		Find(&requests).Error

	if err != nil {
		return nil, err
	}

	result := make([]dto.RequestSimpleDTO, 0)
	for _, req := range requests {
		result = append(result, dto.ToRequestResponseDTO(req))
	}

	return result, nil
}

func (r *requestRepository) ChangeStatusRequest(s *dto.ChangeRequestStatus) error {
	return r.db.Model(&database.Request{}).Where("id = ?", s.ID).Update("status", s.Status).Error
}

func (r *requestRepository) GetRequestByID(id uint) ([]dto.RequestSimpleDTO, error) {
	var requests []database.Request
	err := r.db.Preload("User").
		Preload("Items.Product").
		Preload("Items.Product.Brand").
		Preload("Items.Product.Category").
		Preload("Items.Product.Media").
		Preload("City").
		Where("user_id = ?", id).Find(&requests).Error

	if err != nil {
		return nil, err
	}

	var result []dto.RequestSimpleDTO
	for _, req := range requests {
		result = append(result, dto.ToRequestResponseDTO(req))
	}

	return result, nil
}
func (r *requestRepository) AddItemsToRequest(items []database.RequestItem) error {
	return r.db.Create(&items).Error
}
