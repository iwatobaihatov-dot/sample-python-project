#!/usr/bin/env bash
set -e

echo "Running finish_setup.sh from: $(pwd)"

echo "Creating package markers..."
mkdir -p src/app
touch src/__init__.py
touch src/app/__init__.py

echo "Ensuring requirements and .gitignore..."
cat > requirements.txt <<'REQ'
pytest
REQ

cat > .gitignore <<'GI'
.venv/
__pycache__/
.pytest_cache/
env/
*.pyc
.DS_Store
GI

if [ ! -f README.md ]; then
cat > README.md <<'EOF'
# sample-python-project

Minimal starter Python project created by the initializer.

Quickstart:

python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python -m src.app.main
EOF
fi

echo "Creating minimal source and test if missing..."
if [ ! -f src/app/main.py ]; then
  cat > src/app/main.py <<'PY'
def greet(name: str = "World") -> str:
    return f"Hello, {name}!"

def main() -> None:
    print(greet())

if __name__ == "__main__":
    main()
PY
fi

if [ ! -f tests/test_main.py ]; then
  mkdir -p tests
  cat > tests/test_main.py <<'PYT'
from src.app.main import greet

def test_greet():
    assert greet("Tester") == "Hello, Tester!"
PYT
fi

if [ -f .venv/bin/activate ]; then
  echo "Activating virtualenv..."
  # shellcheck disable=SC1091
  . .venv/bin/activate
else
  echo "Warning: .venv not found. Create it with: python -m venv .venv"
fi

echo "Upgrading pip and installing requirements..."
python -m pip install --upgrade pip
pip install -r requirements.txt

echo "Running tests..."
pytest -q || true

echo "Configuring git user (local)."
if [ -n "$GIT_USER_EMAIL" ]; then
  git config --local user.email "$GIT_USER_EMAIL"
fi
if [ -n "$GIT_USER_NAME" ]; then
  git config --local user.name "$GIT_USER_NAME"
fi

echo "Staging and committing..."
git add . || true
if git diff --staged --quiet; then
  echo "Nothing to commit."
else
  git commit -m "Initial commit" || echo "Commit failed. Check git status."
fi

echo "finish_setup.sh completed."
