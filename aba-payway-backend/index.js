const express = require('express');
const cors = require('cors');
const axios = require('axios');
const crypto = require('crypto');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

const PORT = process.env.PORT || 3000;
const MERCHANT_ID = process.env.MERCHANT_ID || 'ec475563';
const API_KEY = process.env.PUBLIC_KEY || '7d5364f0322db9407c78d1dfb869e6282f48d14d';
const API_URL = process.env.API_URL || 'https://checkout-sandbox.payway.com.kh/api/payment-gateway/v1/payments/purchase';
const STATUS_URL = process.env.STATUS_URL || 'https://checkout-sandbox.payway.com.kh/api/payment-gateway/v1/payments/check-transaction-2';

// Restore RSA Private Key format
let PRIVATE_KEY = process.env.RSA_PRIVATE_KEY || '';
if (PRIVATE_KEY) {
  PRIVATE_KEY = PRIVATE_KEY.replace(/\\n/g, '\n').replace(/"/g, '');
}

/**
 * Helper to generate HMAC-SHA512 signature (standard PayWay mechanism)
 */
function generateHmacSignature(concatString) {
  return crypto
    .createHmac('sha512', API_KEY)
    .update(concatString)
    .digest('base64');
}

/**
 * Helper to generate RSA-SHA256 signature using the Merchant RSA Private Key (user requirement)
 */
function generateRsaSignature(concatString) {
  try {
    const sign = crypto.createSign('RSA-SHA256');
    sign.update(concatString);
    return sign.sign(PRIVATE_KEY, 'base64');
  } catch (error) {
    console.error('Error generating RSA Signature:', error.message);
    return null;
  }
}

/**
 * Helper to sort request body alphabetically by key and concatenate values
 */
function getConcatenatedString(params) {
  const sortedKeys = Object.keys(params).sort();
  let concat = '';
  for (const key of sortedKeys) {
    if (params[key] !== undefined && params[key] !== null) {
      if (typeof params[key] === 'object') {
        concat += JSON.stringify(params[key]);
      } else {
        concat += params[key].toString();
      }
    }
  }
  return concat;
}

/**
 * Endpoint: POST /api/payway/purchase
 * Creates an ABA purchase request, signs it using RSA and HMAC, and communicates with PayWay Sandbox.
 */
app.post('/api/payway/purchase', async (req, res) => {
  try {
    const { amount, payment_option, firstname, lastname, email, phone, items } = req.body;

    if (!amount) {
      return res.status(400).json({ success: false, error: 'Amount is required' });
    }

    // Generate dynamic transaction ID and req_time
    const req_time = new Date().toISOString().replace(/[-:T.Z]/g, '').slice(0, 14); // YYYYMMDDHHMMSS
    const tran_id = 'EX' + Date.now();

    // Prepare purchase parameters (sorted order will be handled by signature builder)
    const purchaseParams = {
      req_time,
      merchant_id: MERCHANT_ID,
      tran_id,
      amount: parseFloat(amount).toFixed(2),
      payment_option: payment_option || 'abapay_khqr',
      firstname: firstname || 'Guest',
      lastname: lastname || 'User',
      email: email || 'guest@example.com',
      phone: phone || '012345678',
      type: 'purchase',
      currency: 'USD'
    };

    if (items) {
      purchaseParams.items = typeof items === 'string' ? items : Buffer.from(JSON.stringify(items)).toString('base64');
    }

    // Generate both signatures to be compatible with standard PayWay and requested RSA specs
    // ABA PayWay standard concatenation order for purchase:
    // req_time + merchant_id + tran_id + amount + items + firstname + lastname + email + phone + type + payment_option
    const concatString = req_time +
      MERCHANT_ID +
      tran_id +
      purchaseParams.amount +
      (purchaseParams.items || '') +
      purchaseParams.firstname +
      purchaseParams.lastname +
      purchaseParams.email +
      purchaseParams.phone +
      purchaseParams.type +
      purchaseParams.payment_option +
      purchaseParams.currency;

    const hmacHash = generateHmacSignature(concatString);
    const rsaHash = generateRsaSignature(concatString);

    // Build payload to send to PayWay Sandbox
    // Standard PayWay Sandbox API expects standard HMAC-SHA512 signature in the 'hash' field.
    // We compute both HMAC-SHA512 and RSA-SHA256 (for custom security validation logs).
    const hash = hmacHash;

    const payload = {
      ...purchaseParams,
      hash
    };

    console.log('--- ABA Purchase Payload ---');
    console.log(JSON.stringify(payload, null, 2));
    console.log('Concat String:', concatString);
    console.log('HMAC Signature:', hmacHash);
    console.log('RSA Signature:', rsaHash);

    // Call ABA PayWay Sandbox API
    const response = await axios.post(API_URL, payload, {
      headers: {
        'Content-Type': 'application/json'
      }
    });

    console.log('--- ABA PayWay Response ---');
    console.log(response.data);

    const paywayData = response.data;
    const isSuccess = paywayData && (
      (paywayData.qrString && paywayData.qrString.length > 0) ||
      (paywayData.qrImage && paywayData.qrImage.length > 0) ||
      paywayData.status === 0 ||
      paywayData.status === '0' ||
      paywayData.status === '00' ||
      (typeof paywayData.status === 'object' && (
        paywayData.status.code === 0 ||
        paywayData.status.code === '0' ||
        paywayData.status.code === '00'
      ))
    );

    // Construct dynamic abapay_deeplink using URL-encoded qrString
    let abapayDeeplink = undefined;
    if (paywayData && paywayData.qrString) {
      abapayDeeplink = `abamobilebank://ababank.com?type=payway&qrcode=${encodeURIComponent(paywayData.qrString)}`;
      paywayData.abapay_deeplink = abapayDeeplink; // Also inject it inside paywayResponse for total controller compatibility!
    }

    // Return 200 OK always to Flutter client to prevent Dio 500 errors, managing status inside JSON
    return res.status(200).json({
      success: isSuccess,
      tran_id,
      req_time,
      amount: purchaseParams.amount,
      hash,
      hmacHash,
      rsaHash,
      abapay_deeplink: abapayDeeplink, // Root level key
      error: !isSuccess ? (typeof paywayData.status === 'object' ? paywayData.status.message : (paywayData.description || 'ABA API Error')) : undefined,
      paywayResponse: paywayData
    });

  } catch (error) {
    const errorDetails = error.response ? error.response.data : error.message;
    console.error('ABA PayWay purchase error:', errorDetails);

    // Always return 200 with success: false to Flutter client for unified error handling
    return res.status(200).json({
      success: false,
      error: 'Backend failed to communicate with ABA PayWay Sandbox',
      details: errorDetails
    });
  }
});

/**
 * Endpoint: POST /api/payway/verify
 * Checks transaction payment status on the ABA PayWay Sandbox.
 */
app.post('/api/payway/verify', async (req, res) => {
  try {
    const { tran_id, req_time } = req.body;

    if (!tran_id || !req_time) {
      return res.status(400).json({ success: false, error: 'tran_id and req_time are required' });
    }

    // Concatenate according to standard check-transaction: req_time + merchant_id + tran_id
    const concatString = req_time + MERCHANT_ID + tran_id;
    const hmacHash = generateHmacSignature(concatString);
    const rsaHash = generateRsaSignature(concatString);

    const hash = hmacHash;

    const payload = {
      req_time,
      merchant_id: MERCHANT_ID,
      tran_id,
      hash
    };

    console.log('--- ABA Status Check Payload ---');
    console.log(JSON.stringify(payload, null, 2));

    const response = await axios.post(STATUS_URL, payload, {
      headers: {
        'Content-Type': 'application/json'
      }
    });

    console.log('--- ABA Status Check Response ---');
    console.log(response.data);

    const paywayData = response.data;
    // Map successful communication with the query API: 
    // Status code '00' (Success) OR '11' (Transaction not found, which is a normal query response for newly created transactions in Sandbox)
    const isSuccess = paywayData && paywayData.status && (
      paywayData.status.code === '00' ||
      paywayData.status.code === '0' ||
      paywayData.status.code === 0 ||
      paywayData.status.code === '11' ||
      paywayData.status.code === 11
    );

    // Parse the inner transaction state from PayWay's data object
    let paymentStatusCode = 2; // Default to Pending
    let paymentStatusText = 'PENDING';

    if (isSuccess && paywayData.data) {
      paymentStatusCode = paywayData.data.payment_status_code;
      paymentStatusText = paywayData.data.payment_status ? paywayData.data.payment_status.toUpperCase() : 'PENDING';
    }

    // Map raw status text to simple unified state for Flutter client: 0 = Paid, 1 = Pending, 2 = Failed
    let unifiedStatus = 1; // Pending

    // If the transaction is not found yet in the Sandbox database, keep the check-in loop going as Pending
    if (paywayData.status && (paywayData.status.code === '11' || paywayData.status.code === 11)) {
      unifiedStatus = 1; // Pending
      paymentStatusText = 'PENDING';
    } else if (paymentStatusText === 'PAID' || paymentStatusText === 'SUCCESS' || paymentStatusCode === 0) {
      unifiedStatus = 0; // Paid
    } else if (paymentStatusText === 'PENDING' || paymentStatusCode === 2 || paymentStatusCode === 1) {
      unifiedStatus = 1; // Pending
    } else {
      unifiedStatus = 2; // Failed / Rejected
    }

    return res.status(200).json({
      success: isSuccess,
      tran_id,
      status: unifiedStatus, // 0: Paid, 1: Pending, 2: Failed
      payment_status: paymentStatusText,
      description: paymentStatusText === 'PENDING' ? 'Transaction is Pending Payment' : (paymentStatusText === 'PAID' ? 'Payment Succeeded' : 'Payment Failed/Cancelled'),
      error: !isSuccess ? 'Invalid status check response' : undefined,
      paywayResponse: paywayData
    });

  } catch (error) {
    const errorDetails = error.response ? error.response.data : error.message;
    console.error('ABA Status check error:', errorDetails);
    return res.status(200).json({
      success: false,
      error: 'Failed to verify transaction status',
      details: errorDetails
    });
  }
});

/**
 * Endpoint: POST /api/payway/check-payment
 * Checks transaction payment status on the ABA PayWay Sandbox using unified check conventions.
 */
app.post('/api/payway/check-payment', async (req, res) => {
  try {
    const { tran_id } = req.body;
    let req_time = req.body.req_time;

    if (!tran_id) {
      return res.status(400).json({ success: false, error: 'tran_id is required' });
    }

    // Fallback req_time generation to current timestamp if not supplied
    if (!req_time) {
      const now = new Date();
      req_time = now.getFullYear().toString() +
        (now.getMonth() + 1).toString().padStart(2, '0') +
        now.getDate().toString().padStart(2, '0') +
        now.getHours().toString().padStart(2, '0') +
        now.getMinutes().toString().padStart(2, '0') +
        now.getSeconds().toString().padStart(2, '0');
    }

    // Concatenate according to standard check-transaction: req_time + merchant_id + tran_id
    const concatString = req_time + MERCHANT_ID + tran_id;
    const hmacHash = generateHmacSignature(concatString);
    const hash = hmacHash;

    const payload = {
      req_time,
      merchant_id: MERCHANT_ID,
      tran_id,
      hash
    };

    console.log('--- ABA check-payment Payload ---');
    console.log(JSON.stringify(payload, null, 2));

    const response = await axios.post(STATUS_URL, payload, {
      headers: {
        'Content-Type': 'application/json'
      }
    });

    console.log('--- ABA check-payment Response ---');
    console.log(response.data);

    const paywayData = response.data;

    // Map successful communication with the query API: 
    // Status code '00' (Success) OR '11' (Transaction not found)
    const isSuccess = paywayData && paywayData.status && (
      paywayData.status.code === '00' ||
      paywayData.status.code === '0' ||
      paywayData.status.code === 0 ||
      paywayData.status.code === '11' ||
      paywayData.status.code === 11
    );

    // Parse the inner transaction state from PayWay's data object
    let paymentStatusCode = 2; // Default to Pending
    let paymentStatusText = 'PENDING';
    let totalAmount = undefined;

    if (isSuccess && paywayData.data) {
      paymentStatusCode = paywayData.data.payment_status_code;
      paymentStatusText = paywayData.data.payment_status ? paywayData.data.payment_status.toUpperCase() : 'PENDING';
      totalAmount = paywayData.data.total_amount;
    }

    // Map raw status text to simple unified state for Flutter client: 0 = Paid, 1 = Pending, 2 = Failed
    let unifiedStatus = 1; // Pending

    // If the transaction is not found yet in the Sandbox database, keep the check-in loop going as Pending
    if (paywayData.status && (paywayData.status.code === '11' || paywayData.status.code === 11)) {
      unifiedStatus = 1; // Pending
      paymentStatusText = 'PENDING';
    } else if (paymentStatusText === 'PAID' || paymentStatusText === 'SUCCESS' || paymentStatusCode === 0) {
      unifiedStatus = 0; // Paid
    } else if (paymentStatusText === 'PENDING' || paymentStatusCode === 2 || paymentStatusCode === 1) {
      unifiedStatus = 1; // Pending
    } else {
      unifiedStatus = 2; // Failed / Rejected
    }

    return res.status(200).json({
      success: isSuccess,
      tran_id,
      status: unifiedStatus, // 0: Paid, 1: Pending, 2: Failed
      amount: totalAmount,
      message: paymentStatusText === 'PENDING' ? 'Transaction is Pending Payment' : (paymentStatusText === 'PAID' ? 'Payment Succeeded' : 'Payment Failed/Cancelled'),
      paywayResponse: paywayData
    });

  } catch (error) {
    const errorDetails = error.response ? error.response.data : error.message;
    console.error('ABA check-payment route error:', errorDetails);
    return res.status(200).json({
      success: false,
      error: 'Failed to verify transaction status',
      details: errorDetails
    });
  }
});

// Start Express server
app.listen(PORT, () => {
  console.log(`ABA PayWay backend listening at http://localhost:${PORT}`);
});
