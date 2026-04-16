const express = require('express');
const router = express.Router();
const reviewController = require('../controllers/reviews');
const { validateReview } = require('../middlewares/validation');
const { authenticateToken } = require('../middlewares/auth');

// Публичные маршруты
router.get('/tour/:tourId', reviewController.getTourReviews);

// Защищённые маршруты
router.post('/', authenticateToken, validateReview, reviewController.createReview);
router.get('/client/:clientId', authenticateToken, reviewController.getClientReviews);
router.delete('/:id', authenticateToken, reviewController.deleteReview);

module.exports = router;