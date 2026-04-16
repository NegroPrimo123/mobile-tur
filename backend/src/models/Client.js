const pool = require('../config/database');
const bcrypt = require('bcryptjs');

class Client {
  static async create(clientData) {
    const { first_name, last_name, email, phone, password } = clientData;
    
    // Хеширование пароля
    const hashedPassword = await bcrypt.hash(password, 10);
    
    const query = `
      INSERT INTO clients (first_name, last_name, email, phone, password_hash)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING id, first_name, last_name, email, phone, created_at;
    `;
    
    const values = [first_name, last_name, email, phone, hashedPassword];
    const result = await pool.query(query, values);
    return result.rows[0];
  }

  static async findByEmail(email) {
    const query = 'SELECT * FROM clients WHERE email = $1;';
    const result = await pool.query(query, [email]);
    return result.rows[0];
  }

  static async findById(id) {
    const query = `
      SELECT id, first_name, last_name, email, phone, created_at 
      FROM clients WHERE id = $1;
    `;
    const result = await pool.query(query, [id]);
    return result.rows[0];
  }

  static async update(id, clientData) {
    const fields = Object.keys(clientData);
    const values = Object.values(clientData);
    
    const setClause = fields.map((field, index) => `${field} = $${index + 2}`).join(', ');
    
    const query = `
      UPDATE clients 
      SET ${setClause}, updated_at = CURRENT_TIMESTAMP
      WHERE id = $1
      RETURNING id, first_name, last_name, email, phone, updated_at;
    `;
    
    const result = await pool.query(query, [id, ...values]);
    return result.rows[0];
  }

  static async verifyPassword(email, password) {
    const client = await this.findByEmail(email);
    if (!client) return false;
    
    return await bcrypt.compare(password, client.password_hash);
  }
}

module.exports = Client;