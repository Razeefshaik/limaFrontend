// You can switch between local IP and ngrok URL by commenting/uncommenting the appropriate line
// For local network testing (only works when on the same network)
// const String BASE_URL = "https://0d5c79d6a355.ngrok-free.app";

// For ngrok tunneling (works from anywhere, but requires active ngrok session)
// Replace with your actual ngrok URL when running ngrok
const String BASE_URL = "https://limabackend-v0if.onrender.com";
//const String BASE_URL = "Lima-backend-env.eba-npmiq5rs.ap-northeast-1.elasticbeanstalk.com";

//const String BASE_URL = "https://d7c2e71a5376.ngrok-free.app";

//https://4a697f5e0a48.ngrok-free.app
//Lima-backend-env.eba-npmiq5rs.ap-northeast-1.elasticbeanstalk.com

// Instructions:
// 1. To use ngrok: Run 'ngrok http 8080' in terminal
// 2. Copy the HTTPS forwarding URL from ngrok terminal (like https://abc123.ngrok-free.app)
// 3. Replace the URL above with your actual ngrok URL
// 4. Rebuild and run the app

// Troubleshooting:
// If you see "ERR_NGRCK_3200" or "ngrok endpoint is offline":
// - Make sure ngrok is running and the URL above matches your current ngrok URL
// - Ngrok URLs change each time you restart ngrok (free version)
// - Ensure you're using the https:// version, not http://
