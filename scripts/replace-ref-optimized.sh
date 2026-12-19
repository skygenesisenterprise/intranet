#!/bin/bash
set -e

# Optimized script to replace intranet, intranet references with intranet

REPO_ROOT="/home/liam/Bureau/enterprise/intranet"
cd "$REPO_ROOT"

echo "Starting replacements..."
echo ""

# Pattern for file types
FILE_PATTERN="\( -name \"*.ts\" -o -name \"*.tsx\" -o -name \"*.js\" -o -name \"*.jsx\" -o -name \"*.json\" -o -name \"*.md\" -o -name \"*.yaml\" -o -name \"*.yml\" -o -name \"*.txt\" -o -name \"*.html\" -o -name \"*.css\" \)"

# Exclusion patterns
EXCLUDE_PATTERN="! -path \"./node_modules/*\" ! -path \"./.git/*\" ! -path \"./.pnpm-store/*\" ! -path \"*/node_modules/*\""

# Step 1: Replace intranet (case-insensitive) with intranet
echo "=== Step 1: Replacing intranet ==="
find . -type f \( $FILE_PATTERN \) $EXCLUDE_PATTERN -exec grep -l "intranet" {} + | while read -r file; do
    sed -i 's/intranet/intranet/gi' "$file"
done
echo "Step 1 completed"
echo ""

# Step 2: Replace Intranet (with space) with Intranet
echo "=== Step 2: Replacing Intranet ==="
find . -type f \( $FILE_PATTERN \) $EXCLUDE_PATTERN -exec grep -l "Intranet" {} + | while read -r file; do
    sed -i 's/Intranet/Intranet/g' "$file"
done
echo "Step 2 completed"
echo ""

# Step 3: Replace intranet (case-insensitive) with intranet
echo "=== Step 3: Replacing intranet ==="
find . -type f \( $FILE_PATTERN \) $EXCLUDE_PATTERN -exec grep -l "intranet" {} + | while read -r file; do
    sed -i 's/intranet/intranet/gi' "$file"
done
echo "Step 3 completed"
echo ""

# Step 4: Replace Intranet (case-sensitive) with Intranet
echo "=== Step 4: Replacing Intranet ==="
find . -type f \( $FILE_PATTERN \) $EXCLUDE_PATTERN -exec grep -l "Intranet" {} + | while read -r file; do
    sed -i 's/Intranet/Intranet/g' "$file"
done
echo "Step 4 completed"
echo ""

echo "All replacements completed!"
echo ""
echo "Checking for remaining references..."
echo ""

# Check for remaining references
REMAINING_ASTRON=$(grep -r "intranet" --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx" --include="*.json" --include="*.md" --include="*.yaml" --include="*.yml" --include="*.txt" --include="*.html" --include="*.css" -l 2>/dev/null | grep -v node_modules | wc -l)
REMAINING_INTRANET=$(grep -r "intranet" --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx" --include="*.json" --include="*.md" --include="*.yaml" --include="*.yml" --include="*.txt" --include="*.html" --include="*.css" -l 2>/dev/null | grep -v node_modules | wc -l)

echo "Remaining files with intranet: $REMAINING_ASTRON"
echo "Remaining files with intranet: $REMAINING_INTRANET"
