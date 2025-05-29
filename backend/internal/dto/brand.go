package dto

type CreateNewBrandDTO struct {
	Name     string `json:"name"`
	ImageURL string `json:"image_url"`
}

type DeleteBrandDTO struct {
	ID uint `json:"id"`
}
