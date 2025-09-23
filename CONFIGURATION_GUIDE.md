# ToDoWeather Configuration Guide

## Security Best Practices

This app requires API keys to be configured securely through Xcode build settings. **Never hardcode API keys in source code.**

## Required Setup: Xcode Build Settings

**You MUST configure these build settings for the app to work:**

1. Open your project in Xcode
2. Select the project in the navigator (top-level "ToDoWeather" item)
3. Select the "ToDoWeather" target
4. Click on "Build Settings" tab
5. Search for "User-Defined" in the search bar
6. Click the "+" button to add new settings
7. Add these two build settings:

   **Setting 1:**
   - Key: `WEATHER_API_KEY`
   - Value: `YOUR_ACTUAL_API_KEY_HERE` (get from weatherapi.com)

   **Setting 2:**
   - Key: `WEATHER_BASE_URL`
   - Value: `https://api.weatherapi.com/v1`

## Getting Your API Key

1. Go to [weatherapi.com](https://www.weatherapi.com/)
2. Sign up for a free account
3. Get your API key from the dashboard
4. Use that key in the build settings above

## Security Notes

- ✅ API keys are stored in build settings (not in source code)
- ✅ Build settings are not committed to version control
- ✅ Different keys can be used for Debug/Release configurations
- ❌ Never put API keys directly in Swift files
- ❌ Never commit API keys to git

## Troubleshooting

**If you see "WEATHER_API_KEY not found" error:**
1. Make sure you added the build setting correctly
2. Check that the key name is exactly `WEATHER_API_KEY`
3. Verify the value is not empty
4. Clean and rebuild the project (Cmd+Shift+K, then Cmd+B)

**If you see "unsupported URL" errors:**
1. Check that `WEATHER_BASE_URL` is set correctly
2. Verify the API key is valid
3. Check your internet connection
