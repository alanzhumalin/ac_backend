package handler

import (
	"acousticsapp/internal/dto"
	"acousticsapp/internal/service"
	"net/http"

	"github.com/labstack/echo/v4"
)

type AuthHandler struct {
	authService service.AuthService
}

func NewAuthHandler(authService service.AuthService) *AuthHandler {
	return &AuthHandler{
		authService: authService,
	}
}

// Register godoc
// @Summary      Регистрация пользователя
// @Description  Регистрирует нового пользователя и возвращает токены
// @Tags         auth
// @Accept       json
// @Produce      json
// @Param        request  body      dto.RegisterRequestDTO  true  "Данные регистрации"
// @Success      201      {object}  dto.TokenPair
// @Failure      400      {object}  dto.ErrorResponse
// @Failure      500      {object}  dto.ErrorResponse
// @Router       /auth/register [post]
func (h *AuthHandler) Register(c echo.Context) error {
	var req dto.RegisterRequestDTO
	if err := c.Bind(&req); err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	tokens, err := h.authService.Register(&req)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusCreated, tokens)
}

// Login godoc
// @Summary      Логин пользователя
// @Description  Авторизация по номеру и паролю, возвращает токены
// @Tags         auth
// @Accept       json
// @Produce      json
// @Param        request  body      dto.LoginRequestDTO  true  "Данные логина"
// @Success      200      {object}  dto.AuthResponseDTO
// @Failure      400      {object}  dto.ErrorResponse
// @Failure      401      {object}  dto.ErrorResponse
// @Router       /auth/login [post]
func (h *AuthHandler) Login(c echo.Context) error {
	var req dto.LoginRequestDTO
	if err := c.Bind(&req); err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	user, tokens, err := h.authService.Login(&req)
	if err != nil {
		return c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: err.Error()})
	}

	response := dto.AuthResponseDTO{
		User:      dto.ToUserResponseDTO(user),
		TokenPair: *tokens,
	}

	return c.JSON(http.StatusOK, response)
}

// Refresh godoc
// @Summary      Обновление токена
// @Description  Обновляет access и refresh токены по refresh токену
// @Tags         auth
// @Accept       json
// @Produce      json
// @Param        request  body      dto.RefreshRequestDTO  true  "Refresh токен"
// @Success      200      {object}  dto.AccessTokenResponse
// @Failure      400      {object}  dto.ErrorResponse
// @Failure      401      {object}  dto.ErrorResponse
// @Router       /auth/refresh [post]
func (h *AuthHandler) Refresh(c echo.Context) error {
	var req dto.RefreshRequestDTO
	if err := c.Bind(&req); err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	token, err := h.authService.Refresh(req.RefreshToken)
	if err != nil {
		return c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusOK, dto.AccessTokenResponse{AccessToken: token})
}

var _ = dto.ErrorResponse{}
var _ = dto.AccessTokenResponse{}
