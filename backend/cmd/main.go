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
	"context"
	"fmt"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	echojwt "github.com/labstack/echo-jwt/v4"
	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"
	"github.com/robfig/cron/v3"
	echoSwagger "github.com/swaggo/echo-swagger"
	"gorm.io/gorm"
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
	_, err = c.AddFunc("@every 2m", func() {
		if err := redis.SyncViewCountsToPostgres(db); err != nil {
			fmt.Println("Ошибка синхронизации view_count:", err)
		}
		if err := redis.SyncMostWatchedCategoryToPostgres(db); err != nil {
			fmt.Println("Ошибка синхронизации most_watched_category:", err)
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

	publicCity := api.Group("/city")
	publicCity.GET("", cityHandler.GetAllCities)

	protectedCity := api.Group("/city")
	protectedCity.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret),
		ContextKey: "user",
	}))
	protectedCity.Use(middlewares.TrackOnlineUser)

	protectedCity.POST("", cityHandler.CreateNewCity, middlewares.AdminRoleMiddleware)
	protectedCity.DELETE("", cityHandler.DeleteCity, middlewares.AdminRoleMiddleware)

	publicBrand := api.Group("/brand")
	publicBrand.Use(middlewares.TrackOnlineUser)
	publicBrand.GET("", brandHandler.GetAllBrand)

	protectedBrand := api.Group("/brand")
	protectedBrand.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret),
		ContextKey: "user",
	}))
	protectedBrand.Use(middlewares.TrackOnlineUser)

	protectedBrand.POST("", brandHandler.Create, middlewares.AdminRoleMiddleware)
	protectedBrand.DELETE("", brandHandler.Delete, middlewares.AdminRoleMiddleware)

	publicCategory := api.Group("/category")
	publicCategory.Use(middlewares.TrackOnlineUser)
	publicCategory.GET("", categoryHandler.GetAllCategory)

	protectedCategory := api.Group("/category")
	protectedCategory.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret),
		ContextKey: "user",
	}))
	protectedCategory.Use(middlewares.TrackOnlineUser)

	protectedCategory.DELETE("", categoryHandler.DeleteCategory, middlewares.AdminRoleMiddleware)
	protectedCategory.POST("", categoryHandler.CreateNewCategory, middlewares.AdminRoleMiddleware)
	protectedCategory.POST("/subcategory", categoryHandler.CreateNewSubCategory, middlewares.AdminRoleMiddleware)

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

	publicProduct := api.Group("/product")
	publicProduct.Use(middlewares.TrackOnlineUser)
	publicProduct.GET("", productHandler.GetAllProducts)
	publicProduct.GET("/search", productHandler.SearchProducts)
	publicProduct.GET("/:id", productHandler.GetProductByID)

	protectedProduct := api.Group("/product")
	protectedProduct.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret),
		ContextKey: "user",
	}))
	protectedProduct.Use(middlewares.TrackOnlineUser)

	protectedProduct.POST("", productHandler.Create, middlewares.AdminRoleMiddleware)
	protectedProduct.DELETE("", productHandler.Delete, middlewares.AdminRoleMiddleware)
	protectedProduct.PUT("", productHandler.UpdateProduct, middlewares.AdminRoleMiddleware)
	protectedProduct.POST("/view/:id", productHandler.IncrementViewCount)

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
	user.GET("/me", userHandler.GetMyProfile)

	publicProject := api.Group("/project")
	publicProject.Use(middlewares.TrackOnlineUser)
	publicProject.GET("", projectHandler.GetAllProjects)

	protectedProject := api.Group("/project")
	protectedProject.Use(echojwt.WithConfig(echojwt.Config{
		SigningKey: []byte(cfg.JWTSecret),
		ContextKey: "user",
	}))
	protectedProject.Use(middlewares.TrackOnlineUser)

	protectedProject.POST("", projectHandler.CreateNewProject, middlewares.AdminRoleMiddleware)
	protectedProject.DELETE("", projectHandler.DeleteProjectByID, middlewares.AdminRoleMiddleware)
	protectedProject.PUT("", projectHandler.UpdateProject, middlewares.AdminRoleMiddleware)

	online := api.Group("/online")
	online.GET("/count", userHandler.GetOnlineUserCount)

	quit := make(chan os.Signal, 1)
	signal.Notify(quit, os.Interrupt, syscall.SIGTERM)

	go func() {
		if err := e.Start(":" + port); err != nil && err != http.ErrServerClosed {
			e.Logger.Fatal("Ошибка запуска сервера:", err)
		}
	}()

	log.Println("🚀 Сервер запущен на порту", port)

	<-quit
	gracefulShutdown(e, db, c)

}

func gracefulShutdown(e *echo.Echo, db *gorm.DB, c *cron.Cron) {
	log.Println("Server closing...")

	c.Stop()
	log.Println("Cron stopped")

	if err := redis.SyncViewCountsToPostgres(db); err != nil {
		log.Printf("Ошибка при синхронизации view_count на завершении: %v\n", err)
	}
	if err := redis.SyncMostWatchedCategoryToPostgres(db); err != nil {
		log.Printf("Ошибка при синхронизации category_views на завершении: %v\n", err)
	}

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	if err := e.Shutdown(ctx); err != nil {
		e.Logger.Fatal("Ошибка graceful shutdown:", err)
	}

	log.Println("Succesfully shut down")
}
