package service

import (
	"context"

	"fiber-boilerplate/internal/domain"
	"fiber-boilerplate/internal/repository"
)

type UserService interface {
	CreateUser(ctx context.Context, req domain.UserCreateRequest) (*domain.User, error)
	GetUserByID(ctx context.Context, id uint) (*domain.User, error)
	GetAllUsers(ctx context.Context) ([]domain.User, error)
}

type userService struct {
	repo repository.UserRepository
}

func NewUserService(repo repository.UserRepository) UserService {
	return &userService{repo: repo}
}

func (s *userService) CreateUser(ctx context.Context, req domain.UserCreateRequest) (*domain.User, error) {
	// Check if email already exists
	existingUser, _ := s.repo.GetByEmail(ctx, req.Email)
	if existingUser != nil {
		return nil, domain.ErrEmailExists
	}

	user := &domain.User{
		Name:  req.Name,
		Email: req.Email,
	}

	err := s.repo.Create(ctx, user)
	if err != nil {
		return nil, err
	}

	return user, nil
}

func (s *userService) GetUserByID(ctx context.Context, id uint) (*domain.User, error) {
	return s.repo.GetByID(ctx, id)
}

func (s *userService) GetAllUsers(ctx context.Context) ([]domain.User, error) {
	return s.repo.GetAll(ctx)
}
