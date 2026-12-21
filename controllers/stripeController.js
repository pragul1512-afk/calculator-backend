const Stripe = require("stripe");
const pool = require("../config/database");

const stripe = new Stripe(process.env.STRIPE_SECRET_KEY);

async function createCheckoutSession(req, res) {
  try {
    // User ID comes from JWT authentication middleware.
    const userId = req.user.id;

    // Get the logged-in user's details from PostgreSQL.
    const userResult = await pool.query(
      `SELECT id, email, username
       FROM users
       WHERE id = $1`,
      [userId]
    );

    if (userResult.rows.length === 0) {
      return res.status(404).json({
        error: "User not found",
      });
    }

    const user = userResult.rows[0];

    // Flutter sends:
    //
    // Web:
    // X-Client-Platform: web
    //
    // Android:
    // X-Client-Platform: android
    //
    const clientPlatform = (
      req.headers["x-client-platform"] || "web"
    ).toLowerCase();

    let successUrl;
    let cancelUrl;

    // ---------------------------------------------------------
    // ANDROID APK
    // ---------------------------------------------------------
    if (clientPlatform === "android") {
      // After Stripe Checkout, Android will reopen the APK
      // using the custom URL scheme registered in AndroidManifest.xml.
      successUrl = "mvc-calculator://payment-success";

      cancelUrl = "mvc-calculator://payment-cancel";
    }

    // ---------------------------------------------------------
    // WEB
    // ---------------------------------------------------------
    else {
      // Web remains inside the Flutter Web application.
      successUrl =
        "https://calculator-backend-mhmd.onrender.com/#/payment-success";

      cancelUrl =
        "https://calculator-backend-mhmd.onrender.com/#/payment-cancel";
    }

    console.log("Creating Stripe checkout session...");
    console.log("User ID:", user.id);
    console.log("Client platform:", clientPlatform);
    console.log("Success URL:", successUrl);
    console.log("Cancel URL:", cancelUrl);
    console.log(
      "Stripe Price ID:",
      process.env.STRIPE_BASIC_PRICE_ID
    );

    // Create Stripe Checkout session.
    const session = await stripe.checkout.sessions.create({
      mode: "subscription",

      customer_email: user.email,

      line_items: [
        {
          price: process.env.STRIPE_BASIC_PRICE_ID,
          quantity: 1,
        },
      ],

      success_url: successUrl,
      cancel_url: cancelUrl,

      metadata: {
        userId: String(user.id),
        plan: "basic",
      },

      subscription_data: {
        metadata: {
          userId: String(user.id),
          plan: "basic",
        },
      },
    });

    console.log(
      "Stripe checkout session created:",
      session.id
    );

    // Send Checkout URL back to Flutter.
    return res.status(200).json({
      url: session.url,
    });
  } catch (error) {
    console.error("STRIPE CHECKOUT ERROR:", error);

    return res.status(500).json({
      error: "Failed to create Stripe checkout session",
    });
  }
}

module.exports = {
  createCheckoutSession,
};