const jwt = require('jsonwebtoken');

/**
 * Middleware для проверки JWT токена
 * @swagger
 * components:
 *   securitySchemes:
 *     BearerAuth:
 *       type: http
 *       scheme: bearer
 *       bearerFormat: JWT
 */
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({
      success: false,
      error: 'Токен доступа не предоставлен'
    });
  }

  jwt.verify(token, process.env.JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({
        success: false,
        error: 'Недействительный токен'
      });
    }
    
    req.user = user;
    next();
  });
};

/**
 * Middleware для проверки прав доступа
 * @param {string} role - Роль пользователя
 */
const authorize = (role) => {
  return (req, res, next) => {
    // Здесь можно добавить логику проверки ролей
    // Например, если у вас есть роли 'admin', 'client'
    if (req.user.role !== role) {
      return res.status(403).json({
        success: false,
        error: 'Недостаточно прав'
      });
    }
    next();
  };
};

module.exports = {
  authenticateToken,
  authorize
};