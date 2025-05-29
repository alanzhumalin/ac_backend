package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/repository"
	"time"
)

type RequestService interface {
	CreateNewRequest(*dto.CreateRequest) (*database.Request, error)
	GetAllRequests() ([]database.Request, error)
	ChangeStatusRequest(*dto.ChangeRequestStatus) error
	GetMyRequests(id uint) ([]database.Request, error)
}

type requestService struct {
	repo repository.RequestRepository
}

func NewRequestService(repo repository.RequestRepository) RequestService {
	return requestService{repo: repo}
}
func (s requestService) CreateNewRequest(d *dto.CreateRequest) (*database.Request, error) {
	req := &database.Request{
		UserID:    d.UserID,
		Total:     d.Total,
		CreatedAt: time.Now(),
	}

	if err := s.repo.CreateNewRequest(req); err != nil {
		return nil, err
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
		return nil, err
	}

	req.Items = items
	return req, nil
}

func (s requestService) GetAllRequests() ([]database.Request, error) {
	return s.repo.GetAllRequests()
}

func (s requestService) ChangeStatusRequest(r *dto.ChangeRequestStatus) error {
	return s.repo.ChangeStatusRequest(r)
}

func (s requestService) GetMyRequests(id uint) ([]database.Request, error) {
	return s.repo.GetMyRequests(id)
}
