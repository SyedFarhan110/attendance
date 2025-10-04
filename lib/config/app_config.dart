class AppConfig {
  // Set this to true for development/testing, false for production
  static const bool USE_MOCK_SERVICE = false;
  
  // Google Apps Script Web App URL (only used when USE_MOCK_SERVICE is false)
  static const String GOOGLE_APPS_SCRIPT_URL = 'https://script.google.com/macros/s/AKfycbxg569kJUqhrzMJsVM180KtZHQKJRntlPXGw-ei0KIHJiY2TQdljDrqLHW29lK-UqAo/exec';
  
  // App version and build info
  static const String APP_VERSION = '1.0.0';
  static const String BUILD_NUMBER = '1';
  
  // Debug settings
  static const bool ENABLE_DEBUG_LOGS = true;
  static const bool ENABLE_NETWORK_LOGS = true;
}

