const express = require('express');
const cors = require('cors');
const swaggerUi = require('swagger-ui-express');
require('dotenv').config();

const tourRoutes = require('./routes/tours');
const bookingRoutes = require('./routes/bookings');
const clientRoutes = require('./routes/clients');
const reviewRoutes = require('./routes/reviews');
const swaggerSpec = require('./config/swagger');

const app = express();

// ВРЕМЕННО - разрешаем все источники CORS для отладки
app.use(cors()); // Просто так, без ограничений

app.use(express.json());

// Swagger документация
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec, {
  explorer: true,
  customCss: '.swagger-ui .topbar { display: none }',
  customSiteTitle: "Tour Agency API Documentation",
  swaggerOptions: {
    docExpansion: 'list',
    filter: true,
    showRequestDuration: true
  }
}));

// Маршруты API
app.use('/api/tours', tourRoutes);
app.use('/api/bookings', bookingRoutes);
app.use('/api/clients', clientRoutes);
app.use('/api/reviews', reviewRoutes);

// Главная страница
app.get('/', (req, res) => {
  res.json({
    message: 'Добро пожаловать в API туристического агентства',
    documentation: '/api-docs',
    endpoints: {
      tours: '/api/tours',
      bookings: '/api/bookings',
      clients: '/api/clients',
      reviews: '/api/reviews'
    }
  });
});

// Маршрут для JSON спецификации Swagger
app.get('/api-docs.json', (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  res.send(swaggerSpec);
});

// Обработка 404
app.use((req, res) => {
  res.status(404).json({
    success: false,
    error: 'Маршрут не найден',
    documentation: '/api-docs'
  });
});

// Обработка ошибок
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(err.status || 500).json({
    success: false,
    error: err.message || 'Внутренняя ошибка сервера',
    stack: process.env.NODE_ENV === 'development' ? err.stack : undefined
  });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Сервер запущен на порту ${PORT}`);
  console.log(`Документация API доступна по адресу: http://localhost:${PORT}/api-docs`);
});