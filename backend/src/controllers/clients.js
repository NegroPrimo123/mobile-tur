const Client = require('../models/Client');
const jwt = require('jsonwebtoken');

exports.register = async (req, res) => {
  try {
    const client = await Client.create(req.body);
    const token = jwt.sign(
      { id: client.id, email: client.email },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );
    res.status(201).json({
      success: true,
      token,
      data: client
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      error: error.message
    });
  }
};

exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;
    const client = await Client.findByEmail(email);
    if (!client) {
      return res.status(401).json({
        success: false,
        error: 'Неверный email или пароль'
      });
    }
    const isValidPassword = await Client.verifyPassword(email, password);
    if (!isValidPassword) {
      return res.status(401).json({
        success: false,
        error: 'Неверный email или пароль'
      });
    }
    const token = jwt.sign(
      { id: client.id, email: client.email },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );
    res.status(200).json({
      success: true,
      token,
      data: {
        id: client.id,
        first_name: client.first_name,
        last_name: client.last_name,
        email: client.email,
        phone: client.phone
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.getProfile = async (req, res) => {
  try {
    // Проверяем, что запрашиваемый профиль принадлежит авторизованному пользователю
    if (parseInt(req.params.id) !== req.user.id) {
      return res.status(403).json({
        success: false,
        error: 'Доступ запрещён: вы не можете просматривать чужой профиль'
      });
    }
    const client = await Client.findById(req.params.id);
    if (!client) {
      return res.status(404).json({
        success: false,
        error: 'Клиент не найден'
      });
    }
    res.status(200).json({
      success: true,
      data: client
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.updateProfile = async (req, res) => {
  try {
    // Проверяем, что обновляется свой профиль
    if (parseInt(req.params.id) !== req.user.id) {
      return res.status(403).json({
        success: false,
        error: 'Доступ запрещён: вы не можете изменять чужой профиль'
      });
    }
    // Если передан пароль, его нужно захешировать – это делает модель Client.update, но учтите, что модель должна уметь хешировать.
    // В текущей модели Client.update просто обновляет переданные поля, не хешируя пароль. Это нужно исправить.
    // Для простоты добавим хеширование здесь, если пароль передан.
    let updateData = { ...req.body };
    if (updateData.password) {
      const bcrypt = require('bcryptjs');
      updateData.password_hash = await bcrypt.hash(updateData.password, 10);
      delete updateData.password;
    }
    const client = await Client.update(req.params.id, updateData);
    if (!client) {
      return res.status(404).json({
        success: false,
        error: 'Клиент не найден'
      });
    }
    res.status(200).json({
      success: true,
      data: client
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      error: error.message
    });
  }
};