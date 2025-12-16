package utilsbor

import (
	"acousticsapp/internal/dto"
	"os"
	"time"

	"github.com/golang-jwt/jwt/v5"
)

func GenerateTokenPair(userID uint, role string) (*dto.TokenPair, error) {
	jwtSecret := []byte(os.Getenv("JWT_SECRET"))
	refreshJwtSecret := []byte(os.Getenv("REFRESH_SECRET"))

	accessClaims := jwt.MapClaims{
		"user_id": userID,
		"role":    role,
		"exp":     time.Now().Add(time.Hour * 24 * 5).Unix(),
	}
	refreshClaims := jwt.MapClaims{
		"user_id": userID,
		"role":    role,
		"exp":     time.Now().Add(time.Hour * 24 * 7).Unix(),
	}

	access := jwt.NewWithClaims(jwt.SigningMethodHS256, accessClaims)
	refresh := jwt.NewWithClaims(jwt.SigningMethodHS256, refreshClaims)

	accessToken, err := access.SignedString(jwtSecret)
	if err != nil {
		return nil, err
	}
	refreshToken, err := refresh.SignedString(refreshJwtSecret)
	if err != nil {
		return nil, err
	}

	return &dto.TokenPair{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
	}, nil
}

func GenerateAccessToken(userID uint, role string) (string, error) {
	jwtSecret := []byte(os.Getenv("JWT_SECRET"))
	accessClaims := jwt.MapClaims{
		"user_id": userID,
		"role":    role,
		"exp":     time.Now().Add(time.Minute * 15).Unix(),
	}
	access := jwt.NewWithClaims(jwt.SigningMethodHS256, accessClaims)
	accessToken, err := access.SignedString(jwtSecret)
	if err != nil {
		return "", err
	}

	return accessToken, nil
}
