package database

import "time"

type City struct {
	ID   uint   `gorm:"primaryKey" json:"id"`
	Name string `gorm:"unique;not null" json:"name"`
}

type User struct {
	ID                  uint      `gorm:"primaryKey" json:"id"`
	Name                string    `json:"name"`
	Surname             string    `json:"surname"`
	Phone               string    `gorm:"unique;not null" json:"phone"`
	Password            string    `json:"password"`
	Status              string    `gorm:"default:'new'" json:"status"`
	CityID              uint      `json:"city_id"`
	City                City      `gorm:"foreignKey:CityID;references:ID" json:"city"`
	Role                string    `gorm:"type:varchar(10);default:user" json:"role"`
	MostWatchedCategory *uint     `json:"most_watched_category"`
	Requests            []Request `gorm:"foreignKey:UserID" json:"requests"`
	CreatedAt           time.Time `json:"created_at"`
}

type Category struct {
	ID       uint       `gorm:"primaryKey" json:"id"`
	Name     string     `gorm:"not null" json:"name"`
	ImageURL string     `json:"image_url"`
	ParentID *uint      `json:"parent_id"`
	Children []Category `gorm:"foreignKey:ParentID" json:"children"`
}

type Brand struct {
	ID       uint   `gorm:"primaryKey" json:"id"`
	Name     string `gorm:"unique;not null" json:"name"`
	ImageURL string `json:"image_url"`
}

type Product struct {
	ID          uint           `gorm:"primaryKey" json:"id"`
	Name        string         `json:"name"`
	Description string         `json:"description"`
	Price       float64        `json:"price"`
	BrandID     uint           `json:"brand_id"`
	Brand       Brand          `gorm:"foreignKey:BrandID;references:ID" json:"brand"`
	CategoryID  uint           `json:"category_id"`
	Category    Category       `gorm:"foreignKey:CategoryID;references:ID" json:"category"`
	Media       []ProductMedia `gorm:"foreignKey:ProductID" json:"media"`
	ViewCount   uint           `json:"view_count"`
	CreatedAt   time.Time      `json:"created_at"`
	UpdatedAt   time.Time      `json:"updated_at"`
}

type ProductMedia struct {
	ID        uint   `gorm:"primaryKey" json:"-"`
	ProductID uint   `json:"product_id"`
	MediaURL  string `json:"media_url"`
	MediaType string `gorm:"type:varchar(10)" json:"media_type"`
}

type Request struct {
	ID        uint          `gorm:"primaryKey" json:"id"`
	UserID    uint          `json:"user_id"`
	User      User          `gorm:"foreignKey:UserID;references:ID" json:"user"`
	Total     float64       `json:"total"`
	Status    string        `gorm:"default:'pending'" json:"status"`
	Address   string        `json:"address"`
	Comments  *string       `json:"comments"`
	CityID    uint          `json:"city_id"`
	City      City          `gorm:"foreignKey:CityID" json:"city"`
	Items     []RequestItem `gorm:"foreignKey:RequestID" json:"items"`
	CreatedAt time.Time     `json:"created_at"`
}

type RequestItem struct {
	ID        uint    `gorm:"primaryKey" json:"id"`
	RequestID uint    `json:"request_id"`
	ProductID uint    `json:"product_id"`
	Product   Product `gorm:"foreignKey:ProductID;references:ID" json:"product"`
	Count     uint    `json:"count"`
	Price     float64 `json:"price"`
}

type Project struct {
	ID              uint           `gorm:"primaryKey" json:"id"`
	Title           string         `gorm:"not null" json:"title"`
	MiniDescription string         `json:"mini_description"`
	Description     string         `json:"description"`
	Media           []ProjectMedia `gorm:"foreignKey:ProjectID" json:"media"`
	CreatedAt       time.Time      `json:"created_at"`
	UpdatedAt       time.Time      `json:"updated_at"`
}

type ProjectMedia struct {
	ID        uint   `gorm:"primaryKey" json:"id"`
	ProjectID uint   `json:"project_id"`
	MediaURL  string `json:"media_url"`
	MediaType string `gorm:"type:varchar(10)" json:"media_type"`
}
