package middlewares

import (
	"net/http"

	"github.com/golang-jwt/jwt/v5"
	"github.com/labstack/echo/v4"
)

func AdminRoleMiddleware(next echo.HandlerFunc) echo.HandlerFunc {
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

		roleVal, exists := claims["role"]
		if !exists {
			return echo.NewHTTPError(http.StatusForbidden, "Role claim not found")
		}

		role, ok := roleVal.(string)
		if !ok || role != "admin" {
			return echo.NewHTTPError(http.StatusForbidden, "Access denied: admin role required")
		}

		return next(c)
	}
}
