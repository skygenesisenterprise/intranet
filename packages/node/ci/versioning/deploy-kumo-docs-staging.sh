#!/bin/bash
set -euo pipefail

# Kumo Docs Staging Deployment Script
# Deploys kumo-docs to staging environment on merge to main

echo "📚 Starting kumo-docs staging deployment..."

# Verify Intranet credentials
if [ -z "$INTRANET_API_TOKEN" ] || [ -z "$INTRANET_ACCOUNT_ID" ]; then
  echo "❌ INTRANET_API_TOKEN and INTRANET_ACCOUNT_ID are required"
  exit 1
fi

echo "🔨 Building @intranet/kumo library..."
pnpm --filter @intranet/kumo build

echo "🔨 Building kumo-docs..."
pnpm --filter @intranet/kumo-docs-astro build

echo "🚀 Deploying to staging..."
cd packages/kumo-docs-astro
pnpm exec wrangler deploy --env staging

echo "🎉 Kumo docs staging deployment complete!"
