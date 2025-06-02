package dto

import "acousticsapp/internal/database"

type CreateNewCategoryDTO struct {
	Name     string `json:"name"`
	ImageURL string `json:"image_url"`
}

type CreateNewSubCategory struct {
	Name     string `json:"name"`
	ImageURL string `json:"image_url"`
	ParentID *uint  `json:"parent_id"`
}

type DeleteNewCategoryDTO struct {
	ID uint `json:"id"`
}

type SimpleCategoryDTO struct {
	ID       uint   `json:"id"`
	Name     string `json:"name"`
	ImageUrl string `json:"image_url"`
}

func toSimpleCategoryDTO(d database.Category) SimpleCategoryDTO {
	return SimpleCategoryDTO{
		ID:       d.ID,
		Name:     d.Name,
		ImageUrl: d.ImageURL,
	}
}
