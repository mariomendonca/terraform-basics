const jwt = require("jsonwebtoken");

exports.handler = async (event) => {
  const body = typeof event.body === "string" ? JSON.parse(event.body) : (event.body || {});
  const payload = body.payload ?? { sub: body.sub ?? "anonymous" };
  const expiresIn = body.expiresIn ?? "5m";

  const token = jwt.sign(payload, process.env.JWT_SECRET, {
    expiresIn,
    algorithm: "HS256",
  });

  return {
    statusCode: 200,
    body: JSON.stringify({ token }),
  };
};
