const pool = require('../config/database');

class Tour {
  static async create(tourData) {
    const { name, description, destination, duration_days, price, start_date, end_date, max_capacity, available_slots } = tourData;
    const query = `
      INSERT INTO tours (name, description, destination, duration_days, price, start_date, end_date, max_capacity, available_slots)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
      RETURNING *;
    `;
    const values = [name, description, destination, duration_days, price, start_date, end_date, max_capacity, available_slots];
    const result = await pool.query(query, values);
    return result.rows[0];
  }

  static async findAll() {
    const query = 'SELECT * FROM tours ORDER BY created_at DESC;';
    const result = await pool.query(query);
    return result.rows;
  }

  static async findById(id) {
    const query = 'SELECT * FROM tours WHERE id = $1;';
    const result = await pool.query(query, [id]);
    return result.rows[0];
  }

  static async update(id, tourData) {
    const fields = Object.keys(tourData);
    const values = Object.values(tourData);
    
    const setClause = fields.map((field, index) => `${field} = $${index + 2}`).join(', ');
    
    const query = `
      UPDATE tours 
      SET ${setClause}, updated_at = CURRENT_TIMESTAMP
      WHERE id = $1
      RETURNING *;
    `;
    
    const result = await pool.query(query, [id, ...values]);
    return result.rows[0];
  }

  static async delete(id) {
    const query = 'DELETE FROM tours WHERE id = $1 RETURNING *;';
    const result = await pool.query(query, [id]);
    return result.rows[0];
  }

  static async updateAvailableSlots(id, change) {
    const query = `
      UPDATE tours 
      SET available_slots = available_slots + $2, 
          updated_at = CURRENT_TIMESTAMP
      WHERE id = $1
      RETURNING *;
    `;
    const result = await pool.query(query, [id, change]);
    return result.rows[0];
  }

  static async search(searchParams) {
    const { destination, min_price, max_price, start_date, end_date } = searchParams;
    let query = 'SELECT * FROM tours WHERE 1=1';
    const values = [];
    let paramCount = 1;

    if (destination) {
      query += ` AND destination ILIKE $${paramCount}`;
      values.push(`%${destination}%`);
      paramCount++;
    }

    if (min_price) {
      query += ` AND price >= $${paramCount}`;
      values.push(min_price);
      paramCount++;
    }

    if (max_price) {
      query += ` AND price <= $${paramCount}`;
      values.push(max_price);
      paramCount++;
    }

    if (start_date) {
      query += ` AND start_date >= $${paramCount}`;
      values.push(start_date);
      paramCount++;
    }

    if (end_date) {
      query += ` AND end_date <= $${paramCount}`;
      values.push(end_date);
      paramCount++;
    }

    query += ' ORDER BY created_at DESC;';
    const result = await pool.query(query, values);
    return result.rows;
  }
}

module.exports = Tour;