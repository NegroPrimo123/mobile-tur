const { body } = require('express-validator');

// Валидация для создания тура (все поля обязательны)
exports.validateTour = [
  body('name').notEmpty().withMessage('Название тура обязательно'),
  body('description').notEmpty().withMessage('Описание обязательно'),
  body('destination').notEmpty().withMessage('Направление обязательно'),
  body('duration_days').isInt({ min: 1 }).withMessage('Длительность должна быть положительным числом'),
  body('price').isFloat({ min: 0 }).withMessage('Цена должна быть положительным числом'),
  body('max_capacity').isInt({ min: 1 }).withMessage('Вместимость должна быть положительным числом'),
  body('available_slots').isInt({ min: 0 }).withMessage('Доступные места должны быть неотрицательным числом')
];

// Валидация для частичного обновления тура (поля опциональны)
exports.validateTourUpdate = [
  body('name').optional().notEmpty().withMessage('Название тура не может быть пустым'),
  body('description').optional().notEmpty().withMessage('Описание не может быть пустым'),
  body('destination').optional().notEmpty().withMessage('Направление не может быть пустым'),
  body('duration_days').optional().isInt({ min: 1 }).withMessage('Длительность должна быть положительным числом'),
  body('price').optional().isFloat({ min: 0 }).withMessage('Цена должна быть положительным числом'),
  body('max_capacity').optional().isInt({ min: 1 }).withMessage('Вместимость должна быть положительным числом'),
  body('available_slots').optional().isInt({ min: 0 }).withMessage('Доступные места должны быть неотрицательным числом')
];

exports.validateBooking = [
  body('client_id').isInt().withMessage('ID клиента обязательно'),
  body('tour_id').isInt().withMessage('ID тура обязательно'),
  body('number_of_people').isInt({ min: 1 }).withMessage('Количество людей должно быть положительным числом')
];

exports.validateClient = [
  body('first_name').notEmpty().withMessage('Имя обязательно'),
  body('last_name').notEmpty().withMessage('Фамилия обязательна'),
  body('email').isEmail().withMessage('Некорректный email'),
  body('phone').notEmpty().withMessage('Телефон обязателен'),
  body('password').isLength({ min: 6 }).withMessage('Пароль должен содержать минимум 6 символов')
];

// Валидация для обновления клиента (поля опциональны, но если пароль передан, то проверяем длину)
exports.validateClientUpdate = [
  body('first_name').optional().notEmpty().withMessage('Имя не может быть пустым'),
  body('last_name').optional().notEmpty().withMessage('Фамилия не может быть пустой'),
  body('email').optional().isEmail().withMessage('Некорректный email'),
  body('phone').optional().notEmpty().withMessage('Телефон не может быть пустым'),
  body('password').optional().isLength({ min: 6 }).withMessage('Пароль должен содержать минимум 6 символов')
];

exports.validateLogin = [
  body('email').isEmail().withMessage('Некорректный email'),
  body('password').notEmpty().withMessage('Пароль обязателен')
];

exports.validateReview = [
  body('client_id').isInt().withMessage('ID клиента обязательно'),
  body('tour_id').isInt().withMessage('ID тура обязательно'),
  body('rating').isInt({ min: 1, max: 5 }).withMessage('Рейтинг должен быть от 1 до 5'),
  body('comment').notEmpty().withMessage('Комментарий обязателен')
];