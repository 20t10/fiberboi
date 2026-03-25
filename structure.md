project/
├── cmd/
│   └── server/
│       └── main.go              # entry point
├── internal/
│   ├── config/
│   │   └── config.go            # โหลด env, config struct
│   ├── domain/
│   │   ├── user.go              # entity / model
│   │   └── errors.go            # domain errors
│   ├── repository/
│   │   ├── user_repository.go   # interface
│   │   └── postgres/
│   │       └── user_postgres.go # implementation
│   ├── service/
│   │   └── user_service.go      # business logic
│   ├── handler/
│   │   ├── user_handler.go      # HTTP handler (request → service → response)
│   │   └── response.go          # helper สำหรับ format response
│   └── middleware/
│       ├── auth.go
│       └── logger.go
├── pkg/
│   └── validator/               # shared utility ที่ reuse ได้
├── migrations/
├── docker-compose.yml
└── .env