package dto

import (
	"acousticsapp/internal/database"
	"time"
)

type RegisterRequestDTO struct {
	Name     string `json:"name"`
	Surname  string `json:"surname"`
	Phone    string `json:"phone"`
	Password string `json:"password"`
	CityID   uint   `json:"city_id"`
}

type LoginRequestDTO struct {
	Phone    string `json:"phone"`
	Password string `json:"password"`
}

type RefreshRequestDTO struct {
	RefreshToken string `json:"refresh_token"`
}

type UserResponseDTO struct {
	ID                  uint      `json:"id"`
	Name                string    `json:"name"`
	Surname             string    `json:"surname"`
	Phone               string    `json:"phone"`
	Status              string    `json:"status"`
	CityID              uint      `json:"city_id"`
	Role                string    `json:"role"`
	MostWatchedCategory *string   `json:"most_watched_category"`
	CreatedAt           time.Time `json:"created_at"`
}

type AuthResponseDTO struct {
	User      UserResponseDTO `json:"user"`
	TokenPair TokenPair       `json:"token"`
}

type TokenPair struct {
	AccessToken  string `json:"access_token"`
	RefreshToken string `json:"refresh_token"`
}

func ToUserResponseDTO(user *database.User) UserResponseDTO {
	return UserResponseDTO{
		ID:                  user.ID,
		Name:                user.Name,
		Surname:             user.Surname,
		Phone:               user.Phone,
		Status:              user.Status,
		CityID:              user.CityID,
		Role:                user.Role,
		MostWatchedCategory: user.MostWatchedCategory,
		CreatedAt:           user.CreatedAt,
	}
}

type AccessTokenResponse struct {
	AccessToken string `json:"access_token"`
}
