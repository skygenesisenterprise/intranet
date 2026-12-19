#!/bin/bash
set -e

REPO_ROOT="/home/liam/Bureau/enterprise/intranet"
cd "$REPO_ROOT"

echo "Starting replacements..."
echo ""

# Step 1: Replace intranet (case-insensitive) with intranet
echo "=== Step 1: Replacing intranet ==="
find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.json" -o -name "*.md" -o -name "*.yaml" -o -name "*.yml" -o -name "*.txt" -o -name "*.html" -o -name "*.css" \) \
    ! -path "./node_modules/*" \
    ! -path "./.git/*" \
    ! -path "./.pnpm-store/*" \
    -exec grep -l "intranet" {} + | while read -r file; do
    echo "  Replacing in: $file"
    sed -i 's/intranet/intranet/gi' "$file"
done
echo "Step 1 completed"
echo ""

# Step 2: Replace Intranet (with space) with Intranet
echo "=== Step 2: Replacing Intranet ==="
find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.json" -o -name "*.md" -o -name "*.yaml" -o -name "*.yml" -o -name "*.txt" -o -name "*.html" -o -name "*.css" \) \
    ! -path "./node_modules/*" \
    ! -path "./.git/*" \
    ! -path "./.pnpm-store/*" \
    -exec grep -l "Intranet" {} + | while read -r file; do
    echo "  Replacing in: $file"
    sed -i 's/Intranet/Intranet/g' "$file"
done
echo "Step 2 completed"
echo ""

# Step 3: Replace intranet (case-insensitive) with intranet
echo "=== Step 3: Replacing intranet ==="
find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.json" -o -name "*.md" -o -name "*.yaml" -o -name "*.yml" -o -name "*.txt" -o -name "*.html" -o -name "*.css" \) \
    ! -path "./node_modules/*" \
    ! -path "./.git/*" \
    ! -path "./.pnpm-store/*" \
    -exec grep -l "intranet" {} + | while read -r file; do
    echo "  Replacing in: $file"
    sed -i 's/intranet/intranet/gi' "$file"
done
echo "Step 3 completed"
echo ""

echo "All replacements completed!"
echo ""

# Count remaining references
REMAINING_ASTRON=$(find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.json" -o -name "*.md" -o -name "*.yaml" -o -name "*.yml" -o -name "*.txt" -o -name "*.html" -o -name "*.css" \) \
    ! -path "./node_modules/*" \
    ! -path "./.git/*" \
    ! -path "./.pnpm-store/*" \
    -exec grep -l "intranet" {} + | wc -l)

REMAINING_INTRANET=$(find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.json" -o -name "*.md" -o -name "*.yaml" -o -name "*.yml" -o -name "*.txt" -o -name "*.html" -o -name "*.css" \) \
    ! -path "./node_modules/*" \
    ! -path "./.git/*" \
    ! -path "./.pnpm-store/*" \
    -exec grep -l "intranet" {} + | wc -l)

echo "Remaining files with intranet: $REMAINING_ASTRON"
echo "Remaining files with intranet: $REMAINING_INTRANET"
