package main

import (
	_ "acousticsapp/docs"
	"acousticsapp/internal/config"
	"acousticsapp/internal/database"
	"acousticsapp/internal/handler"
	"acousticsapp/internal/redis"
	"acousticsapp/internal/repository"
	"acousticsapp/internal/service"
	"acousticsapp/middlewares"
	"fmt"
	"log"
	"net/http"
	"os"

	echojwt "github.com/labstack/echo-jwt/v4"
	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"
	"github.com/robfig/cron/v3"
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

	redisAddr := os.Getenv("REDIS_HOST") + ":" + os.Getenv("REDIS_PORT")
	redisPassword := os.Getenv("REDIS_PASSWORD")
	redisDB := 0

	err = redis.InitRedis(redisAddr, redisPassword, redisDB)
	if err != nil {
		log.Fatalf("Ошибка инициализации Redis: %v", err)
	}

	c := cron.New()
	_, err = c.AddFunc("@every 1m", func() {
		err := redis.SyncViewCountsToPostgres(db)
		if err != nil {
			fmt.Println("Ошибка синхронизации view_count:", err)
		}
	})
	if err != nil {
		log.Fatalf("Ошибка добавления cron-задачи: %v", err)
	}
	c.Start()

	defer c.Stop()

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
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

	projectRepository := repository.NewProjectRepository(db)
	projectService := service.NewProjectService(projectRepository)
	projectHandler := handler.NewProjectHandler(projectService)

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
	city.POST("", cityHandler.CreateNewCity, middlewares.AdminRoleMiddleware)
	city.DELETE("", cityHandler.DeleteCity, middlewares.AdminRoleMiddleware)

	brand := api.Group("/brand")
	brand.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret), ContextKey: "user",
	}))
	brand.GET("", brandHandler.GetAllBrand)
	brand.POST("", brandHandler.Create, middlewares.AdminRoleMiddleware)
	brand.DELETE("", brandHandler.Delete, middlewares.AdminRoleMiddleware)

	category := api.Group("/category")
	category.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret), ContextKey: "user",
	}))
	category.GET("", categoryHandler.GetAllCategory)
	category.DELETE("", categoryHandler.DeleteCategory, middlewares.AdminRoleMiddleware)
	category.POST("", categoryHandler.CreateNewCategory, middlewares.AdminRoleMiddleware)
	category.POST("/subcategory", categoryHandler.CreateNewSubCategory, middlewares.AdminRoleMiddleware)

	request := api.Group("/request")
	request.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret), ContextKey: "user",
	}))
	request.Use(middlewares.TrackOnlineUser)

	request.POST("", requestHandler.CreateNewRequest)
	request.GET("", requestHandler.GetAllRequests, middlewares.AdminRoleMiddleware)
	request.PUT("/status", requestHandler.ChangeRequestStatus, middlewares.AdminRoleMiddleware)
	request.GET("/:id", requestHandler.GetRequestByID)
	request.GET("/my", requestHandler.GetMyRequest)

	product := api.Group("/product")
	product.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret), ContextKey: "user",
	}))
	product.Use(middlewares.TrackOnlineUser)
	product.POST("", productHandler.Create, middlewares.AdminRoleMiddleware)
	product.DELETE("", productHandler.Delete, middlewares.AdminRoleMiddleware)
	product.GET("", productHandler.GetAllProducts)
	product.GET("/search", productHandler.SearchProducts)
	product.PUT("", productHandler.UpdateProduct, middlewares.AdminRoleMiddleware)
	product.POST("/view/:id", productHandler.IncrementViewCount)
	product.GET("/:id", productHandler.GetProductByID)

	user := api.Group("/user")
	user.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret), ContextKey: "user",
	}))
	user.Use(middlewares.TrackOnlineUser)

	user.GET("", userHandler.GetAllUsers, middlewares.AdminRoleMiddleware)
	user.GET("/:id", userHandler.GetUserById)
	user.DELETE("", userHandler.DeleteUserById, middlewares.AdminRoleMiddleware)
	user.PUT("/password", userHandler.ChangePassword)
	user.PUT("/role", userHandler.ChangeRoleById, middlewares.AdminRoleMiddleware)

	project := api.Group("/project")
	project.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret), ContextKey: "user",
	}))
	project.Use(middlewares.TrackOnlineUser)

	project.GET("", projectHandler.GetAllProjects)
	project.POST("", projectHandler.CreateNewProject, middlewares.AdminRoleMiddleware)
	project.DELETE("", projectHandler.DeleteProjectByID, middlewares.AdminRoleMiddleware)
	project.PUT("", projectHandler.UpdateProject, middlewares.AdminRoleMiddleware)

	online := api.Group("/online")
	online.GET("/count", userHandler.GetOnlineUserCount)
	e.Logger.Fatal(e.Start(":" + port))

}
