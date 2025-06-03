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

	"github.com/labstack/echo/v4"
)

type ProjectHandler struct {
	service service.ProjectService
}

func NewProjectHandler(service service.ProjectService) *ProjectHandler {
	return &ProjectHandler{service: service}
}

// GetAllProjects godoc
// @Summary Получить список всех проектов
// @Description Возвращает массив всех проектов с медиафайлами
// @Tags project
// @Accept json
// @Produce json
// @Success 200 {array} database.Project
// @Failure 500 {object} dto.ErrorResponse
// @Security BearerAuth
// @Router /project [get]
func (h *ProjectHandler) GetAllProjects(c echo.Context) error {
	projects, err := h.service.GetAllProjects()

	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusOK, projects)
}

// CreateNewProject godoc
// @Summary Создать новый проект
// @Description Создает новый проект с медиафайлами
// @Tags project
// @Accept multipart/form-data
// @Produce json
// @Param title formData string true "Название проекта"
// @Param mini_description formData string false "Краткое описание"
// @Param description formData string true "Полное описание"
// @Param media formData file true "Файлы (используй media[] для нескольких файлов)"
// @Success 201 {object} dto.StatusResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security BearerAuth
// @Router /project [post]
func (h *ProjectHandler) CreateNewProject(c echo.Context) error {
	err := c.Request().ParseMultipartForm(20 << 20)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "не удалось разобрать multipart/form-data"})
	}

	title := c.FormValue("title")
	description := c.FormValue("description")
	mini_description := c.FormValue("mini_description")

	form := c.Request().MultipartForm
	files := form.File["media"]

	var media []dto.ProjectMediaDTO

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

		media = append(media, dto.ProjectMediaDTO{
			MediaURL:  "/" + fullPath,
			MediaType: mediaType,
		})
	}

	req := &dto.CreateNewProjectDTO{
		Title:           title,
		Description:     description,
		MiniDescription: mini_description,
		Media:           media,
	}

	err = h.service.CreateNewProject(req)
	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusCreated, dto.StatusResponse{Status: "successful"})

}

// DeleteProjectByID godoc
// @Summary Удалить проект по ID
// @Description Удаляет проект с указанным ID
// @Tags project
// @Accept json
// @Produce json
// @Param request body dto.DeleteProjectByIDDTO true "ID проекта"
// @Success 202 {object} dto.StatusResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security BearerAuth
// @Router /project [delete]
func (h *ProjectHandler) DeleteProjectByID(c echo.Context) error {
	var req dto.DeleteProjectByIDDTO

	err := c.Bind(&req)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "the format is incorrect"})
	}

	err = h.service.DeleteProjectByID(&req)

	if err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusAccepted, dto.StatusResponse{Status: "successful"})
}

// UpdateProject godoc
// @Summary Обновить проект
// @Description Обновляет проект, включая удаление старых и добавление новых медиафайлов
// @Tags project
// @Accept multipart/form-data
// @Produce json
// @Param id formData string true "ID проекта"
// @Param title formData string true "Название"
// @Param mini_description formData string false "Краткое описание"
// @Param description formData string true "Полное описание"
// @Param delete_media_ids formData string false "ID медиа через запятую для удаления"
// @Param media formData file false "Новые медиафайлы (media[])"
// @Success 202 {object} dto.StatusResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 500 {object} dto.ErrorResponse
// @Security BearerAuth
// @Router /project [put]
func (h *ProjectHandler) UpdateProject(c echo.Context) error {
	err := c.Request().ParseMultipartForm(20 << 20)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "не удалось разобрать multipart/form-data"})
	}

	idStr := c.FormValue("id")
	title := c.FormValue("title")
	description := c.FormValue("description")
	mini_description := c.FormValue("mini_description")

	deleteMediaIDsStr := c.FormValue("delete_media_ids")

	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		return c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "Invalid product ID"})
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

	var media []dto.ProjectMediaDTO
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

		media = append(media, dto.ProjectMediaDTO{
			MediaURL:  "/" + fullPath,
			MediaType: mediaType,
		})
	}

	req := dto.UpdateProjectDTO{
		ID:              uint(id),
		Title:           title,
		Description:     description,
		MiniDescription: mini_description,
		DeleteMediaIDs:  deleteMediaIDs,
		Media:           media,
	}

	if err := h.service.UpdateProject(&req); err != nil {
		return c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: err.Error()})
	}

	return c.JSON(http.StatusAccepted, dto.StatusResponse{Status: "successful"})

}

var _ = database.Project{}
