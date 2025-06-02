package dto

import (
	"time"
)

type UsersResponseDTO struct {
	ID                  uint               `json:"id"`
	Name                string             `json:"name"`
	Surname             string             `json:"surname"`
	Phone               string             `json:"phone"`
	Status              string             `json:"status"`
	City                CitySimpleDTO      `json:"city"`
	Role                string             `json:"role"`
	MostWatchedCategory *string            `json:"most_watched_category,omitempty"`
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
