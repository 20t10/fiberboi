package main

import (
	"fmt"
	"log"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/recover"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"

	"fiber-boilerplate/internal/config"
	"fiber-boilerplate/internal/domain"
	"fiber-boilerplate/internal/handler"
	"fiber-boilerplate/internal/middleware"
	postgresrepo "fiber-boilerplate/internal/repository/postgres"
	"fiber-boilerplate/internal/service"
)

func main() {
	// 1. Load configuration
	cfg, err := config.LoadConfig()
	if err != nil {
		log.Fatalf("Failed to load config: %v", err)
	}

	// 2. Connect to Database (PostgreSQL via GORM)
	dsn := fmt.Sprintf("host=%s user=%s password=%s dbname=%s port=%s sslmode=%s TimeZone=%s",
		cfg.DBHost, cfg.DBUser, cfg.DBPassword, cfg.DBName, cfg.DBPort, cfg.DBSSLMode, cfg.DBTimeZone)

	db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}

	// 3. Auto-Migrate domain entities
	err = db.AutoMigrate(&domain.User{})
	if err != nil {
		log.Fatalf("Failed to auto-migrate database: %v", err)
	}

	// 4. Initialize Dependency Injection
	userRepo := postgresrepo.NewUserRepository(db)
	userService := service.NewUserService(userRepo)
	userHandler := handler.NewUserHandler(userService)

	// 5. Initialize Fiber App
	app := fiber.New(fiber.Config{
		ErrorHandler: func(c *fiber.Ctx, err error) error {
			return handler.SendError(c, fiber.StatusInternalServerError, err.Error(), nil)
		},
	})

	// 6. Setup Global Middlewares
	app.Use(recover.New())
	app.Use(cors.New())
	app.Use(middleware.SetupLogger())

	// 7. Define Routes
	api := app.Group("/api")

	// API testing route
	api.Get("/health", func(c *fiber.Ctx) error {
		return handler.SendSuccess(c, fiber.StatusOK, "Server is healthy", nil)
	})

	// User Routes
	users := api.Group("/users")
	users.Post("/", userHandler.CreateUser)
	users.Get("/", userHandler.GetAllUsers)
	users.Get("/:id", userHandler.GetUser)

	// Example of protected route
	// users.Post("/protected", middleware.AuthRequired(cfg.JWTSecret), userHandler.CreateUser)

	// 8. Start Server
	log.Printf("Starting server on port %s", cfg.AppPort)
	err = app.Listen(":" + cfg.AppPort)
	if err != nil {
		log.Fatalf("Failed to start server: %v", err)
	}
}
