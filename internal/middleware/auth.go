package middleware

import (
	"strings"

	"github.com/gofiber/fiber/v2"

	"fiber-boilerplate/internal/handler"
)

// AuthRequired is a simple API Key authentication middleware
func AuthRequired(apiKey string) fiber.Handler {
	return func(c *fiber.Ctx) error {
		authHeader := c.Get("Authorization")
		if authHeader == "" {
			return handler.SendError(c, fiber.StatusUnauthorized, "Missing Authorization header", nil)
		}

		parts := strings.Split(authHeader, " ")
		if len(parts) != 2 || parts[0] != "Bearer" || parts[1] != apiKey {
			return handler.SendError(c, fiber.StatusUnauthorized, "Invalid or missing token", nil)
		}

		return c.Next()
	}
}
