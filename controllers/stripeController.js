const Stripe = require("stripe");
const pool = require("../config/database");

const stripe = new Stripe(process.env.STRIPE_SECRET_KEY);

async function createCheckoutSession(req, res) {
  try {
    const userId = req.user.id;
    const requestedPlan =
      String(req.body?.plan || "basic").toLowerCase().trim();

    if (requestedPlan !== "basic" && requestedPlan !== "pro") {
      return res.status(400).json({
        error: "Invalid subscription plan. Choose basic or pro.",
      });
    }

    const userResult = await pool.query(
      `SELECT id, email, username, plan, subscription_status
       FROM users
       WHERE id = $1`,
      [userId]
    );

    if (userResult.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    const user = userResult.rows[0];

    if (user.subscription_status === "active" && user.plan === requestedPlan) {
      return res.status(400).json({
        error: `You are already subscribed to the ${requestedPlan} plan.`,
      });
    }

    const priceId =
      requestedPlan === "pro"
        ? process.env.STRIPE_PRO_PRICE_ID
        : process.env.STRIPE_BASIC_PRICE_ID;

    if (!priceId) {
      return res.status(500).json({
        error: `STRIPE_${requestedPlan.toUpperCase()}_PRICE_ID is not configured on the server.`,
      });
    }

    const clientPlatform = (
      req.headers["x-client-platform"] || "web"
    ).toLowerCase();

    const successUrl =
      clientPlatform === "android"
        ? "mvc-calculator://payment-success"
        : "https://calculator-backend-mhmd.onrender.com/#/payment-success";

    const cancelUrl =
      clientPlatform === "android"
        ? "mvc-calculator://payment-cancel"
        : "https://calculator-backend-mhmd.onrender.com/#/payment-cancel";

    if (!process.env.STRIPE_BASIC_PRICE_ID) {
      return res.status(500).json({
        error: "STRIPE_BASIC_PRICE_ID is not configured on the server.",
      });
    }

    const session = await stripe.checkout.sessions.create({
      mode: "subscription",
      customer_email: user.email,
      line_items: [
        {
          price: priceId,
          quantity: 1,
        },
      ],
      success_url: successUrl,
      cancel_url: cancelUrl,
      metadata: {
        userId: String(user.id),
        plan: requestedPlan,
      },
      subscription_data: {
        metadata: {
          userId: String(user.id),
          plan: requestedPlan,
        },
      },
    });

    console.log("Stripe checkout session created:", session.id);

    return res.status(200).json({
      url: session.url,
    });
  } catch (error) {
    console.error("STRIPE CHECKOUT ERROR:", error);
    return res.status(500).json({
      error: error.message || "Failed to create Stripe checkout session",
    });
  }
}

async function stripeWebhook(req, res) {
  let event;

  try {
    const signature = req.headers["stripe-signature"];

    event = stripe.webhooks.constructEvent(
      req.body,
      signature,
      process.env.STRIPE_WEBHOOK_SECRET
    );
  } catch (error) {
    console.error("STRIPE WEBHOOK SIGNATURE ERROR:", error.message);
    return res.status(400).send(`Webhook Error: ${error.message}`);
  }

  try {
    if (event.type === "checkout.session.completed") {
      const session = event.data.object;
      const userId = session.metadata?.userId;
      const plan = session.metadata?.plan || "basic";

      if (userId) {
        await pool.query(
          `UPDATE users
           SET plan = $1,
               stripe_customer_id = $2,
               stripe_subscription_id = $3,
               subscription_status = 'active'
           WHERE id = $4`,
          [plan, session.customer || null, session.subscription || null, userId]
        );

        console.log(`User ${userId} subscribed to ${plan}`);
      }
    }

    if (
      event.type === "customer.subscription.created" ||
      event.type === "customer.subscription.updated"
    ) {
      const subscription = event.data.object;
      const userId = subscription.metadata?.userId;
      const plan = subscription.metadata?.plan || "basic";

      if (userId) {
        await pool.query(
          `UPDATE users
           SET plan = $1,
               stripe_customer_id = $2,
               stripe_subscription_id = $3,
               subscription_status = $4
           WHERE id = $5`,
          [
            plan,
            subscription.customer || null,
            subscription.id,
            subscription.status,
            userId,
          ]
        );
      }
    }

    if (event.type === "customer.subscription.deleted") {
      const subscription = event.data.object;
      const userId = subscription.metadata?.userId;

      if (userId) {
        await pool.query(
          `UPDATE users
           SET plan = 'free',
               subscription_status = 'cancelled',
               stripe_subscription_id = NULL
           WHERE id = $1`,
          [userId]
        );
      }
    }

    return res.json({ received: true });
  } catch (error) {
    console.error("STRIPE WEBHOOK DATABASE ERROR:", error);
    return res.status(500).json({
      error: "Webhook database processing failed",
    });
  }
}

async function getSubscription(req, res) {
  try {
    const result = await pool.query(
      `SELECT plan, subscription_status, stripe_subscription_id
       FROM users
       WHERE id = $1`,
      [req.user.id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    const user = result.rows[0];

    return res.json({
      plan: user.plan || "free",
      status: user.subscription_status || "inactive",
      active: user.subscription_status === "active",
      subscriptionId: user.stripe_subscription_id || null,
    });
  } catch (error) {
    console.error("GET SUBSCRIPTION ERROR:", error);
    return res.status(500).json({
      error: "Failed to get subscription",
    });
  }
}

module.exports = {
  createCheckoutSession,
  stripeWebhook,
  getSubscription,
};
