const pool = require('../config/database');

class Review {
  static async create(reviewData) {
    const { client_id, tour_id, rating, comment } = reviewData;
    
    const query = `
      INSERT INTO reviews (client_id, tour_id, rating, comment)
      VALUES ($1, $2, $3, $4)
      RETURNING *;
    `;
    
    const values = [client_id, tour_id, rating, comment];
    const result = await pool.query(query, values);
    return result.rows[0];
  }

  static async findByTourId(tourId) {
    const query = `
      SELECT r.*, 
             c.first_name as client_first_name,
             c.last_name as client_last_name
      FROM reviews r
      JOIN clients c ON r.client_id = c.id
      WHERE r.tour_id = $1
      ORDER BY r.created_at DESC;
    `;
    const result = await pool.query(query, [tourId]);
    return result.rows;
  }

  static async getTourAverageRating(tourId) {
    const query = `
      SELECT 
        AVG(rating) as average_rating,
        COUNT(*) as total_reviews
      FROM reviews 
      WHERE tour_id = $1;
    `;
    const result = await pool.query(query, [tourId]);
    return result.rows[0];
  }

  static async findByClientId(clientId) {
    const query = `
      SELECT r.*, 
             t.name as tour_name,
             t.destination as tour_destination
      FROM reviews r
      JOIN tours t ON r.tour_id = t.id
      WHERE r.client_id = $1
      ORDER BY r.created_at DESC;
    `;
    const result = await pool.query(query, [clientId]);
    return result.rows;
  }

  static async delete(id) {
    const query = 'DELETE FROM reviews WHERE id = $1 RETURNING *;';
    const result = await pool.query(query, [id]);
    return result.rows[0];
  }
  
  static async findById(id) {
  const query = 'SELECT * FROM reviews WHERE id = $1;';
  const result = await pool.query(query, [id]);
  return result.rows[0];
}
}


module.exports = Review;