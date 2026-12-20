#!/bin/bash
# Deploy Forex Trading Resources to GitHub Pages
# Run this AFTER: gh auth login
# This creates a permanent, public website with your trading resource templates

set -e

REPO_NAME="forex-trading-resources"
REPO_DIR="$(dirname "$0")"

echo "=== Forex Trading Resources — GitHub Pages Deploy ==="
echo ""

# Check if gh is authenticated
if ! gh auth status 2>&1 | grep -q "Logged in"; then
    echo "ERROR: You are not logged in to GitHub."
    echo "Run: gh auth login"
    echo "Then re-run this script."
    exit 1
fi

echo "✓ GitHub authenticated"
echo ""

# Initialize git repo if not already
cd "$REPO_DIR"
if [ ! -d .git ]; then
    git init
    git checkout -b main
fi

# Set git identity if not set
if [ -z "$(git config user.name)" ]; then
    git config user.name "Stephen Troxel"
    git config user.email "stephentroxel@gmail.com"
fi

# Add all files
git add -A
git commit -m "Forex trading resource templates for The Small Account Forex Income Blueprint" || true

# Create GitHub repo (public, needed for free GitHub Pages)
echo "Creating GitHub repository: $REPO_NAME ..."
if gh repo view "$REPO_NAME" 2>/dev/null; then
    echo "Repository already exists. Pushing updates..."
    git remote set-url origin "https://github.com/stroxel1/$REPO_NAME.git" 2>/dev/null || \
    git remote add origin "https://github.com/stroxel1/$REPO_NAME.git"
else
    gh repo create "$REPO_NAME" --public --source=. --remote=origin --push
fi

git push -u origin main 2>/dev/null || git push origin main

# Enable GitHub Pages
echo ""
echo "Enabling GitHub Pages..."
gh api repos/stroxel1/$REPO_NAME/pages -X POST -f "build_type=workflow" 2>/dev/null || \
gh api repos/stroxel1/$REPO_NAME/pages -X POST -f "source[branch]=main" -f "source[path]=/" 2>/dev/null || \
echo "Note: Pages may need manual enablement in repo settings."

echo ""
echo "=== Deploy Complete ==="
echo ""
echo "Your permanent resource URLs:"
echo "  Landing page:  https://stroxel1.github.io/$REPO_NAME/"
echo "  Journal:       https://stroxel1.github.io/$REPO_NAME/trading-journal-template.html"
echo "  Trading Plan:  https://stroxel1.github.io/$REPO_NAME/trading-plan-template.html"
echo "  Calculator:    https://stroxel1.github.io/$REPO_NAME/position-sizing-calculator.html"
echo "  Risk Policy:   https://stroxel1.github.io/$REPO_NAME/risk-policy-template.html"
echo ""
echo "Note: GitHub Pages may take 5-10 minutes to build on first deploy."
echo "These URLs are permanent as long as the GitHub repo exists."
