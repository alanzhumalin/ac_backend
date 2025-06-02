package main

import (
	_ "acousticsapp/docs"
	"acousticsapp/internal/config"
	"acousticsapp/internal/database"
	"acousticsapp/internal/handler"
	"acousticsapp/internal/repository"
	"acousticsapp/internal/service"
	"log"
	"net/http"
	"os"

	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"
	echoSwagger "github.com/swaggo/echo-swagger"
)

// @title           API Acoustics
// @version         1.0
// @description     Rest Api documentation.
// @host            localhost
// @BasePath        /api
// @schemes http
// @securityDefinitions.apikey BearerAuth
// @in header
// @name Authorization
// @description Введите токен в формате: Bearer <your-token>

func main() {
	cfg, err := config.LoadConfig()
	if err != nil {
		log.Fatalf("Ошибка загрузки конфигурации: %v", err)
	}
	db, err := database.InitPostgres(cfg)

	if err != nil {
		log.Fatalf("Ошибка инициализации базу данных")
	}

	port := os.Getenv("PORT")
	authRepository := repository.NewAuthRepository(db)
	authService := service.NewAuthService(authRepository)
	authHandler := handler.NewAuthHandler(authService)

	cityRepository := repository.NewCityRepository(db)
	cityService := service.NewCityService(cityRepository)
	cityHandler := handler.NewCityHandler(cityService)

	brandRepository := repository.NewBrandRepository(db)
	brandService := service.NewBrandService(brandRepository)
	brandHandler := handler.NewBrandHandler(brandService)

	categoryRepository := repository.NewCategoryRepository(db)
	categoryService := service.NewCategoryService(categoryRepository)
	categoryHandler := handler.NewCategoryHandler(categoryService)

	requestRepository := repository.NewRequestRepository(db)
	requestService := service.NewRequestService(requestRepository)
	requestHandler := handler.NewRequestHandler(requestService)

	productRepository := repository.NewProductRepository(db)
	productService := service.NewProductService(productRepository)
	productHandler := handler.NewProductHandler(productService)

	userRepository := repository.NewUserRepository(db)
	userService := service.NewUserService(userRepository)
	userHandler := handler.NewUserHandler(userService)

	e := echo.New()
	e.Use(middleware.Logger())

	e.Use(middleware.CORSWithConfig(middleware.CORSConfig{
		AllowOrigins: []string{"*"},
		AllowMethods: []string{http.MethodGet, http.MethodPost, http.MethodDelete, http.MethodPut, http.MethodOptions},
		AllowHeaders: []string{echo.HeaderOrigin, echo.HeaderContentType, echo.HeaderAccept, echo.HeaderAuthorization},
	}))
	e.GET("/swagger/*", echoSwagger.WrapHandler)
	api := e.Group("/api")

	api.GET("/ping", func(c echo.Context) error {
		return c.JSON(http.StatusAccepted, "pong")
	})

	auth := api.Group("/auth")

	auth.POST("/login", authHandler.Login)
	auth.POST("/register", authHandler.Register)
	auth.POST("/refresh", authHandler.Refresh)

	city := api.Group("/city")

	city.GET("", cityHandler.GetAllCities)
	city.POST("", cityHandler.CreateNewCity)
	city.DELETE("", cityHandler.DeleteCity)

	brand := api.Group("/brand")

	brand.GET("", brandHandler.GetAllBrand)
	brand.POST("", brandHandler.Create)
	brand.DELETE("", brandHandler.Delete)

	category := api.Group("/category")
	category.GET("", categoryHandler.GetAllCategory)
	category.DELETE("", categoryHandler.DeleteCategory)
	category.POST("", categoryHandler.CreateNewCategory)
	category.POST("/subcategory", categoryHandler.CreateNewSubCategory)

	request := api.Group("/request")

	request.POST("", requestHandler.CreateNewRequest)
	request.GET("", requestHandler.GetAllRequests)
	request.PUT("/status", requestHandler.ChangeRequestStatus)
	request.GET("/my/:id", requestHandler.GetMyRequests)

	product := api.Group("/product")

	product.POST("", productHandler.Create)
	product.DELETE("", productHandler.Delete)
	product.GET("", productHandler.GetAllProducts)
	product.GET("/search", productHandler.SearchProducts)
	product.PUT("", productHandler.UpdateProduct)

	user := api.Group("/user")
	user.GET("", userHandler.GetAllUsers)
	user.GET("/:id", userHandler.GetUserById)
	user.DELETE("", userHandler.DeleteUserById)
	user.PUT("/password", userHandler.ChangePassword)
	user.PUT("/role", userHandler.ChangeRoleById)

	e.Logger.Fatal(e.Start(":" + port))

}
