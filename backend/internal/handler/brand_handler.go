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

type BrandHandler struct {
	brandService service.BrandService
}

func NewBrandHandler(s service.BrandService) BrandHandler {
	return BrandHandler{brandService: s}
}

// Create godoc
// @Summary      Создать новый бренд
// @Description  Добавляет новый бренд в базу данных с изображением
// @Tags         brand
// @Accept       multipart/form-data
// @Produce      json
// @Param        name   formData  string  true  "Название бренда"
// @Param        media  formData  file    true  "Изображение бренда (только 1 файл)"
// @Success      201    {object}  dto.StatusResponse
// @Failure      400    {object}  dto.ErrorResponse
// @Failure      500    {object}  dto.ErrorResponse
// @Security     BearerAuth
// @Router       /brand [post]
func (h *BrandHandler) Create(c echo.Context) error {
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

	req := &dto.CreateNewBrandDTO{
		Name:     name,
		ImageURL: imagePath,
	}

	err = h.brandService.CreateBrand(req)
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
