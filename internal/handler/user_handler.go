package handler

import (
	"strconv"

	"github.com/gofiber/fiber/v2"

	"fiber-boilerplate/internal/domain"
	"fiber-boilerplate/internal/service"
	"fiber-boilerplate/pkg/validator"
)

type UserHandler struct {
	userService service.UserService
}

func NewUserHandler(userService service.UserService) *UserHandler {
	return &UserHandler{userService: userService}
}

func (h *UserHandler) CreateUser(c *fiber.Ctx) error {
	var req domain.UserCreateRequest

	if err := c.BodyParser(&req); err != nil {
		return SendError(c, fiber.StatusBadRequest, "Invalid request body", nil)
	}

	if validationErrors := validator.ValidateStruct(req); validationErrors != nil {
		return SendError(c, fiber.StatusBadRequest, "Validation error", validationErrors)
	}

	user, err := h.userService.CreateUser(c.Context(), req)
	if err != nil {
		if err == domain.ErrEmailExists {
			return SendError(c, fiber.StatusConflict, err.Error(), nil)
		}
		return SendError(c, fiber.StatusInternalServerError, domain.ErrInternalError.Error(), nil)
	}

	return SendSuccess(c, fiber.StatusCreated, "User created successfully", user)
}

func (h *UserHandler) GetUser(c *fiber.Ctx) error {
	idParam := c.Params("id")
	id, err := strconv.ParseUint(idParam, 10, 32)
	if err != nil {
		return SendError(c, fiber.StatusBadRequest, "Invalid user ID", nil)
	}

	user, err := h.userService.GetUserByID(c.Context(), uint(id))
	if err != nil {
		if err == domain.ErrUserNotFound {
			return SendError(c, fiber.StatusNotFound, err.Error(), nil)
		}
		return SendError(c, fiber.StatusInternalServerError, domain.ErrInternalError.Error(), nil)
	}

	return SendSuccess(c, fiber.StatusOK, "User retrieved successfully", user)
}

func (h *UserHandler) GetAllUsers(c *fiber.Ctx) error {
	users, err := h.userService.GetAllUsers(c.Context())
	if err != nil {
		return SendError(c, fiber.StatusInternalServerError, domain.ErrInternalError.Error(), nil)
	}

	return SendSuccess(c, fiber.StatusOK, "Users retrieved successfully", users)
}
