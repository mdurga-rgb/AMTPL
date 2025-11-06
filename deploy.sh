#!/bin/bash

# Firebase Hosting Deployment Script for AMTPL
# Run this script after authenticating with Firebase

echo "=========================================="
echo "Firebase Hosting Deployment"
echo "=========================================="
echo ""

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI is not installed"
    echo "Install it with: npm install -g firebase-tools"
    exit 1
fi

# Check if already logged in
echo "🔐 Checking Firebase authentication..."
if ! firebase projects:list &> /dev/null; then
    echo "⚠️  Not authenticated. Please run: firebase login --reauth"
    echo ""
    echo "Opening browser for authentication..."
    firebase login --reauth
fi

echo ""
echo "📦 Setting Firebase project..."
firebase use insurance-8ee01

echo ""
echo "🚀 Deploying to Firebase Hosting..."
firebase deploy --only hosting

if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo "✅ Deployment Successful!"
    echo "=========================================="
    echo ""
    echo "🌐 Your app is live at:"
    echo "   https://insurance-8ee01.web.app"
    echo "   https://insurance-8ee01.firebaseapp.com"
    echo ""
else
    echo ""
    echo "=========================================="
    echo "❌ Deployment Failed"
    echo "=========================================="
    echo "Please check the error messages above."
    exit 1
fi

