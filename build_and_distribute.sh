#!/bin/bash

# RemindersApp Build and Distribution Script
# This script helps build and distribute the iOS app

echo "🍎 RemindersApp Build & Distribution Tool"
echo "========================================"

# Check if we're in the right directory
if [ ! -f "RemindersApp.xcodeproj/project.pbxproj" ]; then
    echo "❌ Error: Run this script from the project root directory"
    exit 1
fi

echo "📱 Available Distribution Options:"
echo ""
echo "1. 🔨 Build for Simulator (Quick Testing)"
echo "2. 📦 Create Development Build"
echo "3. 🌐 Generate Installation Instructions"
echo "4. 📱 TestFlight Distribution Setup"
echo "5. 🔗 Generate QR Code for Web Demo"
echo ""

read -p "Choose an option (1-5): " choice

case $choice in
    1)
        echo "🔨 Building for iOS Simulator..."
        if command -v xcodebuild &> /dev/null; then
            xcodebuild -project RemindersApp.xcodeproj \
                      -scheme RemindersApp \
                      -destination 'platform=iOS Simulator,name=iPad Air (5th generation)' \
                      clean build
            echo "✅ Simulator build complete!"
            echo "📱 Open Xcode and run on iPad Simulator"
        else
            echo "❌ Xcode not found. Please install Xcode on macOS."
        fi
        ;;
    2)
        echo "📦 Setting up development build..."
        echo "⚠️  This requires:"
        echo "   - Apple Developer Account"
        echo "   - Device registered in Apple Developer Portal"
        echo "   - Valid provisioning profile"
        echo ""
        echo "📋 Steps to create development build:"
        echo "1. Open RemindersApp.xcodeproj in Xcode"
        echo "2. Select your development team in Signing & Capabilities"
        echo "3. Connect your iPad via USB"
        echo "4. Select your iPad as the destination"
        echo "5. Press Cmd+R to build and install"
        ;;
    3)
        echo "🌐 Generating installation instructions..."
        cat > installation_guide.md << 'EOF'
# RemindersApp Installation Guide

## Option 1: Direct Installation via Xcode (Recommended)

### Requirements:
- macOS with Xcode 15.0+
- Apple Developer Account (free or paid)
- iPad with iOS 17.0+

### Steps:
1. **Download the Project**
   ```bash
   git clone [your-repo-url]
   cd reminders
   ```

2. **Open in Xcode**
   - Double-click `RemindersApp.xcodeproj`
   - Or run: `open RemindersApp.xcodeproj`

3. **Configure Signing**
   - Select the project in navigator
   - Go to "Signing & Capabilities"
   - Select your development team
   - Change bundle identifier if needed

4. **Install on iPad**
   - Connect iPad via USB
   - Trust the computer on iPad
   - Select iPad as destination in Xcode
   - Press Cmd+R to build and install

## Option 2: TestFlight Distribution

### For Developer:
1. Archive the app in Xcode
2. Upload to App Store Connect
3. Add to TestFlight
4. Share TestFlight link

### For User:
1. Install TestFlight app from App Store
2. Open TestFlight invitation link
3. Install RemindersApp

## Option 3: Ad-Hoc Distribution

### Requirements:
- Paid Apple Developer Account
- iPad UDID registered in Apple Developer Portal

### Steps:
1. Create Ad-Hoc provisioning profile
2. Archive app with Ad-Hoc profile
3. Export IPA file
4. Install via Xcode Devices window or Apple Configurator

## Troubleshooting

### "Untrusted Developer" Error:
1. Go to Settings > General > VPN & Device Management
2. Find your developer profile
3. Tap "Trust [Developer Name]"

### Build Errors:
- Ensure iOS deployment target matches iPad iOS version
- Check code signing settings
- Verify bundle identifier is unique

EOF
        echo "✅ Installation guide created: installation_guide.md"
        ;;
    4)
        echo "📱 TestFlight Distribution Setup..."
        cat > testflight_setup.md << 'EOF'
# TestFlight Distribution Setup

## Prerequisites:
- Paid Apple Developer Account ($99/year)
- App Store Connect access
- Xcode with valid signing certificate

## Steps:

### 1. Prepare App for Distribution
```bash
# Update version and build numbers
# Ensure all icons are included
# Test thoroughly on simulator and device
```

### 2. Archive in Xcode
1. Select "Any iOS Device" as destination
2. Product → Archive
3. Wait for archive to complete

### 3. Upload to App Store Connect
1. In Organizer, select your archive
2. Click "Distribute App"
3. Select "App Store Connect"
4. Upload archive

### 4. Configure in App Store Connect
1. Go to App Store Connect
2. Select your app
3. Go to TestFlight tab
4. Add build to TestFlight
5. Add internal/external testers

### 5. Share with Testers
- Send TestFlight invitation link
- Testers install TestFlight app
- Testers accept invitation and install

