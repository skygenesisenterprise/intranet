#!/bin/bash
set -e

# Script to replace intranet, intranet, and discord references with intranet

REPO_ROOT="/home/liam/Bureau/enterprise/intranet"
cd "$REPO_ROOT"

echo "Starting replacements..."
echo ""

# Function to replace in files
replace_in_files() {
    local pattern=$1
    local replacement=$2
    local file_pattern=$3
    local description=$4
    
    echo "Replacing: $description"
    echo "Pattern: $pattern -> $replacement"
    
    # Find all files matching the pattern, excluding node_modules and .git
    find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.json" -o -name "*.md" -o -name "*.yaml" -o -name "*.yml" -o -name "*.txt" -o -name "*.html" -o -name "*.css" \) \
        ! -path "./node_modules/*" \
        ! -path "./.git/*" \
        ! -path "./.pnpm-store/*" \
        ! -path "*/node_modules/*" \
        -exec grep -l "$pattern" {} + | while read -r file; do
        echo "  Processing: $file"
        sed -i "s/$pattern/$replacement/g" "$file"
    done
    
    echo "Completed: $description"
    echo ""
}

# Step 1: Replace intranet (case-insensitive)
echo "=== Step 1: Replacing intranet ==="
find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.json" -o -name "*.md" -o -name "*.yaml" -o -name "*.yml" -o -name "*.txt" -o -name "*.html" -o -name "*.css" \) \
    ! -path "./node_modules/*" \
    ! -path "./.git/*" \
    ! -path "./.pnpm-store/*" \
    -exec grep -l "intranet" {} + | while read -r file; do
    echo "  Processing: $file"
    sed -i 's/intranet/intranet/gi' "$file"
done

echo "Step 1 completed"
echo ""

# Step 2: Replace Intranet (with space)
echo "=== Step 2: Replacing Intranet ==="
find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.json" -o -name "*.md" -o -name "*.yaml" -o -name "*.yml" -o -name "*.txt" -o -name "*.html" -o -name "*.css" \) \
    ! -path "./node_modules/*" \
    ! -path "./.git/*" \
    ! -path "./.pnpm-store/*" \
    -exec grep -l "Intranet" {} + | while read -r file; do
    echo "  Processing: $file"
    sed -i 's/Intranet/Intranet/g' "$file"
done

echo "Step 2 completed"
echo ""

# Step 3: Replace intranet (case-insensitive)
echo "=== Step 3: Replacing intranet ==="
find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.json" -o -name "*.md" -o -name "*.yaml" -o -name="*.yml" -o -name "*.txt" -o -name "*.html" -o -name "*.css" \) \
    ! -path "./node_modules/*" \
    ! -path "./.git/*" \
    ! -path "./.pnpm-store/*" \
    -exec grep -l "intranet" {} + | while read -r file; do
    echo "  Processing: $file"
    sed -i 's/intranet/intranet/gi' "$file"
done

echo "Step 3 completed"
echo ""

# Step 4: Replace Intranet (with capital N)
echo "=== Step 4: Replacing Intranet ==="
find . -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" -o -name "*.json" -o -name "*.md" -o -name "*.yaml" -o -name "*.yml" -o -name "*.txt" -o -name "*.html" -o -name "*.css" \) \
    ! -path "./node_modules/*" \
    ! -path "./.git/*" \
    ! -path "./.pnpm-store/*" \
    -exec grep -l "Intranet" {} + | while read -r file; do
    echo "  Processing: $file"
    sed -i 's/Intranet/Intranet/g' "$file"
done

echo "Step 4 completed"
echo ""

echo "All replacements completed!"
echo ""
echo "Files modified can be checked with: git status"
