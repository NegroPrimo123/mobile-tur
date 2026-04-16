const Booking = require('../models/Booking');
const Tour = require('../models/Tour');
const pool = require('../config/database');

exports.createBooking = async (req, res) => {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    // Проверка, что client_id из тела запроса соответствует авторизованному пользователю
    if (parseInt(req.body.client_id) !== req.user.id) {
      await client.query('ROLLBACK');
      return res.status(403).json({
        success: false,
        error: 'Вы можете создавать бронирования только для себя'
      });
    }
    const tour = await Tour.findById(req.body.tour_id);
    if (!tour) {
      await client.query('ROLLBACK');
      return res.status(404).json({
        success: false,
        error: 'Тур не найден'
      });
    }
    if (tour.available_slots < req.body.number_of_people) {
      await client.query('ROLLBACK');
      return res.status(400).json({
        success: false,
        error: 'Недостаточно мест'
      });
    }
    const total_price = tour.price * req.body.number_of_people;
    const bookingData = {
      ...req.body,
      total_price,
      status: 'confirmed'
    };
    // Создаём бронирование через модель, но передаём клиент БД для участия в транзакции
    // Модель Booking.create должна быть адаптирована для принятия клиента. Сделаем временное решение:
    // перепишем вызов, чтобы использовать тот же клиент.
    // Для этого добавим в модель метод с параметром client, либо выполним запрос напрямую.
    // Я покажу вариант прямого выполнения запроса внутри транзакции.
    const insertBookingQuery = `
      INSERT INTO bookings (client_id, tour_id, booking_date, number_of_people, total_price, status)
      VALUES ($1, $2, NOW(), $3, $4, $5)
      RETURNING *;
    `;
    const bookingResult = await client.query(insertBookingQuery, [
      req.body.client_id, req.body.tour_id, req.body.number_of_people, total_price, 'confirmed'
    ]);
    const booking = bookingResult.rows[0];
    // Обновление мест
    const updateSlotsQuery = `
      UPDATE tours 
      SET available_slots = available_slots - $1, updated_at = NOW()
      WHERE id = $2 AND available_slots >= $1
      RETURNING *;
    `;
    const updateResult = await client.query(updateSlotsQuery, [req.body.number_of_people, req.body.tour_id]);
    if (!updateResult.rows[0]) {
      await client.query('ROLLBACK');
      return res.status(400).json({
        success: false,
        error: 'Не удалось обновить места (возможно, гонка запросов)'
      });
    }
    await client.query('COMMIT');
    res.status(201).json({
      success: true,
      data: booking
    });
  } catch (error) {
    await client.query('ROLLBACK');
    res.status(400).json({
      success: false,
      error: error.message
    });
  } finally {
    client.release();
  }
};

exports.getBooking = async (req, res) => {
  try {
    const booking = await Booking.findById(req.params.id);
    if (!booking) {
      return res.status(404).json({
        success: false,
        error: 'Бронирование не найдено'
      });
    }
    // Проверка прав: только владелец бронирования или администратор (пока только владелец)
    if (booking.client_id !== req.user.id) {
      return res.status(403).json({
        success: false,
        error: 'Доступ запрещён: вы не можете просматривать чужие бронирования'
      });
    }
    res.status(200).json({
      success: true,
      data: booking
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.getClientBookings = async (req, res) => {
  try {
    // Проверяем, что запрашиваются бронирования текущего пользователя
    if (parseInt(req.params.clientId) !== req.user.id) {
      return res.status(403).json({
        success: false,
        error: 'Доступ запрещён: вы можете просматривать только свои бронирования'
      });
    }
    const bookings = await Booking.findByClientId(req.params.clientId);
    res.status(200).json({
      success: true,
      count: bookings.length,
      data: bookings
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.cancelBooking = async (req, res) => {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const booking = await Booking.findById(req.params.id);
    if (!booking) {
      await client.query('ROLLBACK');
      return res.status(404).json({
        success: false,
        error: 'Бронирование не найдено'
      });
    }
    // Проверка прав
    if (booking.client_id !== req.user.id) {
      await client.query('ROLLBACK');
      return res.status(403).json({
        success: false,
        error: 'Доступ запрещён: вы можете отменить только свои бронирования'
      });
    }
    if (booking.status === 'cancelled') {
      await client.query('ROLLBACK');
      return res.status(400).json({
        success: false,
        error: 'Бронирование уже отменено'
      });
    }
    // Возврат мест (атомарно)
    const updateSlotsQuery = `
      UPDATE tours 
      SET available_slots = available_slots + $1, updated_at = NOW()
      WHERE id = $2
      RETURNING *;
    `;
    await client.query(updateSlotsQuery, [booking.number_of_people, booking.tour_id]);
    // Обновление статуса бронирования
    const updateBookingQuery = `
      UPDATE bookings 
      SET status = 'cancelled', updated_at = NOW()
      WHERE id = $1
      RETURNING *;
    `;
    const cancelledResult = await client.query(updateBookingQuery, [req.params.id]);
    await client.query('COMMIT');
    res.status(200).json({
      success: true,
      data: cancelledResult.rows[0]
    });
  } catch (error) {
    await client.query('ROLLBACK');
    res.status(500).json({
      success: false,
      error: error.message
    });
  } finally {
    client.release();
  }
};

exports.getStatistics = async (req, res) => {
  try {
    // Статистика доступна только администраторам, но для простоты сделаем доступной авторизованным
    // (можно позже добавить роль)
    const statistics = await Booking.getStatistics();
    res.status(200).json({
      success: true,
      data: statistics
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};