package dto

type CreateNewCityDTO struct {
	Name string `json:"name"`
}
type DeleteCityDTO struct {
	ID uint `json:"id"`
}
type CitySimpleDTO struct {
	ID   uint   `json:"id"`
	Name string `json:"name"`
}
