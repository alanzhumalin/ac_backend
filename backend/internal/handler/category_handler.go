package handler

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/service"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"time"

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
// @Description  Добавляет категорию с изображением
// @Tags         category
// @Accept       multipart/form-data
// @Produce      json
// @Param        name   formData  string  true  "Название категории"
// @Param        media  formData  file    true  "Изображение категории (только 1 файл)"
// @Success      201    {object}  dto.StatusResponse
// @Failure      400    {object}  dto.ErrorResponse
// @Failure      500    {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /category [post]
func (h *CategoryHandler) CreateNewCategory(c echo.Context) error {
	err := c.Request().ParseMultipartForm(20 << 20)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "не удалось разобрать multipart/form-data"})
	}

	name := c.FormValue("name")

	form := c.Request().MultipartForm
	files := form.File["media"]

	if len(files) == 0 {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "не найден файл media"})
	}
	if len(files) > 1 {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "разрешён только один файл media"})
	}

	fileHeader := files[0]

	src, err := fileHeader.Open()
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: "не удалось открыть файл"})
	}
	defer src.Close()

	uploadPath := "uploads/"
	os.MkdirAll(uploadPath, os.ModePerm)
	filename := fmt.Sprintf("%d_%s", time.Now().UnixNano(), fileHeader.Filename)
	fullPath := filepath.Join(uploadPath, filename)

	dst, err := os.Create(fullPath)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: "не удалось создать файл"})
	}
	defer dst.Close()

	_, err = io.Copy(dst, src)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: "ошибка при сохранении файла"})
	}

	imagePath := "/" + fullPath

	req := &dto.CreateNewCategoryDTO{
		Name:     name,
		ImageURL: imagePath,
	}

	err = h.categoryService.Create(req)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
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
