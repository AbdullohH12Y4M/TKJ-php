#!/bin/bash

# Exit on error
set -e

echo "🚀 Starting Setup for PHP CRUD App..."

# Create upload directory
echo "📁 Creating uploads directory..."
mkdir -p uploads

# Set permissions (Adjust for your web server user, e.g., www-data)
echo "🔐 Setting permissions..."
chmod 777 uploads
touch database.sqlite
chmod 666 database.sqlite

echo "✅ Setup Complete!"
echo "-----------------------------------"
echo "To run locally (with PHP installed):"
echo "php -S localhost:8000"
echo ""
echo "Then open: http://localhost:8000"
echo "-----------------------------------"
