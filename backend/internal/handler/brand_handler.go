package handler

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/service"
	"net/http"

	"github.com/labstack/echo/v4"
)

type BrandHandler struct {
	brandService service.BrandService
}

func NewBrandHandler(s service.BrandService) BrandHandler {
	return BrandHandler{brandService: s}
}

// Create godoc
// @Summary      Создать новый бренд
// @Description  Добавляет новый бренд в базу данных
// @Tags         brand
// @Accept       json
// @Produce      json
// @Param        request  body      dto.CreateNewBrandDTO  true  "Данные нового бренда"
// @Success      201      {object}  dto.StatusResponse
// @Failure      400      {object}  dto.ErrorResponse
// @Failure      500      {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /brand [post]
func (h *BrandHandler) Create(c echo.Context) error {
	var req dto.CreateNewBrandDTO

	err := c.Bind(&req)
	if err != nil {
		return c.JSON(http.StatusBadRequest, echo.Map{"error": "неправильный формат запроса"})
	}

	err = h.brandService.CreateBrand(&req)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, echo.Map{"error": err.Error()})
	}
	return c.JSON(http.StatusCreated, dto.StatusResponse{Status: "successful"})
}

// Delete godoc
// @Summary      Удалить бренд
// @Description  Удаляет бренд по ID
// @Tags         brand
// @Accept       json
// @Produce      json
// @Param        request  body      dto.DeleteBrandDTO  true  "ID удаляемого бренда"
// @Success      202      {object}  dto.StatusResponse
// @Failure      400      {object}  dto.ErrorResponse
// @Failure      500      {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /brand [delete]
func (h *BrandHandler) Delete(c echo.Context) error {
	var req dto.DeleteBrandDTO

	err := c.Bind(&req)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	err = h.brandService.DeleteBrand(&req)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})

	}
	return c.JSON(http.StatusAccepted, dto.StatusResponse{Status: "successful"})
}

// GetAllBrand godoc
// @Summary      Получить все бренды
// @Description  Возвращает список всех доступных брендов
// @Tags         brand
// @Produce      json
// @Success      200  {array}   database.Brand
// @Failure      500  {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /brand [get]
func (h *BrandHandler) GetAllBrand(c echo.Context) error {
	brands, err := h.brandService.GetAllBrand()
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}
	return c.JSON(http.StatusOK, brands)
}

var _ = database.Brand{}
