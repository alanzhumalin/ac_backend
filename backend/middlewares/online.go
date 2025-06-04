package middlewares

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"time"

	"acousticsapp/internal/redis"

	"github.com/golang-jwt/jwt/v5"
	"github.com/labstack/echo/v4"
)

func TrackOnlineUser(next echo.HandlerFunc) echo.HandlerFunc {
	return func(c echo.Context) error {
		user := c.Get("user")
		token, ok := user.(*jwt.Token)
		if !ok || token == nil {
			return echo.NewHTTPError(http.StatusUnauthorized, "JWT token is missing or invalid")
		}

		claims, ok := token.Claims.(jwt.MapClaims)
		if !ok {
			return echo.NewHTTPError(http.StatusUnauthorized, "Failed to parse JWT claims")
		}

		userIDRaw, exists := claims["user_id"]
		if !exists {
			return echo.NewHTTPError(http.StatusForbidden, "user_id claim not found")
		}

		userID := fmt.Sprintf("%v", userIDRaw)
		if userID == "" {
			return echo.NewHTTPError(http.StatusBadRequest, "user_id is empty")
		}
		log.Println("TrackOnlineUser called for", userID)

		key := fmt.Sprintf("online:%s", userID)
		_ = redis.Client.Set(context.Background(), key, "1", 5*time.Minute).Err()

		return next(c)
	}
}
