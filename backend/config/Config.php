<?php
/**
 * Application Configuration - MVC Pattern
 * Système de Gestion des Concessions Aquacoles - Algérie
 */

class Config {
    // Application Settings
    const APP_NAME = 'Système de Gestion des Concessions Aquacoles';
    const APP_VERSION = '2.0';
    const APP_ENV = 'development'; // development, production
    
    // API Settings
    const API_BASE_URL = '/aqua_culture/backend/api';
    const FRONTEND_URL = '/aqua_culture/frontend';
    
    // File Upload Settings
    const MAX_FILE_SIZE = 5242880; // 5MB in bytes
    const ALLOWED_EXTENSIONS = ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'];
    const UPLOAD_PATH = __DIR__ . '/../../uploads/';
    
    // Security Settings
    const JWT_SECRET = 'your-secret-key-here'; // Change in production
    const SESSION_TIMEOUT = 3600; // 1 hour
    
    // Map Settings
    const DEFAULT_MAP_CENTER = [36.7538, 3.0588]; // Algiers coordinates
    const DEFAULT_MAP_ZOOM = 6;
    
    // Pagination
    const DEFAULT_PAGE_SIZE = 20;
    const MAX_PAGE_SIZE = 100;
    
    public static function get($key, $default = null) {
        return defined("self::$key") ? constant("self::$key") : $default;
    }
    
    public static function isProduction() {
        return self::APP_ENV === 'production';
    }
    
    public static function isDevelopment() {
        return self::APP_ENV === 'development';
    }
    
    public static function getUploadPath() {
        if (!is_dir(self::UPLOAD_PATH)) {
            mkdir(self::UPLOAD_PATH, 0755, true);
        }
        return self::UPLOAD_PATH;
    }
}

// Set timezone
date_default_timezone_set('Africa/Algiers');

// Error reporting based on environment
if (Config::isDevelopment()) {
    error_reporting(E_ALL);
    ini_set('display_errors', 1);
} else {
    error_reporting(0);
    ini_set('display_errors', 0);
}
?>
