const express = require('express');
const router = express.Router();
const clientController = require('../controllers/clients');
const { validateClient, validateLogin, validateClientUpdate } = require('../middlewares/validation');
const { authenticateToken } = require('../middlewares/auth');

// Публичные маршруты
router.post('/register', validateClient, clientController.register);
router.post('/login', validateLogin, clientController.login);

// Защищённые маршруты (только для авторизованных, проверка прав в контроллере)
router.get('/:id', authenticateToken, clientController.getProfile);
router.put('/:id', authenticateToken, validateClientUpdate, clientController.updateProfile);

module.exports = router;