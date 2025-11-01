# Battery & Charger Test App

A comprehensive iOS battery monitoring application built with SwiftUI that replicates the design and functionality of battery testing apps.

## Features

✅ **Real-time Battery Monitoring**
- Battery level percentage with animated gradient display
- Charging state detection (AC, wireless, unplugged)
- Battery health status
- Charging speed classification (Slow, Normal, Fast)

✅ **Visual Indicators**
- Animated battery icon with gradient levels (red → orange → yellow → green)
- Speedometer-style charging gauge
- Real-time charging current display (mAh)

✅ **Detailed Information**
- Battery voltage monitoring
- Temperature tracking
- Battery capacity (design vs current)
- Charge cycle count
- Plug status and charging method
- Average current consumption
- Real-time charging current

✅ **Charger Quality Assessment**
- Detects charging speed and quality
- Estimates time to full charge
- Real-time mAh charging rate

## Files Overview

### Core Files
1. **BatteryTestView.swift** - Main UI matching your reference image
2. **EnhancedBatteryMonitor.swift** - Battery monitoring logic with real-time calculations
3. **BatteryTestApp.swift** - App entry point
4. **BatteryMonitor.swift** - Original battery monitor (alternative implementation)
5. **BatteryMonitorView.swift** - Alternative SwiftUI view (detailed list style)
6. **BatteryMonitorViewController.swift** - UIKit implementation (if you prefer UIKit)

## Setup Instructions

### 1. Create New Xcode Project
1. Open Xcode
2. Create a new project: **File > New > Project**
3. Select **iOS > App**
4. Name it: `BatteryTest`
5. Interface: **SwiftUI**
6. Language: **Swift**

### 2. Add Files to Project
1. Delete the default `ContentView.swift`
2. Add these files to your project:
   - `BatteryTestApp.swift` (replaces the default App file)
   - `BatteryTestView.swift`
   - `EnhancedBatteryMonitor.swift`

### 3. Project Structure
```
BatteryTest/
├── BatteryTestApp.swift         // Main app entry
├── BatteryTestView.swift        // Main UI (matches your image)
└── EnhancedBatteryMonitor.swift // Battery monitoring logic
```

### 4. Update Info.plist (Optional)
For best results, you may want to add:
```xml
<key>UIRequiresFullScreen</key>
<true/>
```

### 5. Run the App
1. Select your target device or simulator
2. Press **Cmd + R** to build and run
3. The app will start monitoring automatically

## Usage

### Automatic Monitoring
- The app automatically starts monitoring when launched
- Real-time updates every second
- Battery level, charging state, and speed are continuously tracked

### Understanding the Display

**Battery Icon (Left)**
- Shows battery level with gradient colors
- Red: 0-20%
- Orange: 20-50%
- Yellow/Green: 50-100%

**Speedometer Gauge (Right)**
- Shows charging rate in mAh
- "CHARGING FAST" for > 1200 mAh
- "CHARGING NORMAL" for 500-1200 mAh
- "CHARGING SLOW" for < 500 mAh

**Information Card**
- **Battery health**: Overall battery condition
- **Charger Quality**: Charging rate in mAh
- **Plug status**: AC/USB/Wireless/Unplugged
- **Battery level**: Current percentage
- **Technology**: Battery type (Li-poly)
- **Voltage**: Current voltage (3.0-4.2V range)
- **Temp**: Battery temperature in °C
- **Current avg**: Average power consumption
- **Current now**: Real-time charging current
- **Charger amps**: Charger amperage (if available)

## Customization

### Change Colors
Edit the gradient in `BatteryTestView.swift`:
```swift
LinearGradient(
    gradient: Gradient(colors: [Color(hex: "1a4d5c"), Color(hex: "2d6a7a")]),
    startPoint: .top,
    endPoint: .bottom
)
```

### Adjust Charging Speed Thresholds
In `EnhancedBatteryMonitor.swift`, modify:
```swift
if mAhPerHour < 500 {
    speed = .slow
} else if mAhPerHour < 1200 {
    speed = .normal
} else {
    speed = .fast
}
```

### Change Update Frequency
In `EnhancedBatteryMonitor.swift`:
```swift
timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true)
// Change 1.0 to desired seconds
```

## Technical Details

### Battery Monitoring APIs Used
- `UIDevice.current.batteryLevel` - Battery percentage
- `UIDevice.current.batteryState` - Charging state
- `UIDevice.batteryLevelDidChangeNotification` - Level change notifications
- `UIDevice.batteryStateDidChangeNotification` - State change notifications

### Charging Speed Calculation
The app calculates charging speed by:
1. Tracking battery level changes over time
2. Computing percentage change per hour
3. Converting to mAh based on estimated battery capacity
4. Classifying into Slow/Normal/Fast categories

### Limitations
- **Temperature**: Real battery temperature requires private APIs, so a simulated value is used
- **Actual Capacity**: Exact battery capacity may vary by device
- **IOKit**: Advanced battery metrics (cycle count, voltage) require additional frameworks
- **Accuracy**: Charging calculations are estimates based on level changes

## Alternative Implementations

If you prefer different UI styles:

### 1. Use BatteryMonitorView.swift
More detailed list-style interface with:
- Larger circular progress indicator
- Card-based information display
- Start/Stop monitoring controls

### 2. Use UIKit Version
If your project uses UIKit, use:
- `BatteryMonitorViewController.swift`
- Programmatic UI layout
- Combine framework for reactive updates

## Troubleshooting

**Battery level not updating?**
- Ensure `UIDevice.current.isBatteryMonitoringEnabled = true` is called
- Check if notifications are being observed
- Run on a physical device for accurate readings

**Charging speed shows "Unknown"?**
- Wait a few seconds for data collection
- Connect/disconnect charger to trigger state change
- Ensure monitoring is active

**Temperature not showing?**
- Temperature requires private APIs or hardware access
- The app uses simulated values for demonstration
- Real values require jailbreak or enterprise certificates

## Requirements

- iOS 14.0+
- Xcode 13.0+
- Swift 5.5+

## Testing

**Simulator Testing**
- Limited functionality in simulator
- Battery level changes can be simulated via Debug menu
- Charging state changes may not work properly

**Physical Device Testing**
- Recommended for accurate testing
- Plug/unplug charger to test charging detection
- Use different chargers (5W, 20W, etc.) to test speed detection

## Future Enhancements

Potential improvements:
- Historical data tracking and graphs
- Battery health degradation over time
- Charging cycle completion notifications
- Widget support for iOS 14+
- Export battery data as CSV
- Compare different chargers
- Battery drain analysis by app

## License

This is a demonstration project. Feel free to use and modify as needed.

## Credits

Design inspired by popular battery testing applications.
Built with SwiftUI and Combine framework.

---

**Note**: Some features like exact battery capacity, temperature, and cycle count may require additional permissions or private APIs not available through the standard iOS SDK.
