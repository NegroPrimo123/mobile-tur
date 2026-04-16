const Review = require('../models/Review');
const Booking = require('../models/Booking');

exports.createReview = async (req, res) => {
  try {
    // Проверяем, что client_id в запросе совпадает с авторизованным пользователем
    if (parseInt(req.body.client_id) !== req.user.id) {
      return res.status(403).json({
        success: false,
        error: 'Вы можете оставлять отзывы только от своего имени'
      });
    }
    const bookings = await Booking.findByClientId(req.body.client_id);
    const hasBooking = bookings.some(booking => 
      booking.tour_id === req.body.tour_id && booking.status !== 'cancelled'
    );
    if (!hasBooking) {
      return res.status(403).json({
        success: false,
        error: 'Вы можете оставить отзыв только на забронированный тур'
      });
    }
    const review = await Review.create(req.body);
    res.status(201).json({
      success: true,
      data: review
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      error: error.message
    });
  }
};

exports.getTourReviews = async (req, res) => {
  try {
    const reviews = await Review.findByTourId(req.params.tourId);
    const stats = await Review.getTourAverageRating(req.params.tourId);
    res.status(200).json({
      success: true,
      data: {
        reviews,
        statistics: stats
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.getClientReviews = async (req, res) => {
  try {
    // Проверяем, что запрашиваются отзывы текущего пользователя
    if (parseInt(req.params.clientId) !== req.user.id) {
      return res.status(403).json({
        success: false,
        error: 'Доступ запрещён: вы можете просматривать только свои отзывы'
      });
    }
    const reviews = await Review.findByClientId(req.params.clientId);
    res.status(200).json({
      success: true,
      count: reviews.length,
      data: reviews
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.deleteReview = async (req, res) => {
  try {
    // Сначала получим отзыв, чтобы проверить владельца
    const reviewToDelete = await Review.findById(req.params.id); // нужно добавить метод findById в модель Review
    if (!reviewToDelete) {
      return res.status(404).json({
        success: false,
        error: 'Отзыв не найден'
      });
    }
    if (reviewToDelete.client_id !== req.user.id) {
      return res.status(403).json({
        success: false,
        error: 'Доступ запрещён: вы можете удалять только свои отзывы'
      });
    }
    const review = await Review.delete(req.params.id);
    res.status(200).json({
      success: true,
      data: {}
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};