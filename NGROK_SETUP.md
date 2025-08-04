# Using Ngrok with Lima Flutter App

## Problem
When trying to access your backend server from a mobile device on a different network, using a local IP address (like 192.168.214.144:8080) won't work because it's only accessible within your local network.

## Solution: Using Ngrok
Ngrok creates a secure tunnel to your localhost and provides a public URL that can be accessed from anywhere.

## Setup Instructions

### 1. Install Ngrok
If you haven't already, download and install ngrok from [https://ngrok.com/download](https://ngrok.com/download)

### 2. Start Your Backend Server
Make sure your backend server is running on port 8080 (or whichever port you're using).

### 3. Start Ngrok
Open a terminal/command prompt and run:
```
ngrok http 8080
```

### 4. Copy the Ngrok URL
Ngrok will display a forwarding URL that looks like:
```
Forwarding https://abc123.ngrok.io -> http://localhost:8080
```
Copy the `https://abc123.ngrok.io` URL.

### 5. Update Your App's BASE_URL
Open `lib/utils/constants.dart` and replace the ngrok URL with your actual ngrok URL:
```dart
const String BASE_URL = "https://your-actual-ngrok-url.ngrok.io";
```

### 6. Rebuild and Run Your App
Rebuild your Flutter app and run it on your device.

## Important Notes
1. The free version of ngrok will generate a new URL each time you restart it, so you'll need to update your app's BASE_URL each time.
2. Keep the ngrok terminal window open while using your app.
3. If you're testing on the same network, you can switch back to using your local IP address by uncommenting that line in constants.dart.

## Troubleshooting
- If you see "ngrok endpoint is offline", make sure ngrok is running and that you've copied the correct URL.
- If you're having connection issues, check that your backend server is running and accessible via localhost.
- Make sure you're using the HTTPS version of the ngrok URL, not the HTTP version.