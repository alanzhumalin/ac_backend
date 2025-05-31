package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/repository"
)

type UserService interface {
	GetAllUsers() ([]dto.UsersResponseDTO, error)
	DeleteUserById(dto.DeleteUserDTO) error
	GetUserById(ID uint) (database.User, error)
	ChangeRoleById(dto.ChangeRoleByIdDTO) error
	ChangePassword(dto.ChangePasswordDTO) error
}

type userService struct {
	repo repository.UserRepository
}

func NewUserService(repo repository.UserRepository) UserService {
	return &userService{repo: repo}
}

func (s userService) GetAllUsers() ([]dto.UsersResponseDTO, error) {
	return s.repo.GetAllUsers()
}

func (s userService) DeleteUserById(d dto.DeleteUserDTO) error {
	err := s.repo.DeleteUserById(d.ID)

	return err
}

func (s userService) GetUserById(ID uint) (database.User, error) {
	user, err := s.repo.GetUserById(ID)

	return user, err
}

func (s userService) ChangeRoleById(d dto.ChangeRoleByIdDTO) error {
	return s.repo.ChangeRoleById(d.ID, d.Role)
}

func (s userService) ChangePassword(d dto.ChangePasswordDTO) error {
	return s.repo.ChangePassword(d.ID, d.Password)
}
