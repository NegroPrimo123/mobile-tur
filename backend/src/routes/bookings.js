const express = require('express');
const router = express.Router();
const bookingController = require('../controllers/bookings');
const { validateBooking } = require('../middlewares/validation');
const { authenticateToken } = require('../middlewares/auth');

// Все маршруты бронирований требуют аутентификации
router.post('/', authenticateToken, validateBooking, bookingController.createBooking);
router.get('/statistics', authenticateToken, bookingController.getStatistics);
router.get('/:id', authenticateToken, bookingController.getBooking);
router.get('/client/:clientId', authenticateToken, bookingController.getClientBookings);
router.put('/:id/cancel', authenticateToken, bookingController.cancelBooking);

module.exports = router;