const jwt = require("jsonwebtoken");

exports.handler = async (event) => {
  const body = typeof event.body === "string" ? JSON.parse(event.body) : (event.body || {});
  const headerAuth = (event.headers?.Authorization || event.headers?.authorization || "");
  const token = body.token || headerAuth.replace(/^Bearer\s+/i, "");

  if (!token) {
    return { statusCode: 400, body: JSON.stringify({ valid: false, error: "token ausente" }) };
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET, { algorithms: ["HS256"] });
    return { statusCode: 200, body: JSON.stringify({ valid: true, decoded }) };
  } catch (e) {
    return { statusCode: 401, body: JSON.stringify({ valid: false, error: e.message }) };
  }
};
