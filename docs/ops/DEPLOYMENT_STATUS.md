# Deployment Status & Instructions

## ⚠️ Permission Issues Detected

You're experiencing permission issues with the `insurance-8ee01` Firebase project. The account needs proper IAM roles to deploy.

## Required Permissions

Your Google account needs these roles on the `insurance-8ee01` project:
- **Firebase Admin** or
- **Firebase Hosting Admin** (for hosting deployment)
- **Cloud Firestore Admin** (for Firestore rules)
- **Storage Admin** (for Storage rules)

## Quick Fix Options

### Option 1: Request Permissions
Ask the project owner to grant you the **Firebase Admin** role:
1. Go to [Firebase Console](https://console.firebase.google.com/project/insurance-8ee01/settings/iam)
2. Add your email with **Firebase Admin** role

### Option 2: Deploy Rules via Console
If you can't get CLI permissions, deploy rules manually:
1. **Firestore Rules**: Go to [Firestore Rules](https://console.firebase.google.com/project/insurance-8ee01/firestore/rules)
   - Copy content from `firestore.rules`
   - Paste and Publish

2. **Storage Rules**: Go to [Storage Rules](https://console.firebase.google.com/project/insurance-8ee01/storage/rules)
   - Copy content from `storage.rules`
   - Paste and Publish

3. **Hosting**: Use Firebase Console or get hosting permissions

## Deployment Commands (Once Permissions are Granted)

```bash
# 1. Deploy Firestore Rules
firebase deploy --only firestore:rules

# 2. Deploy Storage Rules  
firebase deploy --only storage

# 3. Deploy Hosting
firebase deploy --only hosting
```

Or deploy all at once:
```bash
firebase deploy
```

## Expected URLs After Deployment

- **Hosting**: https://insurance-8ee01.web.app
- **Hosting (alternate)**: https://insurance-8ee01.firebaseapp.com

## Current Configuration

✅ **Web app built**: `build/web` (ready)
✅ **Firebase config**: Configured for `insurance-8ee01`
✅ **API Endpoint**: Updated to `https://www.apiamtpl.com/MobilAppAPI/api/Auth/LoginVerifyOTP`
✅ **Rules files**: Ready (`firestore.rules` and `storage.rules`)

## Alternative: Deploy to Different Project

If you have admin access to another project (like `amtpl001`), you can deploy there:

```bash
firebase use amtpl001
firebase deploy --only hosting
```

