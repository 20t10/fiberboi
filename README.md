# Fiber Boilerplate

A modern Go web application boilerplate built with the **Fiber** framework, following **Clean Architecture** and **Domain-Driven Design (DDD)** principles.

## Getting Started

This boilerplate is designed to be easily adapted for new projects.

### Prerequisites
- Go 1.25+
- Docker & Docker Compose (or Podman)
- Make (optional but recommended)

---

# How to Use

This guide explains how to adapt this boilerplate for your own Go projects.

## Method 1: Automated Initialization (Recommended)

We provide a script to quickly rename the project and its configurations.

1.  **Clone the boilerplate** (if you haven't already):
    ```bash
    git clone <boilerplate-repo-url> my-new-project
    cd my-new-project
    ```

2.  **Run the initialization script**:
    ```bash
    chmod +x init-app.sh
    ./init-app.sh my-new-project
    ```
    This script will:
    - Update `go.mod` with the new module name.
    - Update the `APP_NAME` in the `Makefile`.
    - Rename database containers in `docker-compose.yml`.
    - Run `go mod tidy`.

3.  **Start developing**:
    ```bash
    make dev
    ```

## Method 2: Manual Initialization

If you prefer to do it manually, follow these steps:

1.  **Update `go.mod`**:
    Change the `module` name at the top of the file.
    ```go
    module my-new-project
    ```

2.  **Update `Makefile`**:
    Update the `APP_NAME` variable.
    ```makefile
    APP_NAME := my-new-project
    ```

3.  **Update `docker-compose.yml`**:
    Update `container_name` and `POSTGRES_DB` to avoid conflicts with other projects.

4.  **Update `.env`**:
    Update `DB_NAME` and other credentials as needed.

5.  **Clean up**:
    Run `go mod tidy` and `make build` to ensure everything is correct.

## Project Structure Overview

Refer to [structure.md](structure.md) for a detailed breakdown of the internal architecture.
