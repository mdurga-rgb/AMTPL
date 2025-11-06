# amtpl

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Reference: Auth Login API cURL Example

Sample cURL POST request to `http://183.82.125.61/MobileAppApi/api/Auth/Login`:

```bash
curl -X POST 'http://183.82.125.61/MobileAppApi/api/Auth/Login' \
  -H "accept: */*" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "IdentityNo": "1023657495",
    "IpAddress": "1.2.3.4",
    "DeviceId": "device123",
    "FCMId": "fcm123",
    "MobileAppVersion": "1.0.0"
}'
```

Sample API response:

```json
{
  "RegNo": "93844",
  "MobileNo": "580235141",
  "EmailId": "g.geethanjali1@amtpl.com",
  "Lng": "en",
  "St": {
    "StatusCode": "S",
    "StatusDesc": "OTP Sent Successfully Please Verify",
    "StatusDescAr": null
  }
}
```
