package handler

import (
	"acousticsapp/internal/database"
	"acousticsapp/internal/dto"
	"acousticsapp/internal/service"
	"fmt"
	"io"
	"mime/multipart"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/golang-jwt/jwt/v5"
	"github.com/labstack/echo/v4"
	"gorm.io/gorm"
)

type ProductHandler struct {
	serviceProduct service.ProductService
}

func NewProductHandler(service service.ProductService) *ProductHandler {
	return &ProductHandler{serviceProduct: service}
}

// Create godoc
// @Summary Создание нового продукта
// @Description Создает новый продукт с медиафайлами
// @Tags product
// @Accept multipart/form-data
// @Produce json
// @Param name formData string true "Название продукта"
// @Param description formData string true "Описание продукта"
// @Param price formData number true "Цена продукта"
// @Param brand_id formData int true "ID бренда"
// @Param category_id formData int true "ID категории"
// @Param media formData file true "Файлы продукта (используй ключ media многократно)"
// @Success 201 {object} dto.StatusResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /product [post]
func (h *ProductHandler) Create(c echo.Context) error {
	err := c.Request().ParseMultipartForm(20 << 20)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "не удалось разобрать multipart/form-data"})
	}

	name := c.FormValue("name")
	description := c.FormValue("description")
	priceStr := c.FormValue("price")
	brandIDStr := c.FormValue("brand_id")
	categoryIDStr := c.FormValue("category_id")

	price, err := strconv.ParseFloat(priceStr, 64)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid price"})
	}

	brandID, err := strconv.ParseUint(brandIDStr, 10, 32)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid brand ID"})
	}

	categoryID, err := strconv.ParseUint(categoryIDStr, 10, 32)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid category ID"})
	}

	form := c.Request().MultipartForm
	files := form.File["media"]

	var media []dto.ProductMedia

	for _, fileHeader := range files {

		src, err := fileHeader.Open()
		if err != nil {
			continue
		}

		uploadPath := "uploads/"
		os.MkdirAll(uploadPath, os.ModePerm)
		filename := fmt.Sprintf("%d_%s", time.Now().UnixNano(), fileHeader.Filename)
		fullPath := filepath.Join(uploadPath, filename)

		dst, err := os.Create(fullPath)
		if err != nil {
			src.Close()
			continue
		}

		_, err = io.Copy(dst, src)
		src.Close()
		dst.Close()
		if err != nil {
			continue
		}

		mediaType := "image"
		contentType := fileHeader.Header.Get("Content-Type")
		if strings.HasPrefix(contentType, "video") {
			mediaType = "video"
		}

		media = append(media, dto.ProductMedia{
			MediaURL:  "/" + fullPath,
			MediaType: mediaType,
		})
	}

	req := &dto.CreateProductDTO{
		Name:        name,
		Description: description,
		Price:       price,
		BrandID:     uint(brandID),
		CategoryID:  uint(categoryID),
		Media:       media,
	}

	err = h.serviceProduct.Create(req)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusCreated, dto.StatusResponse{Status: "successful"})
}

// Delete godoc
// @Summary Удаление продукта
// @Description Удаляет продукт по ID
// @Tags product
// @Accept json
// @Produce json
// @Param request body dto.DeleteProductDTO true "ID продукта для удаления"
// @Success 200 {object} dto.StatusResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /product [delete]
func (h *ProductHandler) Delete(c echo.Context) error {
	var req dto.DeleteProductDTO
	err := c.Bind(&req)

	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный формат запроса"})
	}

	err = h.serviceProduct.Delete(&req)

	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusOK, dto.StatusResponse{Status: "successful"})
}

// GetAllProduct godoc
// @Summary Получение всех продуктов
// @Description Возвращает список продуктов с пагинацией
// @Tags product
// @Accept json
// @Produce json
// @Param page query int false "Номер страницы"
// @Param limit query int false "Количество элементов на странице"
// @Success 200 {object} dto.PaginatedProductsResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /product [get]
func (h *ProductHandler) GetAllProducts(c echo.Context) error {
	pageStr := c.QueryParam("page")
	limitStr := c.QueryParam("limit")

	page, err := strconv.Atoi(pageStr)
	if err != nil || page < 1 {
		page = 1
	}

	limit, err := strconv.Atoi(limitStr)
	if err != nil || limit <= 0 {
		limit = 10
	}

	offset := (page - 1) * limit

	products, total, err := h.serviceProduct.GetAllProducts(limit, offset)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusOK, dto.PaginatedProductsResponse{
		TotalCount: total,
		Page:       page,
		Limit:      limit,
		Products:   products,
	})

}

