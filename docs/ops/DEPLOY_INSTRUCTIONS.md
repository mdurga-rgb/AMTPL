# Firebase App Hosting Deployment Instructions

## Status
✅ **Web app built successfully** - The Flutter web app has been compiled and is ready for deployment.

## Deployment Steps

### Step 1: Authenticate with Firebase
You need to authenticate with Firebase CLI first:

```bash
firebase login --reauth
```

This will open a browser window for you to authenticate with your Google account.

### Step 2: Verify Project Setup
Check that you're using the correct project:

```bash
firebase use insurance-8ee01
```

### Step 3: Deploy to Firebase Hosting
Deploy the web app:

```bash
firebase deploy --only hosting
```

## Expected Deployment URL

Once deployed successfully, your app will be available at:

**https://insurance-8ee01.web.app**

or

**https://insurance-8ee01.firebaseapp.com**

## Quick Deploy Command

Run this single command (after authentication):

```bash
firebase login --reauth && firebase use insurance-8ee01 && firebase deploy --only hosting
```

## Configuration Summary

- **Project ID:** `insurance-8ee01`
- **Build Directory:** `build/web`
- **Base URL:** `https://www.apiamtpl.com/MobilAppAPI`
- **LoginVerifyOTP Endpoint:** `https://www.apiamtpl.com/MobilAppAPI/api/Auth/LoginVerifyOTP`

## Troubleshooting

If you encounter authentication errors:
1. Run `firebase login --reauth`
2. Make sure you have access to the `insurance-8ee01` Firebase project
3. Verify your Firebase CLI is up to date: `npm install -g firebase-tools`

## After Deployment

Once deployed, you can:
1. View your app at the Firebase Hosting URL
2. Test the login/OTP functionality with the new secure endpoint
3. Share the link with your team/client

