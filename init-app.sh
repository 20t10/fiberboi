#!/bin/bash

# ============================================================================
# Fiber Boilerplate - Initialization Script
# Automates the process of renaming the project
# ============================================================================

set -e

if [ -z "$1" ]; then
    echo "Usage: ./init-app.sh <new-project-name>"
    exit 1
fi

NEW_NAME=$1

# Detect current project name from go.mod
if [ -f go.mod ]; then
    OLD_NAME=$(grep '^module ' go.mod | awk '{print $2}')
else
    OLD_NAME="fiber-boilerplate"
fi

echo "Initializing new project: $NEW_NAME (from $OLD_NAME)"

# 1. Rename Go Module
echo "Renaming Go module to $NEW_NAME..."
sed -i "s|module $OLD_NAME|module $NEW_NAME|g" go.mod

# 2. Update all Go files imports and references
echo "Updating internal Go imports and references..."
find . -type f -name "*.go" -not -path "./vendor/*" -exec sed -i "s|$OLD_NAME|$NEW_NAME|g" {} +

# 3. Update Makefile
if [ -f Makefile ]; then
    echo "Updating Makefile..."
    sed -i "s|APP_NAME    := $OLD_NAME|APP_NAME    := $NEW_NAME|g" Makefile
fi

# 4. Update docker-compose.yml
if [ -f docker-compose.yml ]; then
    echo "Updating docker-compose.yml..."
    sed -i "s|$OLD_NAME|$NEW_NAME|g" docker-compose.yml
    sed -i "s|fiber_db|${NEW_NAME}_db|g" docker-compose.yml
fi

# 5. Update .env files
for f in .env .env.example; do
    if [ -f "$f" ]; then
        echo "Updating $f..."
        sed -i "s|$OLD_NAME|$NEW_NAME|g" "$f"
        sed -i "s|fiber_db|${NEW_NAME}_db|g" "$f"
    fi
done

# 6. Update README and documentation
for f in README.md structure.md; do
    if [ -f "$f" ]; then
        echo "Updating $f..."
        sed -i "s|$OLD_NAME|$NEW_NAME|g" "$f"
    fi
done

# 7. Run go mod tidy to update dependencies
echo "Running go mod tidy..."
go mod tidy

# 8. Copy .env.example to .env if .env doesn't exist
if [ ! -f .env ] && [ -f .env.example ]; then
    echo "Creating .env from .env.example..."
    cp .env.example .env
fi

# 9. Remove .git directory
if [ -d .git ]; then
    echo "Removing .git directory..."
    rm -rf .git
fi

# 10. Create .gitignore
echo "Creating .gitignore..."
cat <<EOF > .gitignore
.skill
.env
.agent
bin/
EOF

echo "Successfully initialized $NEW_NAME!"
echo "Now you can start developing. Happy coding!"

# 11. Rename project directory (optional but helpful)
# Get the absolute path of the current script's directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PARENT_DIR="$( dirname "$SCRIPT_DIR" )"
CURRENT_DIR_NAME="$( basename "$SCRIPT_DIR" )"

if [ "$CURRENT_DIR_NAME" != "$NEW_NAME" ]; then
    echo "--------------------------------------------------------"
    echo "Renaming project directory from '$CURRENT_DIR_NAME' to '$NEW_NAME'..."
    # We move the directory we are currently in. 
    # Bash handles this okay (the process stays in the same inode).
    mv "$SCRIPT_DIR" "$PARENT_DIR/$NEW_NAME"
    echo "Directory renamed successfully."
    echo "IMPORTANT: Please change to the new directory to continue:"
    echo "cd ../$NEW_NAME"
    echo "--------------------------------------------------------"
fi
