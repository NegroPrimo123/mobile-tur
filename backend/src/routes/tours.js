const express = require('express');
const router = express.Router();
const tourController = require('../controllers/tours');
const { validateTour, validateTourUpdate } = require('../middlewares/validation');
const { authenticateToken } = require('../middlewares/auth');

// Публичные маршруты (без аутентификации)
router.get('/', tourController.getAllTours);
router.get('/search', tourController.searchTours);
router.get('/:id', tourController.getTour);

// Защищённые маршруты (требуют JWT)
router.post('/', authenticateToken, validateTour, tourController.createTour);
router.put('/:id', authenticateToken, validateTourUpdate, tourController.updateTour);
router.delete('/:id', authenticateToken, tourController.deleteTour);

module.exports = router;