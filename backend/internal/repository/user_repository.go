package repository

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"

	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"
)

type UserRepository interface {
	GetAllUsers() ([]dto.UsersResponseDTO, error)
	DeleteUserById(ID uint) error
	GetUserById(ID uint) (database.User, error)
	ChangeRoleById(ID uint, Role string) error
	ChangePassword(ID uint, Password string) error
}

type userRepository struct {
	db *gorm.DB
}

func NewUserRepository(db *gorm.DB) UserRepository {
	return &userRepository{db: db}
}

func (r *userRepository) GetAllUsers() ([]dto.UsersResponseDTO, error) {
	var users []database.User

	err := r.db.
		Preload("City").
		Preload("Requests").
		Find(&users).Error

	var result []dto.UsersResponseDTO
	for _, u := range users {
		result = append(result, dto.UsersResponseDTO{
			ID:                  u.ID,
			Name:                u.Name,
			Surname:             u.Surname,
			Phone:               u.Phone,
			Status:              u.Status,
			CityID:              u.CityID,
			City:                u.City,
			Role:                u.Role,
			MostWatchedCategory: u.MostWatchedCategory,
			Requests:            u.Requests,
			CreatedAt:           u.CreatedAt,
		})
	}

	return result, err
}

func (r *userRepository) DeleteUserById(ID uint) error {
	err := r.db.Delete(&database.User{}, ID).Error
	return err
}

func (r *userRepository) GetUserById(ID uint) (database.User, error) {
	var user database.User
	err := r.db.Preload("City").Preload("Requests").Find(&user, ID).Error

	return user, err
}

func (r *userRepository) ChangeRoleById(ID uint, Role string) error {
	return r.db.Model(&database.User{}).Where("id = ?", ID).Update("role", Role).Error
}

func (r *userRepository) ChangePassword(ID uint, Password string) error {
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(Password), bcrypt.DefaultCost)
	if err != nil {
		return err
	}
	return r.db.Model(&database.User{}).Where("id = ?", ID).Update("password", hashedPassword).Error
}
