const pool = require('../config/database');

class Booking {
  static async create(bookingData) {
    const { client_id, tour_id, booking_date, number_of_people, total_price, status } = bookingData;
    
    const query = `
      INSERT INTO bookings (client_id, tour_id, booking_date, number_of_people, total_price, status)
      VALUES ($1, $2, $3, $4, $5, $6)
      RETURNING *;
    `;
    
    const values = [client_id, tour_id, booking_date, number_of_people, total_price, status];
    const result = await pool.query(query, values);
    return result.rows[0];
  }

  static async findById(id) {
    const query = `
      SELECT b.*, 
             c.first_name as client_first_name, 
             c.last_name as client_last_name,
             c.email as client_email,
             t.name as tour_name,
             t.destination as tour_destination
      FROM bookings b
      JOIN clients c ON b.client_id = c.id
      JOIN tours t ON b.tour_id = t.id
      WHERE b.id = $1;
    `;
    const result = await pool.query(query, [id]);
    return result.rows[0];
  }

  static async findByClientId(clientId) {
    const query = `
      SELECT b.*, 
             t.name as tour_name,
             t.destination as tour_destination,
             t.start_date as tour_start_date,
             t.end_date as tour_end_date
      FROM bookings b
      JOIN tours t ON b.tour_id = t.id
      WHERE b.client_id = $1
      ORDER BY b.booking_date DESC;
    `;
    const result = await pool.query(query, [clientId]);
    return result.rows;
  }

  static async updateStatus(id, status) {
    const query = `
      UPDATE bookings 
      SET status = $2, updated_at = CURRENT_TIMESTAMP
      WHERE id = $1
      RETURNING *;
    `;
    const result = await pool.query(query, [id, status]);
    return result.rows[0];
  }

  static async getStatistics() {
    const query = `
      SELECT 
        COUNT(*) as total_bookings,
        SUM(total_price) as total_revenue,
        AVG(total_price) as average_booking_value,
        COUNT(DISTINCT client_id) as unique_clients
      FROM bookings
      WHERE status != 'cancelled';
    `;
    const result = await pool.query(query);
    return result.rows[0];
  }
}

module.exports = Booking;