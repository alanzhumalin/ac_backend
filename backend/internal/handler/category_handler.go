package handler

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/service"
	"net/http"

	"github.com/labstack/echo/v4"
)

type CategoryHandler struct {
	categoryService service.CategoryService
}

func NewCategoryHandler(s service.CategoryService) *CategoryHandler {
	return &CategoryHandler{categoryService: s}
}

// CreateNewCategory godoc
// @Summary      Создать новую категорию
// @Description  Добавляет категорию
// @Tags         category
// @Accept       json
// @Produce      json
// @Param        request  body      dto.CreateNewCategoryDTO  true  "Данные новой категории"
// @Success      201      {object}  dto.StatusResponse
// @Failure      400      {object}  dto.ErrorResponse
// @Failure      500      {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /category [post]
func (h *CategoryHandler) CreateNewCategory(c echo.Context) error {
	var req dto.CreateNewCategoryDTO

	if err := c.Bind(&req); err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	err := h.categoryService.Create(&req)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusCreated, dto.StatusResponse{Status: "successful"})
}

// CreateNewSubCategory godoc
// @Summary      Создать новую подкатегорию
// @Description  Добавляет подкатегорию (если указан parent_id)
// @Tags         category
// @Accept       json
// @Produce      json
// @Param        request  body      dto.CreateNewSubCategory  true  "Данные новой категории"
// @Success      201      {object}  dto.StatusResponse
// @Failure      400      {object}  dto.ErrorResponse
// @Failure      500      {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /category/subcategory [post]
func (h *CategoryHandler) CreateNewSubCategory(c echo.Context) error {
	var req dto.CreateNewSubCategory

	if err := c.Bind(&req); err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}
	err := h.categoryService.CreateSub(&req)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusCreated, dto.StatusResponse{Status: "successful"})
}

// DeleteCategory godoc
// @Summary      Удалить категорию
// @Description  Удаляет категорию по ID
// @Tags         category
// @Accept       json
// @Produce      json
// @Param        request  body      dto.DeleteNewCategoryDTO  true  "ID удаляемой категории"
// @Success      202      {object}  dto.StatusResponse
// @Failure      400      {object}  dto.ErrorResponse
// @Failure      500      {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /category [delete]
func (h *CategoryHandler) DeleteCategory(c echo.Context) error {
	var req dto.DeleteNewCategoryDTO

	if err := c.Bind(&req); err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	err := h.categoryService.Delete(&req)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusAccepted, dto.StatusResponse{Status: "successful"})
}

// GetAllCategory godoc
// @Summary      Получить все категории
// @Description  Возвращает список всех доступных категорий
// @Tags         category
// @Produce      json
// @Success      200  {array}   database.Category
// @Failure      500  {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /category [get]
func (h *CategoryHandler) GetAllCategory(c echo.Context) error {
	categories, err := h.categoryService.Get()
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}
	return c.JSON(http.StatusOK, categories)
}

var _ = database.Category{}
