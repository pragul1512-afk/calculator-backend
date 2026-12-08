function requireAdmin(req, res, next) {
  // Check whether the user is logged in
  if (!req.user) {
    return res.status(401).json({
      error: "Authentication required",
    });
  }

  // Check whether the logged-in user's role is admin
  if (req.user.role !== "admin") {
    return res.status(403).json({
      error: "Admin access required",
    });
  }

  // User is an admin, so continue to the next middleware/controller
  next();
}

module.exports = requireAdmin;
