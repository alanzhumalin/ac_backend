package dto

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
