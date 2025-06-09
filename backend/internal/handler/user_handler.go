package handler

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/redis"
	"acousticsapp/internal/service"
	"context"
	"net/http"
	"strconv"

	"github.com/golang-jwt/jwt/v5"
	"github.com/labstack/echo/v4"
)

type UserHandler struct {
	service service.UserService
}

func NewUserHandler(service service.UserService) *UserHandler {
	return &UserHandler{service: service}
}

// GetAllUsers godoc
// @Summary Получить всех пользователей
// @Description Возвращает список всех зарегистрированных пользователей
// @Tags user
// @Produce json
// @Success 200 {array} dto.UsersResponseDTO
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /user [get]
func (h *UserHandler) GetAllUsers(c echo.Context) error {
	users, err := h.service.GetAllUsers()
	if err != nil {
		return c.JSON(http.StatusInternalServerError, err.Error())
	}
	return c.JSON(http.StatusOK, users)
}

// DeleteUserById godoc
// @Summary Удалить пользователя
// @Description Удаляет пользователя по ID
// @Tags user
// @Accept json
// @Produce json
// @Param request body dto.DeleteUserDTO true "ID пользователя"
// @Success 202 {object} dto.StatusResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /user [delete]
func (h *UserHandler) DeleteUserById(c echo.Context) error {
	var req dto.DeleteUserDTO

	if err := c.Bind(&req); err != nil {
		return c.JSON(http.StatusBadRequest, "The request is incorrect")
	}

	err := h.service.DeleteUserById(req)

	if err != nil {
		return c.JSON(http.StatusInternalServerError, err.Error())
	}

	return c.JSON(http.StatusAccepted, dto.StatusResponse{Status: "successful"})
}

// GetUserById godoc
// @Summary Получить пользователя по ID
// @Description Возвращает информацию о пользователе по ID
// @Tags user
// @Produce json
// @Param id path int true "User ID"
// @Success 200 {object} dto.UsersResponseDTO
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /user/{id} [get]
func (h *UserHandler) GetUserById(c echo.Context) error {
	idParam := c.Param("id")
	id, err := strconv.Atoi(idParam)
	if err != nil || id <= 0 {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid ID"})
	}

	user, err := h.service.GetUserById(uint(id))
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusOK, user)
}

// ChangeRoleById godoc
// @Summary Изменить роль пользователя
// @Description Обновляет роль пользователя
// @Tags user
// @Accept json
// @Produce json
// @Param request body dto.ChangeRoleByIdDTO true "ID и новая роль"
// @Success 202 {object} dto.StatusResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /user/role [put]
func (h *UserHandler) ChangeRoleById(c echo.Context) error {
	var req dto.ChangeRoleByIdDTO

	if err := c.Bind(&req); err != nil {
		return c.JSON(http.StatusBadRequest, "The request is incorrect")
	}

	err := h.service.ChangeRoleById(req)

	if err != nil {
		return c.JSON(http.StatusInternalServerError, err.Error())
	}

	return c.JSON(http.StatusAccepted, dto.StatusResponse{Status: "successful"})
}

// ChangePassword godoc
// @Summary Изменить мой пароль
// @Description Обновляет пароль пользователя
// @Tags user
// @Accept json
// @Produce json
// @Param request body dto.ChangePasswordDTO true "ID и новый пароль"
// @Success 202 {object} dto.StatusResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /user/password [put]
func (h *UserHandler) ChangePassword(c echo.Context) error {
	var req dto.ChangePasswordDTO

	if err := c.Bind(&req); err != nil {
		return c.JSON(http.StatusBadRequest, "The request is incorrect")
	}

	user := c.Get("user")
	token, ok := user.(*jwt.Token)
	if !ok || token == nil {
		return echo.NewHTTPError(http.StatusUnauthorized, "JWT token is missing or invalid")
	}

	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok {
		return echo.NewHTTPError(http.StatusUnauthorized, "Failed to parse JWT claims")
	}

	userIDFloat, ok := claims["user_id"].(float64)
	if !ok {
		return echo.NewHTTPError(http.StatusForbidden, "user_id claim not found or invalid")
	}
	userID := uint(userIDFloat)

	err := h.service.ChangePassword(userID, req.Password)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, err.Error())
	}

	return c.JSON(http.StatusAccepted, dto.StatusResponse{Status: "successful"})
}

// GetOnlineUserCount godoc
// @Summary Получить количество онлайн-пользователей
// @Description Возвращает число активных пользователей онлайн на основе Redis
// @Tags online
// @Accept json
// @Produce json
// @Success 200 {object} dto.OnlineUserCountDTO
// @Failure 500 {object} dto.ErrorResponse
// @Router /online/count [get]
func (h *UserHandler) GetOnlineUserCount(c echo.Context) error {
	ctx := context.Background()

	iter := redis.Client.Scan(ctx, 0, "online:*", 0).Iterator()

	count := 0
	for iter.Next(ctx) {
		count++
	}
	if err := iter.Err(); err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: "Ошибка при сканировании Redis"})
	}

	return c.JSON(http.StatusOK, dto.OnlineUserCountDTO{Count: uint(count)})
}

// GetMyProfile godoc
// @Summary Получить мой профиль
// @Description Возвращает профиль авторизованного пользователя
// @Tags user
// @Produce json
// @Success 200 {object} dto.UsersResponseDTO
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security BearerAuth
// @Router /user/me [get]
func (h *UserHandler) GetMyProfile(c echo.Context) error {
	authUser := c.Get("user")
	token, ok := authUser.(*jwt.Token)
	if !ok || token == nil {
		return echo.NewHTTPError(http.StatusUnauthorized, "JWT token is missing or invalid")
	}

	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok {
		return echo.NewHTTPError(http.StatusUnauthorized, "Failed to parse JWT claims")
	}

	userIDFloat, ok := claims["user_id"].(float64)
	if !ok {
		return echo.NewHTTPError(http.StatusForbidden, "user_id claim not found or invalid")
	}
	userID := uint(userIDFloat)

	userData, err := h.service.GetUserById(userID)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusOK, userData)
}

var _ = database.User{}

var _ = dto.UsersResponseDTO{}
