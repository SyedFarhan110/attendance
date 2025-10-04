# 🚀 Attendance App Setup Guide

## 📱 **For Development/Testing (Debug Mode)**

The app is currently configured to use **mock data** for testing. This means you can run the app in debug mode without setting up Google Sheets.

### ✅ **What Works in Debug Mode:**
- ✅ All attendance screens
- ✅ Mock teacher and student data
- ✅ Attendance report generation
- ✅ Excel export functionality
- ✅ All UI features

### 🔧 **Current Configuration:**
- `USE_MOCK_SERVICE = true` in `lib/config/app_config.dart`
- Mock data includes sample teachers and students
- Simulated network delays for realistic testing

---

## 🌐 **For Production (Real Google Sheets)**

When you're ready to use real Google Sheets, follow these steps:

### **Step 1: Create Google Sheet**
1. Go to [Google Sheets](https://sheets.google.com)
2. Create a new spreadsheet
3. Copy the Sheet ID from the URL (the long string between `/d/` and `/edit`)

### **Step 2: Set up Google Apps Script**
1. Go to [Google Apps Script](https://script.google.com)
2. Create a new project
3. Copy the code from `google_apps_script.js`
4. Update `SPREADSHEET_ID` with your actual Sheet ID
5. Run the `setupSpreadsheet()` function once
6. Deploy as a web app with "Anyone" permissions
7. Copy the web app URL

### **Step 3: Update Flutter App**
1. Open `lib/config/app_config.dart`
2. Set `USE_MOCK_SERVICE = false`
3. Update `GOOGLE_APPS_SCRIPT_URL` with your web app URL
4. Run `flutter pub get`

---

## 🎯 **Quick Start (Debug Mode)**

1. **Run the app:**
   ```bash
   flutter run
   ```

2. **Test features:**
   - Navigate to "Student Attendance" or "Teacher Attendance"
   - Try the "Attendance Reports" section
   - Download Excel reports
   - View mock data

3. **Mock data includes:**
   - 3 Teachers (John Smith, Jane Doe, Mike Johnson)
   - 3 Class 11 Students (Alice Brown, Bob Wilson, Carol Davis)
   - 3 Class 12 Students (David Miller, Emma Taylor, Frank Anderson)

---

## 🔄 **Switching Between Mock and Real Data**

### **To use Mock Data (Development):**
```dart
// In lib/config/app_config.dart
static const bool USE_MOCK_SERVICE = true;
```

### **To use Real Google Sheets (Production):**
```dart
// In lib/config/app_config.dart
static const bool USE_MOCK_SERVICE = false;
static const String GOOGLE_APPS_SCRIPT_URL = 'YOUR_ACTUAL_WEB_APP_URL';
```

---

## 📊 **Features Available**

### **✅ Working in Debug Mode:**
- Student attendance tracking
- Teacher attendance tracking
- Attendance reports with date filtering
- Excel export functionality
- Google Sheets viewing (mock URL)
- Class-wise data separation
- Attendance statistics and summaries

### **📱 App Structure:**
- **Home Screen**: Main navigation
- **Student Attendance**: Mark student attendance
- **Teacher Attendance**: Mark teacher attendance
- **Attendance Reports**: Generate and download reports

---

## 🛠 **Troubleshooting**

### **If the app doesn't work in debug mode:**
1. Make sure `USE_MOCK_SERVICE = true`
2. Run `flutter clean && flutter pub get`
3. Check console for any error messages

### **If you want to test with real data:**
1. Follow the Google Sheets setup steps above
2. Set `USE_MOCK_SERVICE = false`
3. Ensure your Google Apps Script is deployed correctly

---

## 📝 **Next Steps**

1. **Test the app** with mock data first
2. **Customize the mock data** if needed
3. **Set up Google Sheets** when ready for production
4. **Deploy the app** to your device or app store

The app is fully functional in debug mode with mock data, so you can test all features without any external setup!




