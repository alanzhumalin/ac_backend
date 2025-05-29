package service

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/repository"
	"acousticsapp/internal/utilsbor"
	"errors"
	"os"
	"time"

	"github.com/golang-jwt/jwt/v5"
	"golang.org/x/crypto/bcrypt"
)

type AuthService interface {
	Register(req *dto.RegisterRequestDTO) (*dto.TokenPair, error)
	Login(req *dto.LoginRequestDTO) (*database.User, *dto.TokenPair, error)
	Refresh(tokenStr string) (string, error)
}

type authService struct {
	repo repository.AuthRepository
}

func NewAuthService(repo repository.AuthRepository) AuthService {
	return &authService{repo: repo}
}

func (s *authService) Register(req *dto.RegisterRequestDTO) (*dto.TokenPair, error) {
	existingUser, err := s.repo.FindByPhone(req.Phone)
	if err == nil && existingUser != nil {
		return nil, errors.New("пользователь с таким номером уже существует")
	}

	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
	if err != nil {
		return nil, err
	}

	user := &database.User{
		Name:      req.Name,
		Surname:   req.Surname,
		Phone:     req.Phone,
		Password:  string(hashedPassword),
		Status:    "new",
		CityID:    req.CityID,
		Role:      "user",
		CreatedAt: time.Now(),
	}

	if err := s.repo.Create(user); err != nil {
		return nil, err
	}

	tokens, err := utilsbor.GenerateTokenPair(user.ID, user.Role)
	if err != nil {
		return nil, err
	}

	return tokens, nil
}

func (s *authService) Login(req *dto.LoginRequestDTO) (*database.User, *dto.TokenPair, error) {
	user, err := s.repo.FindByPhone(req.Phone)
	if err != nil {
		return nil, nil, errors.New("пользователь не найден")
	}

	if err := bcrypt.CompareHashAndPassword([]byte(user.Password), []byte(req.Password)); err != nil {
		return nil, nil, errors.New("неверный пароль")
	}

	tokens, err := utilsbor.GenerateTokenPair(user.ID, user.Role)
	if err != nil {
		return nil, nil, err
	}

	return user, tokens, nil
}

func (s *authService) Refresh(tokenStr string) (string, error) {
	secret := []byte(os.Getenv("JWT_SECRET"))

	token, err := jwt.Parse(tokenStr, func(t *jwt.Token) (interface{}, error) {
		if _, ok := t.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, errors.New("неверный метод подписи")
		}
		return secret, nil
	})

	if err != nil || !token.Valid {
		return "", errors.New("невалидный refresh token")
	}

	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok {
		return "", errors.New("некорректные claims")
	}

	userID := uint(claims["user_id"].(float64))
	role := claims["role"].(string)

	return utilsbor.GenerateAccessToken(userID, role)
}
