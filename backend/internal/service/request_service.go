package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/repository"
	"time"
)

type RequestService interface {
	CreateNewRequest(*dto.CreateRequest) error
	GetAllRequests() ([]dto.RequestSimpleDTO, error)
	ChangeStatusRequest(*dto.ChangeRequestStatus) error
	GetRequestByID(id uint) ([]dto.RequestSimpleDTO, error)
}

type requestService struct {
	repo repository.RequestRepository
}

func NewRequestService(repo repository.RequestRepository) RequestService {
	return requestService{repo: repo}
}
func (s requestService) CreateNewRequest(d *dto.CreateRequest) error {
	req := &database.Request{
		UserID:    d.UserID,
		Comments:  d.Comments,
		Total:     d.Total,
		Address:   d.Address,
		CityID:    d.CityID,
		CreatedAt: time.Now(),
	}

	if err := s.repo.CreateNewRequest(req); err != nil {
		return err
	}

	var items []database.RequestItem
	for _, item := range d.Items {
		items = append(items, database.RequestItem{
			RequestID: req.ID,
			ProductID: item.ProductID,
			Count:     item.Count,
			Price:     item.Price,
		})
	}

	if err := s.repo.AddItemsToRequest(items); err != nil {
		return err
	}

	req.Items = items
	return nil
}

func (s requestService) GetAllRequests() ([]dto.RequestSimpleDTO, error) {
	return s.repo.GetAllRequests()
}

func (s requestService) ChangeStatusRequest(r *dto.ChangeRequestStatus) error {
	return s.repo.ChangeStatusRequest(r)
}

func (s requestService) GetRequestByID(id uint) ([]dto.RequestSimpleDTO, error) {
	return s.repo.GetRequestByID(id)
}
