# Apple Pay Setup for iOS

## Current Status
The Flutter app is configured with Apple Pay parameters for APS integration:
- Merchant Identifier: `merchant.amtpl.app`
- Country Code: `SA` (Saudi Arabia)
- APS hosted checkout parameters are automatically included when Apple Pay is selected

## Required iOS Configuration

### 1. Enable Apple Pay Capability in Xcode

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select the **Runner** target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability**
5. Search for and add **Apple Pay**
6. In the Apple Pay section, ensure `merchant.amtpl.app` is listed

### 2. Configure Entitlements File

An entitlements file has been created at `ios/Runner/Runner.entitlements` with:
```xml
<key>com.apple.developer.in-app-payments</key>
<array>
    <string>merchant.amtpl.app</string>
</array>
```

**In Xcode:**
1. Select the **Runner** target
2. Go to **Build Settings** tab
3. Search for "Code Signing Entitlements"
4. Set it to: `Runner/Runner.entitlements`

### 3. APS Dashboard Configuration

1. Log into APS (Amazon Payment Services) dashboard
2. Go to **Apple Pay Settings**
3. Upload your **Payment Processing Certificate** from Apple Developer
4. Verify merchant identifier `merchant.amtpl.app` is configured
5. Ensure sandbox/UAT environment is enabled for testing

### 4. Apple Developer Account Setup

1. In Apple Developer portal, ensure:
   - Merchant ID `merchant.amtpl.app` is created
   - Merchant ID is enabled for your App ID
   - Payment Processing Certificate is created and downloaded

### 5. Testing Apple Pay in UAT/Sandbox

**YES - You CAN test Apple Pay in iOS Simulator for APS UAT!**

Since we're using APS **hosted checkout** (WebView), Apple Pay testing works in the iOS Simulator:

#### Testing in iOS Simulator:
1. Build and run your app in iOS Simulator (iPhone 6 or newer)
2. Navigate to payment test screen
3. Select "Apple Pay" payment method
4. APS hosted checkout page will load in WebView
5. Apple Pay button should appear on the APS payment page
6. When Apple Pay payment sheet appears:
   - Go to Simulator menu: **Features** → **Authorize Apple Pay**
   - OR use keyboard shortcut: **Command + Shift + A**
7. This simulates successful Apple Pay authorization
8. APS sandbox will process the payment and redirect to `backToMerchant`
9. Your app will extract response and show payment result

#### Testing on Physical Device (Recommended for Full Validation):
- Use Apple's test cards in sandbox mode
- Ensure device has a card added to Wallet (or add test card)
- Physical device testing is recommended for final validation but not required for UAT

## How It Works in WebView

1. User selects "Apple Pay" in the payment screen
2. Flutter code sets `useApplePay = true`
3. APS hosted checkout form includes:
   - `digital_wallet=APPLE_PAY`
   - `apple_merchant_identifier=merchant.amtpl.app`
   - `country_code=SA`
4. APS hosted checkout page detects Apple Pay and shows Apple Pay button
5. WKWebView natively supports Apple Pay (iOS 16+) or with restrictions (iOS 15)
6. User completes Apple Pay flow
7. APS processes payment and redirects to `backToMerchant`
8. Response is extracted from `backToMerchant` page form data
9. App navigates to payment response screen

## Troubleshooting

- **Apple Pay button not showing in WebView**: 
  - Check Apple Pay capability is enabled in Xcode
  - Verify APS sandbox environment is active (`isProduction = false`)
  - Ensure `digital_wallet=APPLE_PAY` parameter is included (check logs for "🍎 [APPLE_PAY]")
  - Try different iOS Simulator version (iPhone 8 or newer recommended)

- **Apple Pay authorization not working in Simulator**:
  - Ensure you're using **Command + Shift + A** or **Features → Authorize Apple Pay**
  - Make sure payment sheet is visible before triggering authorization
  - Check that APS sandbox accepts simulator test tokens

- **Merchant validation fails**: 
  - Verify Payment Processing Certificate is uploaded in APS dashboard
  - Check merchant identifier matches: `merchant.amtpl.app` in app, entitlements, and APS dashboard
  - Ensure entitlements file is linked in Xcode Build Settings

- **Payment fails after authorization**:
  - Check APS sandbox logs in dashboard
  - Verify all Apple Pay parameters are sent correctly (check console logs)
  - Ensure APS sandbox environment is properly configured
