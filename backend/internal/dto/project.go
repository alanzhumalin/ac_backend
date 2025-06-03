package dto

type CreateNewProjectDTO struct {
	Title           string            `json:"title"`
	MiniDescription string            `json:"mini_description"`
	Description     string            `json:"description"`
	Media           []ProjectMediaDTO `json:"media"`
}

type ProjectMediaDTO struct {
	MediaURL  string `json:"media_url"`
	MediaType string `json:"media_type"`
}

type DeleteProjectByIDDTO struct {
	ID uint `json:"id"`
}

type UpdateProjectDTO struct {
	ID              uint              `json:"id"`
	Title           string            `json:"title"`
	MiniDescription string            `json:"mini_description"`
	Description     string            `json:"description"`
	DeleteMediaIDs  []uint            `json:"delete_media_ids"`
	Media           []ProjectMediaDTO `json:"media"`
}
