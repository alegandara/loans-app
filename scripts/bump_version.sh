#!/bin/bash
# Incrementa la versión en pubspec.yaml
# Uso: ./scripts/bump_version.sh [patch|minor|major|build]
#   patch  -> 1.0.0+1 -> 1.0.1+1 (default)
#   minor  -> 1.0.0+1 -> 1.1.0+1
#   major  -> 1.0.0+1 -> 2.0.0+1
#   build  -> 1.0.0+1 -> 1.0.0+2 (solo incrementa build number)

set -e

PUBSPEC="pubspec.yaml"
if [ ! -f "$PUBSPEC" ]; then
  echo "Error: $PUBSPEC no encontrado"
  exit 1
fi

CURRENT=$(grep -E "^version:" "$PUBSPEC" | sed 's/version: *//' | tr -d ' ')
if [ -z "$CURRENT" ]; then
  echo "Error: No se pudo leer la versión actual"
  exit 1
fi

# Separar versionName y versionCode (ej: 1.0.0+1 -> 1.0.0 y 1)
if [[ "$CURRENT" == *"+"* ]]; then
  VERSION_NAME="${CURRENT%+*}"
  VERSION_CODE="${CURRENT#*+}"
else
  VERSION_NAME="$CURRENT"
  VERSION_CODE="1"
fi

# Parsear major, minor, patch
IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NAME"
MAJOR=${MAJOR:-1}
MINOR=${MINOR:-0}
PATCH=${PATCH:-0}
VERSION_CODE=${VERSION_CODE:-1}

TYPE="${1:-patch}"

case "$TYPE" in
  patch)
    PATCH=$((PATCH + 1))
    NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}+${VERSION_CODE}"
    ;;
  minor)
    MINOR=$((MINOR + 1))
    PATCH=0
    NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}+${VERSION_CODE}"
    ;;
  major)
    MAJOR=$((MAJOR + 1))
    MINOR=0
    PATCH=0
    NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}+${VERSION_CODE}"
    ;;
  build)
    VERSION_CODE=$((VERSION_CODE + 1))
    NEW_VERSION="${VERSION_NAME}+${VERSION_CODE}"
    ;;
  *)
    echo "Uso: $0 [patch|minor|major|build]"
    echo "  patch  - 1.0.0+1 -> 1.0.1+1"
    echo "  minor  - 1.0.0+1 -> 1.1.0+1"
    echo "  major  - 1.0.0+1 -> 2.0.0+1"
    echo "  build  - 1.0.0+1 -> 1.0.0+2"
    exit 1
    ;;
esac

# Actualizar pubspec.yaml
if [[ "$OSTYPE" == "darwin"* ]]; then
  sed -i '' "s/^version: .*/version: $NEW_VERSION/" "$PUBSPEC"
else
  sed -i "s/^version: .*/version: $NEW_VERSION/" "$PUBSPEC"
fi

echo "Versión actualizada: $CURRENT -> $NEW_VERSION"