// SearchProduct godoc
// @Summary Поиск продуктов
// @Description Поиск продуктов по фильтрам и сортировке
// @Tags product
// @Accept json
// @Produce json
// @Param brand_id query int false "ID бренда"
// @Param category_id query int false "ID категории"
// @Param name query string false "Название продукта"
// @Param min_price query number false "Минимальная цена"
// @Param max_price query number false "Максимальная цена"
// @Param sort_by query string false "Поле для сортировки" Enums(created_at, price, view_count)
// @Param order query string false "Порядок сортировки" Enums(ASC, DESC)
// @Param page query int false "Номер страницы"
// @Param limit query int false "Количество элементов на странице"
// @Success 200 {object} dto.PaginatedProductsResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router /product/search [get]
func (h *ProductHandler) SearchProducts(c echo.Context) error {
	var (
		brandID, categoryID uint64
		minPrice, maxPrice  float64
		page, limit         int
		err                 error
	)

	if val := c.QueryParam("brand_id"); val != "" {
		brandID, err = strconv.ParseUint(val, 10, 32)
		if err != nil {
			return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid brand_id"})
		}
	}

	if val := c.QueryParam("category_id"); val != "" {
		categoryID, err = strconv.ParseUint(val, 10, 32)
		if err != nil {
			return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid category_id"})
		}
	}
	name := c.QueryParam("name")

	if val := c.QueryParam("min_price"); val != "" {
		minPrice, err = strconv.ParseFloat(val, 64)
		if err != nil {
			return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid min_price"})
		}
	}
	if val := c.QueryParam("max_price"); val != "" {
		maxPrice, err = strconv.ParseFloat(val, 64)
		if err != nil {
			return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid max_price"})
		}
	}

	allowedSortFields := map[string]bool{
		"price":      true,
		"name":       true,
		"created_at": true,
	}
	sortBy := c.QueryParam("sort_by")
	if !allowedSortFields[sortBy] {
		sortBy = "created_at"
	}

	order := strings.ToUpper(c.QueryParam("order"))
	if order != "ASC" && order != "DESC" {
		order = "DESC"
	}

	page, err = strconv.Atoi(c.QueryParam("page"))
	if err != nil || page < 1 {
		page = 1
	}
	limit, err = strconv.Atoi(c.QueryParam("limit"))
	if err != nil || limit <= 0 {
		limit = 10
	}
	offset := (page - 1) * limit

	products, total, err := h.serviceProduct.GetFilteredSortedProducts(
		uint(brandID), uint(categoryID), name,
		minPrice, maxPrice,
		sortBy, order,
		limit, offset,
	)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusOK, dto.PaginatedProductsResponse{
		TotalCount: total,
		Page:       page,
		Limit:      limit,
		Products:   products,
	})
}

// GetProductByID получает продукт по ID
// @Summary Получить товар по ID
// @Tags product
// @Security BearerAuth
// @Produce json
// @Param id path int true "ID продукта"
// @Success 200 {object} database.Product
// @Failure 400 {object} dto.ErrorResponse "неправильный ID"
// @Failure 404 {object} dto.ErrorResponse "продукт не найден"
// @Failure 500 {object} dto.ErrorResponse "ошибка сервера"
// @Router /product/{id} [get]
func (h *ProductHandler) GetProductByID(c echo.Context) error {
	idParam := c.Param("id")
	id, err := strconv.Atoi(idParam)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "неправильный ID"})
	}

	go func(productID string) {
		_ = h.serviceProduct.IncrementViewCount(productID)
	}(idParam)

	product, err := h.serviceProduct.GetProductByID(uint(id))
	if err != nil {
		if err == gorm.ErrRecordNotFound {
			return c.JSON(http.StatusNotFound, dto.ErrorResponse{Error: "продукт не найден"})
		}
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusOK, product)
}

