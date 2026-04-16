const Tour = require('../models/Tour');

exports.createTour = async (req, res) => {
  try {
    const tour = await Tour.create(req.body);
    res.status(201).json({
      success: true,
      data: tour
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      error: error.message
    });
  }
};

exports.getAllTours = async (req, res) => {
  try {
    const tours = await Tour.findAll();
    res.status(200).json({
      success: true,
      count: tours.length,
      data: tours
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.getTour = async (req, res) => {
  try {
    const tour = await Tour.findById(req.params.id);
    
    if (!tour) {
      return res.status(404).json({
        success: false,
        error: 'Тур не найден'
      });
    }
    
    res.status(200).json({
      success: true,
      data: tour
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.updateTour = async (req, res) => {
  try {
    const tour = await Tour.update(req.params.id, req.body);
    
    if (!tour) {
      return res.status(404).json({
        success: false,
        error: 'Тур не найден'
      });
    }
    
    res.status(200).json({
      success: true,
      data: tour
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      error: error.message
    });
  }
};

exports.deleteTour = async (req, res) => {
  try {
    const tour = await Tour.delete(req.params.id);
    
    if (!tour) {
      return res.status(404).json({
        success: false,
        error: 'Тур не найден'
      });
    }
    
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

exports.searchTours = async (req, res) => {
  try {
    const tours = await Tour.search(req.query);
    res.status(200).json({
      success: true,
      count: tours.length,
      data: tours
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};