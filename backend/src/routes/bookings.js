const express = require('express');
const router = express.Router();
const bookingController = require('../controllers/bookings');
const { validateBooking } = require('../middlewares/validation');
const { authenticateToken } = require('../middlewares/auth');


router.put('/:id/cancel', authenticateToken, bookingController.cancelBooking);
router.get('/statistics', authenticateToken, bookingController.getStatistics);
router.get('/client/:clientId', authenticateToken, bookingController.getClientBookings);

router.post('/', authenticateToken, validateBooking, bookingController.createBooking);
router.get('/:id', authenticateToken, bookingController.getBooking);

module.exports = router;