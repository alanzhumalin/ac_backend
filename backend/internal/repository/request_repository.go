package repository

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"

	"gorm.io/gorm"
)

type RequestRepository interface {
	CreateNewRequest(*database.Request) error
	AddItemsToRequest(items []database.RequestItem) error
	GetAllRequests() ([]database.Request, error)
	ChangeStatusRequest(*dto.ChangeRequestStatus) error
	GetMyRequests(id uint) ([]database.Request, error)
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

func (r *requestRepository) GetAllRequests() ([]database.Request, error) {
	var requests []database.Request
	err := r.db.
		Preload("User").
		Preload("Items").
		Preload("City").
		Preload("Items.Product").
		Preload("Items.Product.Brand").
		Preload("Items.Product.Category").
		Preload("Items.Product.Media").
		Find(&requests).Error
	return requests, err
}

func (r *requestRepository) ChangeStatusRequest(s *dto.ChangeRequestStatus) error {
	return r.db.Model(&database.Request{}).Where("id = ?", s.ID).Update("status", s.Status).Error
}

func (r *requestRepository) GetMyRequests(id uint) ([]database.Request, error) {
	var requests []database.Request
	err := r.db.Preload("Items").Preload("City").
		Preload("Items.Product").Preload("Items.Product.Brand").
		Preload("Items.Product.Category").Preload("Items.Product.Media").
		Where("user_id = ?", id).Find(&requests).Error
	return requests, err
}
func (r *requestRepository) AddItemsToRequest(items []database.RequestItem) error {
	return r.db.Create(&items).Error
}
