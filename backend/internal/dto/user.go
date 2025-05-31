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
	City                database.City      `json:"city"`
	Role                string             `json:"role"`
	MostWatchedCategory *string            `json:"most_watched_category"`
	Requests            []database.Request `json:"requests"`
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
