library;
class CertificatePinningHelper {
  static Map<String, List<String>> getCertificatePins() {
    return {
      'apiamtpl.com': [
      ],
      'www.apiamtpl.com': [
      ],
      'paymentservices.payfort.com': [
      ],
      'sbpaymentservices.payfort.com': [
      ],
    };
  }
  static String getSetupInstructions() {
    return '''
Certificate Pinning Setup Instructions:
1. Get certificate pins for each domain:
   openssl s_client -servername <domain> -connect <domain>:443 < /dev/null 2>/dev/null | openssl x509 -pubkey -noout | openssl pkey -pubin -outform der | openssl dgst -sha256 -binary | openssl enc -base64
2. Add pins to android/app/src/main/res/xml/network_security_config.xml:
   <pin-set expiration="2025-12-31">
     <pin digest="SHA-256">YOUR_CERTIFICATE_PIN_HERE</pin>
   </pin-set>
3. Update expiration date before it expires (recommend 6-12 months)
4. Test thoroughly before deploying to production
5. Keep backup pins in case of certificate rotation
''';
  }
}