const functions = require('firebase-functions');
const admin = require('firebase-admin');
const axios = require('axios');

admin.initializeApp();

// Helper: build APS signature per PayFort/APS spec
function buildSignature(params, shaRequestPhrase) {
  const sortedKeys = Object.keys(params)
    .filter((k) => params[k] !== undefined && params[k] !== null && params[k] !== '')
    .sort();

  const concatenated = sortedKeys
    .map((k) => `${k}=${params[k]}`)
    .join('');

  // Signature is SHA-256 of requestPhrase + concatenated + requestPhrase
  const crypto = require('crypto');
  const hash = crypto
    .createHash('sha256')
    .update(`${shaRequestPhrase}${concatenated}${shaRequestPhrase}`)
    .digest('hex');
  return hash;
}

// HTTPS Function: Generate APS SDK token
exports.generateApsSdkToken = functions
  .region('us-central1')
  .https.onRequest(async (req, res) => {
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    if (req.method === 'OPTIONS') {
      return res.status(204).send('');
    }

    if (req.method !== 'POST') {
      return res.status(405).json({ error: 'Method not allowed' });
    }

    try {
      const {
        merchant_reference,
        amount, // major units
        currency = 'SAR',
        language = 'en',
        digital_wallet,
      } = req.body || {};

      if (!merchant_reference || typeof amount !== 'number') {
        return res.status(400).json({ error: 'merchant_reference and amount (number) are required' });
      }

      // Load secrets from env (set via Firebase runtime config or env variables)
      const merchantIdentifier = process.env.APS_MERCHANT_IDENTIFIER;
      const accessCode = process.env.APS_ACCESS_CODE;
      const shaRequestPhrase = process.env.APS_SHA_REQUEST_PHRASE;
      const environment = process.env.APS_ENV || 'sandbox'; // 'sandbox' | 'production'

      if (!merchantIdentifier || !accessCode || !shaRequestPhrase) {
        return res.status(500).json({ error: 'Server not configured with APS credentials' });
      }

      const endpoint =
        environment === 'production'
          ? 'https://paymentservices.payfort.com/FortAPI/paymentApi'
          : 'https://sbpaymentservices.payfort.com/FortAPI/paymentApi';

      // Prepare request for SDK_TOKEN
      const params = {
        access_code: accessCode,
        merchant_identifier: merchantIdentifier,
        merchant_reference,
        amount: Math.round(amount * 100), // minor units
        currency,
        language,
        command: 'SDK_TOKEN',
      };

      if (digital_wallet) {
        params.digital_wallet = digital_wallet; // e.g., APPLE_PAY
      }

      params.signature = buildSignature(params, shaRequestPhrase).toUpperCase();

      const { data } = await axios.post(endpoint, params, {
        headers: { 'Content-Type': 'application/json' },
        timeout: 15000,
      });

      if (!data || !data.sdk_token) {
        return res.status(502).json({ error: 'Failed to obtain sdk_token from APS', details: data });
      }

      return res.status(200).json({ sdk_token: data.sdk_token, raw: data });
    } catch (err) {
      console.error('generateApsSdkToken error', err?.response?.data || err?.message || err);
      return res.status(500).json({ error: 'Internal error', details: err?.response?.data || err?.message });
    }
  });


