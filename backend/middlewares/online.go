package middlewares

import (
	"context"
	"fmt"
	"log"
	"time"

	"acousticsapp/internal/redis"

	"github.com/golang-jwt/jwt/v5"
	"github.com/labstack/echo/v4"
)

func TrackOnlineUser(next echo.HandlerFunc) echo.HandlerFunc {
	return func(c echo.Context) error {
		user := c.Get("user")
		token, ok := user.(*jwt.Token)
		if ok && token != nil {
			claims, ok := token.Claims.(jwt.MapClaims)
			if ok {
				if userIDRaw, exists := claims["user_id"]; exists {
					userID := fmt.Sprintf("%v", userIDRaw)
					if userID != "" {
						log.Println("TrackOnlineUser called for", userID)
						key := fmt.Sprintf("online:%s", userID)
						_ = redis.Client.Set(context.Background(), key, "1", 5*time.Minute).Err()
					}
				}
			}
		}
		return next(c)
	}
}
