package dto

import (
	"acousticsapp/internal/database"
	"time"
)

type UsersResponseDTO struct {
	ID                  uint               `json:"id"`
	Name                string             `json:"name"`
	Surname             string             `json:"surname"`
	Phone               string             `json:"phone"`
	Status              string             `json:"status"`
	CityID              uint               `json:"city_id"`
	City                CitySimpleDTO      `json:"city"`
	Role                string             `json:"role"`
	MostWatchedCategory *string            `json:"most_watched_category"`
	Requests            []RequestSimpleDTO `json:"requests"`
	CreatedAt           time.Time          `json:"created_at"`
}

type ChangeRoleByIdDTO struct {
	ID   uint   `json:"id"`
	Role string `json:"role"`
}

type ChangePasswordDTO struct {
	ID       uint   `json:"id"`
	Password string `json:"password"`
}

type DeleteUserDTO struct {
	ID uint `json:"id"`
}

func ToUsersResponseDTO(u database.User) UsersResponseDTO {
	var requests []RequestSimpleDTO
	for _, r := range u.Requests {
		requests = append(requests, toRequestResponseDTO(r))
	}

	return UsersResponseDTO{
		ID:                  u.ID,
		Name:                u.Name,
		Surname:             u.Surname,
		Phone:               u.Phone,
		Status:              u.Status,
		CityID:              u.CityID,
		City:                CitySimpleDTO{ID: u.City.ID, Name: u.City.Name},
		Role:                u.Role,
		MostWatchedCategory: u.MostWatchedCategory,
		Requests:            requests,
		CreatedAt:           u.CreatedAt,
	}
}
