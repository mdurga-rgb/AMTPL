const { onRequest, onCall, HttpsError } = require('firebase-functions/v2/https');
const { setGlobalOptions } = require('firebase-functions/v2');
const admin = require('firebase-admin');
const axios = require('axios');

admin.initializeApp();

// Set global options for all functions
setGlobalOptions({ region: 'us-central1' });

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
exports.generateApsSdkToken = onRequest(async (req, res) => {
    // Restrict CORS to specific origins for security
    const allowedOrigins = [
      'https://apiamtpl.com',
      'https://www.apiamtpl.com',
      // Add your production app domains here
    ];
    
    const origin = req.headers.origin;
    if (allowedOrigins.includes(origin)) {
      res.set('Access-Control-Allow-Origin', origin);
    }
    res.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    res.set('Access-Control-Allow-Credentials', 'true');
    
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

// HTTPS Function: Handle payment callback from PayFort
// This function receives redirects from PayFort, extracts merchant_reference,
// retrieves JWT token from Firestore, and calls CheckPaymentStatus API
exports.handlePaymentCallback = onRequest(async (req, res) => {
    // Restrict CORS to specific origins for security
    const allowedOrigins = [
      'https://apiamtpl.com',
      'https://www.apiamtpl.com',
      'https://paymentservices.payfort.com',
      'https://sbpaymentservices.payfort.com',
      // Add your production app domains here
    ];
    
    const origin = req.headers.origin;
    if (allowedOrigins.includes(origin)) {
      res.set('Access-Control-Allow-Origin', origin);
    }
    res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type');
    res.set('Access-Control-Allow-Credentials', 'true');
    
    if (req.method === 'OPTIONS') {
      return res.status(204).send('');
    }

    // PayFort can redirect with either GET or POST
    // Handle both methods
    if (req.method !== 'GET' && req.method !== 'POST') {
      return res.status(405).json({ error: 'Method not allowed. Use GET or POST.' });
    }

    try {
      // Extract merchant_reference from query parameters (GET) or body (POST)
      // PayFort typically sends it in query params, but can also POST form data
      let merchantReference = req.query.merchant_reference || req.query.merchantReference;
      
      // If not in query params, check POST body (form data or JSON)
      if (!merchantReference && req.method === 'POST') {
        // Handle form-encoded POST data
        if (req.body) {
          if (typeof req.body === 'object') {
            merchantReference = req.body.merchant_reference || req.body.merchantReference;
          } else if (typeof req.body === 'string') {
            // Parse form-encoded string
            const querystring = require('querystring');
            const parsed = querystring.parse(req.body);
            merchantReference = parsed.merchant_reference || parsed.merchantReference;
          }
        }
      }
      
      // Also check for merchant_reference in URL path (some gateways include it)
      if (!merchantReference) {
        const urlParts = req.url.split('?');
        const pathParts = urlParts[0].split('/');
        for (const part of pathParts) {
          if (part.startsWith('MOT') || part.length > 10) {
            merchantReference = part;
            break;
          }
        }
      }
      
      if (!merchantReference) {
        console.error('handlePaymentCallback: Missing merchant_reference parameter');
        return res.status(400).json({ 
          error: 'Missing merchant_reference parameter',
          St: {
            StatusCode: 'F',
            StatusDesc: 'Invalid parameter format : merchant_reference',
            StatusDescAr: 'تنسيق المعامل غير صحيح: merchant_reference'
          },
          PaymentStatus: 'Invalid parameter format : merchant_reference',
          TransactionId: null
        });
      }

      console.log(`handlePaymentCallback: Processing payment status check for merchant_reference: ${merchantReference}`);

      // Look up payment session in Firestore
      const db = admin.firestore();
      const sessionDoc = await db.collection('payment_sessions').doc(merchantReference).get();

      if (!sessionDoc.exists) {
        console.error(`handlePaymentCallback: Payment session not found for merchant_reference: ${merchantReference}`);
        return res.status(404).json({
          St: {
            StatusCode: 'F',
            StatusDesc: 'Payment session not found',
            StatusDescAr: 'جلسة الدفع غير موجودة'
          },
          PaymentStatus: 'Session not found',
          TransactionId: null
        });
      }

      const sessionData = sessionDoc.data();
      const jwtToken = sessionData.jwtToken;

      if (!jwtToken) {
        console.error(`handlePaymentCallback: JWT token not found in session for merchant_reference: ${merchantReference}`);
        return res.status(500).json({
          St: {
            StatusCode: 'F',
            StatusDesc: 'Authentication token not found',
            StatusDescAr: 'رمز المصادقة غير موجود'
          },
          PaymentStatus: 'Authentication error',
          TransactionId: null
        });
      }

      // Check if session expired
      const expiresAt = sessionData.expiresAt?.toDate();
      if (expiresAt && expiresAt < new Date()) {
        console.error(`handlePaymentCallback: Payment session expired for merchant_reference: ${merchantReference}`);
        // Clean up expired session
        await db.collection('payment_sessions').doc(merchantReference).delete();
        return res.status(410).json({
          St: {
            StatusCode: 'F',
            StatusDesc: 'Payment session expired',
            StatusDescAr: 'انتهت صلاحية جلسة الدفع'
          },
          PaymentStatus: 'Session expired',
          TransactionId: null
        });
      }

      // Get API config from Firestore
      const apiConfigDoc = await db.collection('api_config').doc('settings').get();
      if (!apiConfigDoc.exists) {
        console.error('handlePaymentCallback: API config not found in Firestore');
        return res.status(500).json({
          St: {
            StatusCode: 'F',
            StatusDesc: 'API configuration not found',
            StatusDescAr: 'إعدادات API غير موجودة'
          },
          PaymentStatus: 'Configuration error',
          TransactionId: null
        });
      }

      const apiConfig = apiConfigDoc.data();
      const apiDomain = apiConfig.domain || apiConfig.baseUrl;
      if (!apiDomain) {
        console.error('handlePaymentCallback: API domain not configured in Firestore');
        return res.status(500).json({
          St: {
            StatusCode: 'F',
            StatusDesc: 'API domain not configured',
            StatusDescAr: 'مجال API غير مُكوّن'
          },
          PaymentStatus: 'Configuration error',
          TransactionId: null
        });
      }

      // Build API URL from Firestore config
      const baseUrl = apiDomain.endsWith('/') ? apiDomain.slice(0, -1) : apiDomain;
      const apiUrl = `${baseUrl}/MobilAppAPI/api/Payments/CheckPaymentStatus?merchant_reference=${encodeURIComponent(merchantReference)}`;
      
      console.log(`handlePaymentCallback: Calling CheckPaymentStatus API for merchant_reference: ${merchantReference}`);
      console.log(`handlePaymentCallback: Using API URL: ${apiUrl}`);
      
      let apiResponse;
      try {
        apiResponse = await axios.get(apiUrl, {
          headers: {
            'Authorization': `Bearer ${jwtToken}`,
            'Content-Type': 'application/json',
            'Accept': 'application/json'
          },
          timeout: 30000
        });
      } catch (apiError) {
        console.error('handlePaymentCallback: Error calling CheckPaymentStatus API:', apiError?.response?.data || apiError?.message);
        
        // If API call failed, return error response
        return res.status(502).json({
          St: {
            StatusCode: 'F',
            StatusDesc: apiError?.response?.data?.St?.StatusDesc || 'Failed to check payment status',
            StatusDescAr: apiError?.response?.data?.St?.StatusDescAr || 'فشل التحقق من حالة الدفع'
          },
          PaymentStatus: apiError?.response?.data?.PaymentStatus || 'API Error',
          TransactionId: apiError?.response?.data?.TransactionId || null
        });
      }

      // Log payment status check result
      const paymentStatusResult = {
        merchantReference: merchantReference,
        userId: sessionData.userId,
        quotationNo: sessionData.quotationNo,
        lob: sessionData.lob,
        type: sessionData.type,
        apiResponse: apiResponse.data,
        checkedAt: admin.firestore.FieldValue.serverTimestamp()
      };

      // Store payment status check result in Firestore for audit trail
      try {
        await db.collection('payment_status_checks').add(paymentStatusResult);
      } catch (auditError) {
        console.error('handlePaymentCallback: Error storing audit trail:', auditError);
        // Don't fail the request if audit logging fails
      }

      // Clean up payment session after successful check
      try {
        await db.collection('payment_sessions').doc(merchantReference).delete();
        console.log(`handlePaymentCallback: Cleaned up payment session for merchant_reference: ${merchantReference}`);
      } catch (cleanupError) {
        console.error('handlePaymentCallback: Error cleaning up session:', cleanupError);
        // Don't fail the request if cleanup fails
      }

      // Return the API response
      console.log(`handlePaymentCallback: Payment status check completed for merchant_reference: ${merchantReference}`);
      return res.status(200).json(apiResponse.data);

    } catch (err) {
      console.error('handlePaymentCallback: Unexpected error:', err);
      return res.status(500).json({
        St: {
          StatusCode: 'F',
          StatusDesc: 'Internal server error',
          StatusDescAr: 'خطأ في الخادم'
        },
        PaymentStatus: 'Error',
        TransactionId: null,
        error: err?.message
      });
    }
  });

// Helper: Verify admin authentication
async function verifyAdmin(uid) {
  try {
    if (!uid) {
      throw new Error('User ID required');
    }

    // Check if user is admin
    const adminDoc = await admin.firestore().collection('admin_users').doc(uid).get();
    if (!adminDoc.exists) {
      throw new Error('User is not an admin');
    }

    const adminData = adminDoc.data();
    if (!adminData.isActive) {
      throw new Error('Admin account is not active');
    }

    // Check if user is admin or super_admin
    if (adminData.role !== 'admin' && adminData.role !== 'super_admin') {
      throw new Error('Only admins can update configuration');
    }

    // Get user email from auth or admin data
    let email = adminData.email || '';
    try {
      const userRecord = await admin.auth().getUser(uid);
      email = userRecord.email || email;
    } catch (e) {
      // If we can't get user record, use email from admin data
    }

    return { uid, email };
  } catch (error) {
    throw new Error(`Authentication failed: ${error.message}`);
  }
}

// Helper: Create audit log entry
async function createAuditLog(action, collection, documentId, adminUid, adminEmail, changes) {
  try {
    const db = admin.firestore();
    await db.collection('admin_logs').add({
      action: action,
      collection: collection,
      documentId: documentId,
      adminUid: adminUid,
      adminEmail: adminEmail,
      changes: changes,
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
    });
  } catch (error) {
    console.error('Error creating audit log:', error);
    // Don't fail the request if audit logging fails
  }
}

// HTTPS Callable Function: Update Payment Configuration
// Allows clients to update payment config without admin restrictions
exports.updatePaymentConfig = onCall(async (request) => {
  const { data, auth } = request;
  const context = { auth };
  
  try {
      // Allow updates without authentication requirement - clients can change configs freely
      // Optional: Get user info if authenticated for audit logging
      let uid = 'anonymous';
      let email = 'anonymous@client.local';
      
      if (context.auth) {
        try {
          const adminInfo = await verifyAdmin(context.auth.uid);
          uid = adminInfo.uid;
          email = adminInfo.email;
        } catch (e) {
          // Not an admin, but allow update anyway - use auth uid if available
          uid = context.auth.uid;
          email = context.auth.email || email;
        }
      }

      // Validate input data
      const {
        merchantIdentifier,
        accessCode,
        shaRequestPhrase,
        shaResponsePhrase,
        shaType,
        environment,
        currency,
      } = data;

      // Validate required fields
      if (!merchantIdentifier || !accessCode || !shaRequestPhrase || !shaResponsePhrase) {
        throw new HttpsError(
          'invalid-argument',
          'Missing required fields: merchantIdentifier, accessCode, shaRequestPhrase, shaResponsePhrase'
        );
      }

      // Validate environment
      if (environment && environment !== 'sandbox' && environment !== 'production') {
        throw new HttpsError(
          'invalid-argument',
          'Invalid environment. Must be "sandbox" or "production"'
        );
      }

      // Validate SHA type
      const validShaTypes = ['SHA256', 'SHA512', 'SHA1'];
      if (shaType && !validShaTypes.includes(shaType)) {
        throw new HttpsError(
          'invalid-argument',
          'Invalid SHA type. Must be SHA256, SHA512, or SHA1'
        );
      }

      // Validate currency (3-letter uppercase)
      if (currency && (currency.length !== 3 || currency !== currency.toUpperCase())) {
        throw new HttpsError(
          'invalid-argument',
          'Invalid currency. Must be 3-letter uppercase code (e.g., SAR, USD)'
        );
      }

      // Update Firestore
      const db = admin.firestore();
      const configRef = db.collection('payment_config').doc('settings');
      const existingDoc = await configRef.get();

      const updateData = {
        merchantIdentifier: merchantIdentifier.trim(),
        accessCode: accessCode.trim(),
        shaRequestPhrase: shaRequestPhrase.trim(),
        shaResponsePhrase: shaResponsePhrase.trim(),
        shaType: shaType || 'SHA256',
        environment: environment || 'sandbox',
        currency: currency || 'SAR',
        lastUpdated: admin.firestore.FieldValue.serverTimestamp(),
        updatedBy: email || uid,
      };

      // Add createdAt if creating new document
      if (!existingDoc.exists) {
        updateData.id = 'settings';
        updateData.createdAt = admin.firestore.FieldValue.serverTimestamp();
      }

      await configRef.set(updateData, { merge: true });

      // Create audit log
      await createAuditLog(
        'update_payment_config',
        'payment_config',
        'settings',
        uid,
        email,
        {
          merchantIdentifier: merchantIdentifier ? '***' : undefined,
          accessCode: accessCode ? '***' : undefined,
          shaRequestPhrase: shaRequestPhrase ? '***' : undefined,
          shaResponsePhrase: shaResponsePhrase ? '***' : undefined,
          shaType: shaType,
          environment: environment,
          currency: currency,
        }
      );

      return {
        success: true,
        message: 'Payment configuration updated successfully',
      };
    } catch (error) {
      console.error('updatePaymentConfig error:', error);
      if (error instanceof HttpsError) {
        throw error;
      }
      throw new HttpsError(
        'internal',
        `Failed to update payment config: ${error.message}`
      );
    }
  });

// HTTPS Callable Function: Update API Configuration
// Allows clients to update API config without admin restrictions
exports.updateApiConfig = onCall(async (request) => {
  const { data, auth } = request;
  const context = { auth };
  
  try {
    // Allow updates without authentication requirement - clients can change endpoints freely
    // Optional: Get user info if authenticated for audit logging
    let uid = 'anonymous';
    let email = 'anonymous@client.local';
    
    if (context.auth) {
      try {
        const adminInfo = await verifyAdmin(context.auth.uid);
        uid = adminInfo.uid;
        email = adminInfo.email;
      } catch (e) {
        // Not an admin, but allow update anyway - use auth uid if available
        uid = context.auth.uid;
        email = context.auth.email || email;
      }
    }

    // Validate input data - accept 'domain' (preferred) or 'baseUrl' (for backward compatibility)
    const { domain, baseUrl } = data;
    
    let domainValue = domain || baseUrl;
    
    // Validate required fields
    if (!domainValue || typeof domainValue !== 'string' || domainValue.trim().length === 0) {
      throw new HttpsError('invalid-argument', 'Missing required field: domain');
    }

    domainValue = domainValue.trim();

    // Validate URL format (including path if provided)
    let finalDomain;
    try {
      const url = new URL(domainValue);
      if (url.protocol !== 'http:' && url.protocol !== 'https:') {
        throw new HttpsError('invalid-argument', 'Invalid URL protocol. Must be HTTP or HTTPS');
      }
      if (url.host.isEmpty) {
        throw new HttpsError('invalid-argument', 'Invalid URL format');
      }
      
      // Store the complete URL including path
      finalDomain = domainValue;
    } catch (urlError) {
      if (urlError instanceof HttpsError) {
        throw urlError;
      }
      throw new HttpsError('invalid-argument', 'Invalid URL format. Must be a valid URL (e.g., https://lbc.ggi-sa.com/MobilAppUatAPI)');
    }

      // Update Firestore - store complete URL including path
      const db = admin.firestore();
      const configRef = db.collection('api_config').doc('settings');
      const existingDoc = await configRef.get();

      const updateData = {
        domain: finalDomain,
        baseUrl: finalDomain, // Store full URL including path
        lastUpdated: admin.firestore.FieldValue.serverTimestamp(),
        updatedBy: email || uid,
      };

      // Add createdAt if creating new document
      if (!existingDoc.exists) {
        updateData.id = 'settings';
        updateData.createdAt = admin.firestore.FieldValue.serverTimestamp();
      }

      await configRef.set(updateData, { merge: true });

      // Create audit log
      await createAuditLog(
        'update_api_config',
        'api_config',
        'settings',
        uid,
        email,
        {
          domain: finalDomain, // Full URL including path
        }
      );

      return {
        success: true,
        message: 'API configuration updated successfully',
      };
    } catch (error) {
      console.error('updateApiConfig error:', error);
      if (error instanceof HttpsError) {
        throw error;
      }
      throw new HttpsError('internal', `Failed to update API config: ${error.message}`);
    }
  });


