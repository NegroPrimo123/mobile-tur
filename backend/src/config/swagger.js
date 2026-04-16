const swaggerJsdoc = require('swagger-jsdoc');

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'API Туристического агентства',
      version: '1.0.0',
      description: 'Документация API для системы управления туристическим агентством',
      contact: {
        name: 'Техподдержка',
        email: 'support@tour-agency.com'
      },
      license: {
        name: 'MIT',
        url: 'https://opensource.org/licenses/MIT'
      }
    },
    servers: [
      {
        url: 'http://localhost:3000/api',
        description: 'Локальный сервер'
      },
      {
        url: 'https://tour-agency-api.example.com/api',
        description: 'Продукционный сервер'
      }
    ],
    tags: [
      {
        name: 'Туры',
        description: 'Операции с турами'
      },
      {
        name: 'Клиенты',
        description: 'Управление клиентами и аутентификация'
      },
      {
        name: 'Бронирования',
        description: 'Операции с бронированиями'
      },
      {
        name: 'Отзывы',
        description: 'Управление отзывами о турах'
      }
    ],
    components: {
      schemas: {
        Tour: {
          type: 'object',
          required: ['name', 'description', 'destination', 'duration_days', 'price', 'start_date', 'end_date', 'max_capacity', 'available_slots'],
          properties: {
            id: {
              type: 'integer',
              description: 'ID тура'
            },
            name: {
              type: 'string',
              description: 'Название тура',
              example: 'Отдых в Турции'
            },
            description: {
              type: 'string',
              description: 'Описание тура',
              example: 'Пляжный отдых в Анталии'
            },
            destination: {
              type: 'string',
              description: 'Направление',
              example: 'Турция'
            },
            duration_days: {
              type: 'integer',
              description: 'Длительность в днях',
              example: 10
            },
            price: {
              type: 'number',
              format: 'float',
              description: 'Стоимость тура',
              example: 50000.00
            },
            start_date: {
              type: 'string',
              format: 'date',
              description: 'Дата начала тура',
              example: '2024-06-01'
            },
            end_date: {
              type: 'string',
              format: 'date',
              description: 'Дата окончания тура',
              example: '2024-06-10'
            },
            max_capacity: {
              type: 'integer',
              description: 'Максимальная вместимость',
              example: 20
            },
            available_slots: {
              type: 'integer',
              description: 'Доступные места',
              example: 20
            },
            created_at: {
              type: 'string',
              format: 'date-time',
              description: 'Дата создания'
            },
            updated_at: {
              type: 'string',
              format: 'date-time',
              description: 'Дата обновления'
            }
          }
        },
        Client: {
          type: 'object',
          properties: {
            id: {
              type: 'integer',
              description: 'ID клиента'
            },
            first_name: {
              type: 'string',
              description: 'Имя',
              example: 'Иван'
            },
            last_name: {
              type: 'string',
              description: 'Фамилия',
              example: 'Иванов'
            },
            email: {
              type: 'string',
              format: 'email',
              description: 'Email адрес',
              example: 'ivan@example.com'
            },
            phone: {
              type: 'string',
              description: 'Номер телефона',
              example: '+79991234567'
            },
            created_at: {
              type: 'string',
              format: 'date-time',
              description: 'Дата регистрации'
            }
          }
        },
        ClientRegister: {
          type: 'object',
          required: ['first_name', 'last_name', 'email', 'phone', 'password'],
          properties: {
            first_name: {
              type: 'string',
              description: 'Имя',
              example: 'Иван'
            },
            last_name: {
              type: 'string',
              description: 'Фамилия',
              example: 'Иванов'
            },
            email: {
              type: 'string',
              format: 'email',
              description: 'Email адрес',
              example: 'ivan@example.com'
            },
            phone: {
              type: 'string',
              description: 'Номер телефона',
              example: '+79991234567'
            },
            password: {
              type: 'string',
              format: 'password',
              description: 'Пароль (минимум 6 символов)',
              example: 'password123'
            }
          }
        },
        
        ClientLogin: {
          type: 'object',
          required: ['email', 'password'],
          properties: {
            email: {
              type: 'string',
              format: 'email',
              description: 'Email адрес',
              example: 'ivan@example.com'
            },
            password: {
              type: 'string',
              format: 'password',
              description: 'Пароль',
              example: 'password123'
            }
          }
        },
        Review: {
          type: 'object',
          required: ['client_id', 'tour_id', 'rating', 'comment'],
          properties: {
            id: {
              type: 'integer',
              description: 'ID отзыва'
            },
            client_id: {
              type: 'integer',
              description: 'ID клиента'
            },
            tour_id: {
              type: 'integer',
              description: 'ID тура'
            },
            rating: {
              type: 'integer',
              minimum: 1,
              maximum: 5,
              description: 'Оценка от 1 до 5',
              example: 5
            },
            comment: {
              type: 'string',
              description: 'Текст отзыва',
              example: 'Отличный тур!'
            },
            created_at: {
              type: 'string',
              format: 'date-time',
              description: 'Дата создания'
            }
          }
        },
        Error: {
          type: 'object',
          properties: {
            success: {
              type: 'boolean',
              example: false
            },
            error: {
              type: 'string',
              description: 'Сообщение об ошибке',
              example: 'Тур не найден'
            }
          }
        },
        Success: {
          type: 'object',
          properties: {
            success: {
              type: 'boolean',
              example: true
            },
            data: {
              type: 'object',
              description: 'Данные ответа'
            }
          }
        },
        SuccessList: {
          type: 'object',
          properties: {
            success: {
              type: 'boolean',
              example: true
            },
            count: {
              type: 'integer',
              description: 'Количество элементов',
              example: 10
            },
            data: {
              type: 'array',
              description: 'Список данных'
            }
          }
        }
      },
      securitySchemes: {
        BearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT'
        }
      },
      parameters: {
        tourId: {
          name: 'id',
          in: 'path',
          required: true,
          schema: {
            type: 'integer'
          },
          description: 'ID тура'
        },
        clientId: {
          name: 'id',
          in: 'path',
          required: true,
          schema: {
            type: 'integer'
          },
          description: 'ID клиента'
        },
        bookingId: {
          name: 'id',
          in: 'path',
          required: true,
          schema: {
            type: 'integer'
          },
          description: 'ID бронирования'
        },
        reviewId: {
          name: 'id',
          in: 'path',
          required: true,
          schema: {
            type: 'integer'
          },
          description: 'ID отзыва'
        },
        searchParams: {
          name: 'destination',
          in: 'query',
          required: false,
          schema: {
            type: 'string'
          },
          description: 'Направление для поиска'
        },
        minPrice: {
          name: 'min_price',
          in: 'query',
          required: false,
          schema: {
            type: 'number'
          },
          description: 'Минимальная цена'
        },
        maxPrice: {
          name: 'max_price',
          in: 'query',
          required: false,
          schema: {
            type: 'number'
          },
          description: 'Максимальная цена'
        },
        startDate: {
          name: 'start_date',
          in: 'query',
          required: false,
          schema: {
            type: 'string',
            format: 'date'
          },
          description: 'Дата начала'
        },
        endDate: {
          name: 'end_date',
          in: 'query',
          required: false,
          schema: {
            type: 'string',
            format: 'date'
          },
          description: 'Дата окончания'
        }
      },
      responses: {
        NotFound: {
          description: 'Ресурс не найден',
          content: {
            'application/json': {
              schema: {
                $ref: '#/components/schemas/Error'
              },
              example: {
                success: false,
                error: 'Ресурс не найден'
              }
            }
          }
        },
        Unauthorized: {
          description: 'Не авторизован',
          content: {
            'application/json': {
              schema: {
                $ref: '#/components/schemas/Error'
              },
              example: {
                success: false,
                error: 'Не авторизован'
              }
            }
          }
        },
        BadRequest: {
          description: 'Неверный запрос',
          content: {
            'application/json': {
              schema: {
                $ref: '#/components/schemas/Error'
              },
              example: {
                success: false,
                error: 'Неверные данные'
              }
            }
          }
        },
        ServerError: {
          description: 'Внутренняя ошибка сервера',
          content: {
            'application/json': {
              schema: {
                $ref: '#/components/schemas/Error'
              },
              example: {
                success: false,
                error: 'Внутренняя ошибка сервера'
              }
            }
          }
        }
      }
    }
  },
  apis: ['./src/routes/*.js'] // путь к файлам с JSDoc комментариями
};

const swaggerSpec = swaggerJsdoc(options);

module.exports = swaggerSpec;