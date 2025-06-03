package handler

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/service"
	"net/http"
	"strconv"

	"github.com/golang-jwt/jwt/v5"
	"github.com/labstack/echo/v4"
)

type RequestHandler struct {
	requestService service.RequestService
}

func NewRequestHandler(service service.RequestService) *RequestHandler {
	return &RequestHandler{requestService: service}
}

// CreateNewRequest godoc
// @Summary Создать новую заявку
// @Description Создаёт новую заявку с указанием пользователя, общей суммы и списка товаров (с их количеством и ценой)
// @Tags request
// @Accept json
// @Produce json
// @Param request body dto.CreateRequest true "Данные новой заявки: пользователь, сумма и товары"
// @Success 201 {object} dto.StatusResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /request [post]
func (h *RequestHandler) CreateNewRequest(c echo.Context) error {
	var req dto.CreateRequest
	if err := c.Bind(&req); err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	err := h.requestService.CreateNewRequest(&req)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}
	return c.JSON(http.StatusCreated, dto.StatusResponse{Status: "successful"})
}

// GetAllRequests godoc
// @Summary Получить все заявки
// @Description Возвращает список всех заявок в системе
// @Tags request
// @Produce json
// @Success 200 {array} dto.RequestSimpleDTO
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /request [get]
func (h *RequestHandler) GetAllRequests(c echo.Context) error {
	requests, err := h.requestService.GetAllRequests()

	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}
	return c.JSON(http.StatusOK, requests)
}

// ChangeRequestStatus godoc
// @Summary Изменить статус заявки
// @Description Обновляет статус определённой заявки по её ID
// @Tags request
// @Accept json
// @Produce json
// @Param status body dto.ChangeRequestStatus true "ID заявки и новый статус"
// @Success 200 {object} dto.StatusResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /request/status [put]
func (h *RequestHandler) ChangeRequestStatus(c echo.Context) error {
	var req dto.ChangeRequestStatus

	err := c.Bind(&req)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	err = h.requestService.ChangeStatusRequest(&req)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}
	return c.JSON(http.StatusOK, dto.StatusResponse{Status: "successful"})
}

// GetRequestByID godoc
// @Summary Получить заявки пользователя по ID
// @Description Возвращает список заявок, созданных конкретным пользователем по его ID
// @Tags request
// @Accept json
// @Produce json
// @Param id path int true "ID пользователя"
// @Success 200 {array} dto.RequestSimpleDTO
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /request/{id} [get]
func (h *RequestHandler) GetRequestByID(c echo.Context) error {
	idParam := c.Param("id")
	id, err := strconv.Atoi(idParam)
	if err != nil || id <= 0 {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "невалидный ID пользователя"})
	}

	requests, err := h.requestService.GetRequestByID(uint(id))
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusOK, requests)
}

// GetMyRequest godoc
// @Summary Получить мои заявки
// @Description Возвращает заявки текущего авторизованного пользователя
// @Tags request
// @Accept json
// @Produce json
// @Success 200 {array} dto.RequestSimpleDTO
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security BearerAuth
// @Router /request/my [get]
func (h *RequestHandler) GetMyRequest(c echo.Context) error {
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

	requests, err := h.requestService.GetRequestByID(userID)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusOK, requests)
}

var _ = database.Request{}
var _ = dto.RequestSimpleDTO{}
