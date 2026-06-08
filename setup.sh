#!/bin/bash
set -e

echo "🔧 Gravinox Development Environment Setup"
echo "==========================================="
echo ""

# Check for Homebrew
if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

echo "Updating Homebrew..."
brew update

echo ""
echo "📦 Installing stable versions..."
echo ""

# Runtime & Languages
brew install node@22          # Node.js 22 LTS
brew install git              # Version control

# Database & Cache
brew install postgresql@16    # Primary database
brew install redis            # Cache, sessions, queues

# Search
brew install meilisearch      # Full-text search engine

# Containers & Orchestration
brew install docker           # Containerization
brew install docker-compose   # Local multi-container
brew install kubectl          # Kubernetes CLI
brew install helm             # Kubernetes package manager

# Infrastructure
brew install terraform        # Infrastructure as code
brew install awscli           # AWS CLI

# Development Tools
brew install vite             # Build tool (if available, otherwise via npm)
brew install jq               # JSON processing
brew install gh               # GitHub CLI (PRs, issues)
brew install pre-commit       # Git hooks framework

# Image Processing
brew install sharp            # libvips for image transforms (Sharp dependency)
brew install vips

echo ""
echo "🔗 Linking Node.js 22..."
brew link --overwrite node@22

echo ""
echo "✅ All tools installed. Versions:"
echo "-----------------------------------"
echo "Node.js:      $(node --version 2>/dev/null || echo 'not linked')"
echo "npm:          $(npm --version 2>/dev/null || echo 'not linked')"
echo "Git:          $(git --version)"
echo "PostgreSQL:   $(psql --version 2>/dev/null || echo 'installed')"
echo "Redis:        $(redis-server --version 2>/dev/null || echo 'installed')"
echo "Docker:       $(docker --version 2>/dev/null || echo 'installed')"
echo "Terraform:    $(terraform --version 2>/dev/null | head -1)"
echo "kubectl:      $(kubectl version --client --short 2>/dev/null || echo 'installed')"
echo "GitHub CLI:   $(gh --version 2>/dev/null | head -1)"
echo "Meilisearch:  $(meilisearch --version 2>/dev/null || echo 'installed')"
echo ""
echo "🚀 Run 'cd /Users/F5508037/learning/gravinox && npm install && npm run dev' to start."