## TestFlight Benefits:
- Install on up to 100 devices
- No need to register UDIDs
- Easy distribution via link
- Automatic updates
- Crash reporting and feedback

EOF
        echo "✅ TestFlight setup guide created: testflight_setup.md"
        ;;
    5)
        echo "🔗 Generating QR Code for Demo Access..."
        
        # Create a simple HTML demo page
        cat > demo.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>RemindersApp - iOS Demo</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            min-height: 100vh;
        }
        .container {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            padding: 30px;
            text-align: center;
        }
        .app-icon {
            width: 120px;
            height: 120px;
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            border-radius: 25px;
            margin: 0 auto 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 60px;
        }
        .download-section {
            background: rgba(255, 255, 255, 0.1);
            border-radius: 15px;
            padding: 20px;
            margin: 20px 0;
        }
        .qr-code {
            width: 200px;
            height: 200px;
            margin: 20px auto;
            background: white;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #333;
        }
        .instructions {
            text-align: left;
            background: rgba(0, 0, 0, 0.2);
            border-radius: 10px;
            padding: 20px;
            margin: 20px 0;
        }
        .feature {
            background: rgba(255, 255, 255, 0.1);
            border-radius: 10px;
            padding: 15px;
            margin: 10px 0;
        }
        .btn {
            display: inline-block;
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
            color: white;
            padding: 15px 30px;
            text-decoration: none;
            border-radius: 25px;
            margin: 10px;
            font-weight: bold;
            transition: transform 0.2s;
        }
        .btn:hover {
            transform: translateY(-2px);
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="app-icon">📝</div>
        <h1>RemindersApp</h1>
        <p>Advanced iOS Reminders with Smart Notifications</p>

        <div class="download-section">
            <h2>📱 Get the App</h2>
            <div class="qr-code">
                QR Code Here
                <br>
                <small>Scan to Download</small>
            </div>
            
            <div class="instructions">
                <h3>📋 Installation Options:</h3>
                <ol>
                    <li><strong>Xcode Direct Install</strong> (Recommended)
                        <ul>
                            <li>Download source code</li>
                            <li>Open in Xcode</li>
                            <li>Build and install to iPad</li>
                        </ul>
                    </li>
                    <li><strong>TestFlight</strong> (Beta Testing)
                        <ul>
                            <li>Requires TestFlight invitation</li>
                            <li>Install TestFlight from App Store</li>
                            <li>Accept invitation and install</li>
                        </ul>
                    </li>
                    <li><strong>Development Profile</strong> (Advanced)
                        <ul>
                            <li>Requires Apple Developer Account</li>
                            <li>Register device UDID</li>
                            <li>Install via development profile</li>
                        </ul>
                    </li>
                </ol>
            </div>
        </div>

        <div class="feature">
            <h3>✨ Key Features</h3>
            <ul style="text-align: left;">
                <li>🔔 Smart local notifications</li>
                <li>📅 Recurring reminders</li>
                <li>🏷️ Categories and tags</li>
                <li>🎨 Customizable themes</li>
                <li>📊 Priority levels</li>
                <li>🔍 Search and filtering</li>
                <li>📱 SwiftUI modern interface</li>
                <li>💾 Core Data persistence</li>
            </ul>
        </div>

        <a href="https://github.com/yourusername/reminders" class="btn">📥 Download Source</a>
        <a href="installation_guide.md" class="btn">📖 Installation Guide</a>
        
        <p style="margin-top: 30px; opacity: 0.8;">
            Built with SwiftUI • iOS 17.0+ • Free & Open Source
        </p>
    </div>

    <script>
        // Generate QR code (placeholder)
        document.addEventListener('DOMContentLoaded', function() {
            const qrElement = document.querySelector('.qr-code');
            const repoUrl = 'https://github.com/yourusername/reminders';
            
            // In a real implementation, you would use a QR code library
            qrElement.innerHTML = `
                <div style="font-size: 12px; color: #666;">
                    <div>📱 Scan with Camera</div>
                    <div style="margin: 10px 0; font-family: monospace; word-break: break-all;">
                        ${repoUrl}
                    </div>
                    <div>Or visit link above</div>
                </div>
            `;
        });
    </script>
</body>
</html>
EOF

        # Generate QR code using online service
        REPO_URL="https://github.com/AquaCheese/reminders"
        QR_API="https://api.qrserver.com/v1/create-qr-code/"
        
        echo "🔗 Repository URL: $REPO_URL"
        echo "📱 QR Code API: ${QR_API}?size=300x300&data=${REPO_URL}"
        echo ""
        echo "✅ Demo page created: demo.html"
        echo "🌐 Open demo.html in a browser to see the landing page"
        echo ""
        echo "📋 To generate QR code, visit:"
        echo "   $QR_API?size=300x300&data=$REPO_URL"
        ;;
    *)
        echo "❌ Invalid option selected"
        exit 1
        ;;
esac

echo ""
echo "🎉 Process completed!"
echo "💡 Need help? Check the generated guides or contact support."
