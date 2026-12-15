const Stripe = require("stripe");
const pool = require("../config/database");

const stripe = new Stripe(process.env.STRIPE_SECRET_KEY);

// Create Stripe Checkout Session
async function createCheckoutSession(req, res) {
  try {
    const userId = req.user.id;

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

    const session = await stripe.checkout.sessions.create({
      mode: "subscription",

      customer_email: user.email,

      line_items: [
        {
          price: process.env.STRIPE_BASIC_PRICE_ID,
          quantity: 1,
        },
      ],

      success_url:
        "https://calculator-app-iu9i.onrender.com/payment-success",

      cancel_url:
        "https://calculator-app-iu9i.onrender.com/payment-cancel",

      metadata: {
        userId: String(user.id),
        plan: "basic",
      },
    });

    res.json({
      url: session.url,
    });
  } catch (error) {
    console.error("STRIPE CHECKOUT ERROR:", error);

    res.status(500).json({
      error: "Failed to create Stripe checkout session",
    });
  }
}

module.exports = {
  createCheckoutSession,
};