// UpdateProduct godoc
// @Summary      Обновить товар
// @Description  Обновляет поля товара, включая удаление и добавление медиафайлов
// @Tags         product
// @Accept       multipart/form-data
// @Produce      json
// @Param        id               formData  string true  "ID продукта"
// @Param        name             formData  string true  "Название"
// @Param        description      formData  string true  "Описание"
// @Param        price            formData  string true  "Цена"
// @Param        brand_id         formData  string true  "ID бренда"
// @Param        category_id      formData  string true  "ID категории"
// @Param        delete_media_ids formData  string false "ID медиафайлов через запятую для удаления"
// @Param        media            formData  file   false "Файлы медиа (можно передавать несколько)"
// @Success      202 {object} dto.StatusResponse
// @Failure      400 {object} dto.ErrorResponse
// @Failure      500 {object} dto.ErrorResponse
// @Security     BearerAuth
// @Router       /product [put]
func (h *ProductHandler) UpdateProduct(c echo.Context) error {
	err := c.Request().ParseMultipartForm(20 << 20)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "не удалось разобрать multipart/form-data"})
	}

	idStr := c.FormValue("id")
	name := c.FormValue("name")
	description := c.FormValue("description")
	priceStr := c.FormValue("price")
	brandIDStr := c.FormValue("brand_id")
	categoryIDStr := c.FormValue("category_id")
	deleteMediaIDsStr := c.FormValue("delete_media_ids")

	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "Invalid product ID"})
	}

	price, err := strconv.ParseFloat(priceStr, 64)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "Invalid price format"})
	}

	brandID, err := strconv.ParseUint(brandIDStr, 10, 32)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "Invalid brand ID"})
	}

	categoryID, err := strconv.ParseUint(categoryIDStr, 10, 32)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "Invalid category ID"})
	}

	var deleteMediaIDs []uint
	if deleteMediaIDsStr != "" {
		for _, s := range strings.Split(deleteMediaIDsStr, ",") {
			if uid, err := strconv.ParseUint(strings.TrimSpace(s), 10, 32); err == nil {
				deleteMediaIDs = append(deleteMediaIDs, uint(uid))
			}
		}
	}

	form := c.Request().MultipartForm

	files := form.File["media"]
	if files == nil {
		files = []*multipart.FileHeader{}
	}

	var media []dto.ProductMedia
	for _, fileHeader := range files {
		src, err := fileHeader.Open()
		if err != nil {
			continue
		}

		uploadPath := "uploads/"
		os.MkdirAll(uploadPath, os.ModePerm)
		filename := fmt.Sprintf("%d_%s", time.Now().UnixNano(), fileHeader.Filename)
		fullPath := filepath.Join(uploadPath, filename)

		dst, err := os.Create(fullPath)
		if err != nil {
			src.Close()
			continue
		}

		_, err = io.Copy(dst, src)
		src.Close()
		dst.Close()
		if err != nil {
			continue
		}

		mediaType := "image"
		if strings.HasPrefix(fileHeader.Header.Get("Content-Type"), "video") {
			mediaType = "video"
		}

		media = append(media, dto.ProductMedia{
			MediaURL:  "/" + fullPath,
			MediaType: mediaType,
		})
	}

	req := dto.UpdateProductDTO{
		ID:             uint(id),
		Name:           name,
		Description:    description,
		Price:          price,
		BrandID:        uint(brandID),
		CategoryID:     uint(categoryID),
		DeleteMediaIDs: deleteMediaIDs,
		Media:          media,
	}

	if err := h.serviceProduct.Update(&req); err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusAccepted, dto.StatusResponse{Status: "successful"})
}

// IncrementViewCount godoc
// @Summary Увеличить количество просмотров товара
// @Description Инкрементирует просмотры товара и учитывает просмотр категории пользователем
// @Tags product
// @Security BearerAuth
// @Param id path int true "ID продукта"
// @Success 204 "Инкремент выполнен, тело ответа отсутствует"
// @Failure 400 {object} dto.ErrorResponse "Неверный ID продукта"
// @Failure 401 {object} dto.ErrorResponse "Неверный или отсутствующий JWT токен"
// @Failure 403 {object} dto.ErrorResponse "Недействительный user_id в токене"
// @Failure 500 {object} dto.ErrorResponse "Ошибка инкремента или получения товара"
// @Router /product/view/{id} [post]
func (h *ProductHandler) IncrementViewCount(c echo.Context) error {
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

	productIDParam := c.Param("id")
	productID, err := strconv.ParseUint(productIDParam, 10, 64)
	if err != nil {
		return echo.NewHTTPError(http.StatusBadRequest, "Invalid product ID")
	}

	err = h.serviceProduct.IncrementViewCount(productIDParam)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	product, err := h.serviceProduct.GetProductByID(uint(productID))
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}
	categoryID := product.Category.ID

	err = h.serviceProduct.IncrementCategoryView(userID, categoryID)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.NoContent(http.StatusNoContent)
}

var _ = database.Product{}
var _ = dto.CreatedProductResponseDTO{}
