package handler

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/service"
	"net/http"

	"github.com/labstack/echo/v4"
)

type CityHandler struct {
	cityService service.CityService
}

func NewCityHandler(s service.CityService) *CityHandler {
	return &CityHandler{cityService: s}
}

// CreateNewCity godoc
// @Summary      Создать новый город
// @Description  Добавляет новый город в базу данных
// @Tags         city
// @Accept       json
// @Produce      json
// @Param        request  body      dto.CreateNewCityDTO  true  "Данные нового города"
// @Success      201      {object}  dto.StatusResponse
// @Failure      400      {object}  dto.ErrorResponse
// @Failure      500      {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /city [post]
func (h *CityHandler) CreateNewCity(c echo.Context) error {
	var req dto.CreateNewCityDTO

	err := c.Bind(&req)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	err = h.cityService.Create(&req)

	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusCreated, dto.StatusResponse{Status: "successful"})

}

// DeleteCity godoc
// @Summary      Удалить город
// @Description  Удаляет город по ID
// @Tags         city
// @Accept       json
// @Produce      json
// @Param        request  body      dto.DeleteCityDTO  true  "ID удаляемого города"
// @Success      202      {object}  dto.StatusResponse
// @Failure      400      {object}  dto.ErrorResponse
// @Failure      500      {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /city [delete]
func (h *CityHandler) DeleteCity(c echo.Context) error {
	var req dto.DeleteCityDTO

	err := c.Bind(&req)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	err = h.cityService.Delete(&req)

	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusAccepted, dto.StatusResponse{Status: "successful"})
}

// GetAllCities godoc
// @Summary      Получить все города
// @Description  Возвращает список всех доступных городов
// @Tags         city
// @Produce      json
// @Success      200  {array}   database.City
// @Failure      500  {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /city [get]
func (h *CityHandler) GetAllCities(c echo.Context) error {
	cities, err := h.cityService.GetAllCities()
	if err != nil {
		return c.JSON(http.StatusInternalServerError, echo.Map{"error": err.Error()})
	}
	return c.JSON(http.StatusOK, cities)
}

var _ = database.City{}
var _ = dto.ErrorResponse{}
var _ = dto.StatusResponse{}
