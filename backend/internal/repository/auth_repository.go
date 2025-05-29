package repository

import (
	"acousticsapp/internal/database"

	"gorm.io/gorm"
)

type AuthRepository interface {
	Create(user *database.User) error
	FindByPhone(phone string) (*database.User, error)
}

type authRepo struct {
	db *gorm.DB
}

func NewAuthRepository(db *gorm.DB) AuthRepository {
	return &authRepo{db: db}
}

func (r *authRepo) Create(user *database.User) error {
	return r.db.Create(user).Error
}

func (r *authRepo) FindByPhone(phone string) (*database.User, error) {
	var user database.User
	err := r.db.Where("phone = ?", phone).First(&user).Error
	if err != nil {
		return nil, err
	}
	return &user, nil
}
