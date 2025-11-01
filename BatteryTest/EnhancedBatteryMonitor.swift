import UIKit
import Combine

// --------------------------------------------------------------------------------
// WARNING:
// This code uses private, undocumented IOKit APIs loaded at RUNTIME.
// This is the only way to bypass linker errors on physical devices.
//
// THIS WILL GET YOUR APP REJECTED FROM THE APP STORE.
// --------------------------------------------------------------------------------

// MARK: - IOKit Function Loader (with Robust Error Checking)
private final class IOKit {
    
    // Define the function signatures we want to load
    typealias IOPSCopyPowerSourcesInfoFunction = @convention(c) () -> CFTypeRef?
    typealias IOPSGetPowerSourcesListFunction = @convention(c) (CFTypeRef) -> CFArray?
    typealias IOPSGetPowerSourceDescriptionFunction = @convention(c) (CFTypeRef, CFTypeRef) -> CFDictionary?

    // Pointers to hold the loaded functions
    static var IOPSCopyPowerSourcesInfo: IOPSCopyPowerSourcesInfoFunction?
    static var IOPSGetPowerSourcesList: IOPSGetPowerSourcesListFunction?
    static var IOPSGetPowerSourceDescription: IOPSGetPowerSourceDescriptionFunction?

    // A token to ensure we only load the functions once
    private static var loadOnce: () = {
        // Path to the IOKit framework binary
        let iokitPath = "/System/Library/Frameworks/IOKit.framework/IOKit"
        
        // Open the framework as a dynamic library
        guard let handle = dlopen(iokitPath, RTLD_NOW) else {
            // If dlopen fails, print the specific error
            if let error = dlerror() {
                print("BatteryMonitor Error: dlopen failed - \(String(cString: error))")
            } else {
                print("BatteryMonitor Error: dlopen failed to open IOKit.framework for an unknown reason.")
            }
            return
        }
        
        print("BatteryMonitor: IOKit.framework opened successfully.")

        // --- Load IOPSCopyPowerSourcesInfo ---
        let copyPowerSourcesInfoSymbol = dlsym(handle, "IOPSCopyPowerSourcesInfo")
        if copyPowerSourcesInfoSymbol != nil {
            IOPSCopyPowerSourcesInfo = unsafeBitCast(copyPowerSourcesInfoSymbol, to: IOPSCopyPowerSourcesInfoFunction.self)
            print("BatteryMonitor: Successfully loaded IOPSCopyPowerSourcesInfo.")
        } else {
            print("BatteryMonitor Error: dlsym failed to find IOPSCopyPowerSourcesInfo.")
        }

        // --- Load IOPSGetPowerSourcesList ---
        let getPowerSourcesListSymbol = dlsym(handle, "IOPSGetPowerSourcesList")
        if getPowerSourcesListSymbol != nil {
            IOPSGetPowerSourcesList = unsafeBitCast(getPowerSourcesListSymbol, to: IOPSGetPowerSourcesListFunction.self)
            print("BatteryMonitor: Successfully loaded IOPSGetPowerSourcesList.")
        } else {
            print("BatteryMonitor Error: dlsym failed to find IOPSGetPowerSourcesList.")
        }
        
        // --- Load IOPSGetPowerSourceDescription ---
        let getPowerSourceDescriptionSymbol = dlsym(handle, "IOPSGetPowerSourceDescription")
        if getPowerSourceDescriptionSymbol != nil {
            IOPSGetPowerSourceDescription = unsafeBitCast(getPowerSourceDescriptionSymbol, to: IOPSGetPowerSourceDescriptionFunction.self)
            print("BatteryMonitor: Successfully loaded IOPSGetPowerSourceDescription.")
        } else {
            print("BatteryMonitor Error: dlsym failed to find IOPSGetPowerSourceDescription.")
        }
    }()
    
    // Call this method to trigger the lazy-loading process
    static func initialize() {
        _ = IOKit.loadOnce
    }
}


// MARK: - Battery Info Model
struct BatteryInfo {
    var level: Float // 0.0 to 1.0 (from UIDevice)
    var state: UIDevice.BatteryState // (from UIDevice)
    
    // --- Data from IOKit ---
    var isCharging: Bool
    var batteryHealth: String // Calculated from max/design capacity
    var voltage: Double? // Volts
    var temperature: Double? // Degrees Celsius
    var designCapacity: Int? // mAh (Original factory capacity)
    var maxCapacity: Int? // mAh (Current full-charge capacity)
    var currentCapacity: Int? // mAh (Current charge)
    var cycleCount: Int?
    var chargingSpeed: ChargingSpeed
    var chargingCurrent: Int? // mA (positive = charging, negative = discharging)
    var powerUsage: Double? // Watts (V * A)
    
    enum ChargingSpeed {
        case notCharging, slow, normal, fast, discharging, unknown
        var speedText: String {
            switch self {
            case .notCharging: return "Not Charging"
            case .slow: return "Slow Charge"
            case .normal: return "Normal Charge"
            case .fast: return "Fast Charge"
            case .discharging: return "Discharging"
            case .unknown: return "Unknown"
            }
        }
    }
}

// MARK: - Battery Monitor
class BatteryMonitor: ObservableObject {
    @Published var batteryInfo: BatteryInfo
    @Published var isMonitoring: Bool = false
    
    private var timer: Timer?
    
    init() {
        // Trigger the one-time loading of IOKit functions
        IOKit.initialize()
        
        UIDevice.current.isBatteryMonitoringEnabled = true
        
        let device = UIDevice.current
        self.batteryInfo = BatteryInfo(
            level: device.batteryLevel, state: device.batteryState, isCharging: device.batteryState == .charging || device.batteryState == .full,
            batteryHealth: "Unknown", voltage: nil, temperature: nil, designCapacity: nil, maxCapacity: nil,
            currentCapacity: nil, cycleCount: nil, chargingSpeed: .unknown, chargingCurrent: nil, powerUsage: nil
        )
        
        setupBatteryNotifications()
        updateBatteryInfo()
    }
    
    private func setupBatteryNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(batteryStateChanged), name: UIDevice.batteryLevelDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(batteryStateChanged), name: UIDevice.batteryStateDidChangeNotification, object: nil)
    }
    
    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true
        updateBatteryInfo()
        timer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in self?.updateBatteryInfo() }
    }
    
    func stopMonitoring() {
        isMonitoring = false
        timer?.invalidate()
        timer = nil
    }
    
    // MARK: - Get IOKit Data (The Private API)
    private func getIOKitBatteryData() -> [String: Any]? {
           // We only need these two functions now
           guard let copyPowerSourcesInfo = IOKit.IOPSCopyPowerSourcesInfo,
                 let getPowerSourceDescription = IOKit.IOPSGetPowerSourceDescription else {
               // This check will now pass, because both of these functions are loading correctly
               print("BatteryMonitor: IOKit functions not loaded.")
               return nil
           }

           // Get the blob of power source information
           guard let snapshot = copyPowerSourcesInfo() else {
               print("BatteryMonitor: Failed to get power sources info")
               return nil
           }
           
           // --- THE WORKAROUND ---
           // Since IOPSGetPowerSourcesList is missing, we assume the snapshot itself
           // can be cast to the array of power sources.
           guard let sources = snapshot as? [CFTypeRef] else {
               print("BatteryMonitor Error: Could not cast power source info to an array.")
               return nil
           }
           
           // Find the internal battery from the list
          for source in sources {
                   guard let description = getPowerSourceDescription(snapshot, source) as? [String: Any] else {
                       continue
                   }
                   
                   // --- ADD THESE TWO LINES FOR DEBUGGING ---
                   print("--- Found Power Source Dictionary ---")
                   print(description as NSDictionary)
                   // -----------------------------------------
                   
//                   if description[kIOPSPowerSourceTypeKey as String] as? String == kIOPSInternalBatteryType as String {
//                       // Found it!
//                       return description
//                   }
               }
           
           print("BatteryMonitor: Could not find internal battery")
           return nil
       }


    
    // MARK: - Update Battery Info
    @objc private func updateBatteryInfo() {
        let device = UIDevice.current
        let currentLevel = device.batteryLevel
        let currentState = device.batteryState
        
        guard let data = getIOKitBatteryData() else {
            self.batteryInfo.level = currentLevel
            self.batteryInfo.state = currentState
            self.batteryInfo.isCharging = (currentState == .charging || currentState == .full)
            return
        }
        
        let isCharging = data[kIOPSIsChargingKey as String] as? Bool ?? false
        let voltage = (data[kIOPSVoltageKey as String] as? Int).map { Double($0) / 1000.0 }
        let temperature = (data[kIOPSTemperatureKey as String] as? Int).map { Double($0) / 100.0 }
        let designCapacity = data[kIOPSDesignCapacityKey as String] as? Int
        let maxCapacity = data[kIOPSMaxCapacityKey as String] as? Int
        let currentCapacity = data[kIOPSCurrentCapacityKey as String] as? Int
//        let cycleCount = data[kIOPSCycleCountKey as String] as? Int
//        let chargingCurrent = data[kIOPSAmperageKey as String] as? Int
//        
        let batteryHealth = calculateBatteryHealth(designCapacity: designCapacity, maxCapacity: maxCapacity)
//        let chargingSpeed = calculateChargingSpeed(current: chargingCurrent, isCharging: isCharging)
//        let powerUsage = calculatePowerUsage(voltage: voltage, current: chargingCurrent)
        
//        self.batteryInfo = BatteryInfo(
//            level: currentLevel, state: currentState, isCharging: isCharging, batteryHealth: batteryHealth,
//            voltage: voltage, temperature: temperature, designCapacity: designCapacity, maxCapacity: maxCapacity,
//            currentCapacity: currentCapacity,
////            cycleCount: cycleCount,
////            chargingSpeed: chargingSpeed,
////            chargingCurrent: chargingCurrent,
////            powerUsage: powerUsage
//        )
    }
    
    private func calculateChargingSpeed(current: Int?, isCharging: Bool) -> BatteryInfo.ChargingSpeed {
        guard isCharging, let current = current else {
            if let current = current, current < 0 { return .discharging }
            return .notCharging
        }
        switch current {
        case 0: return .notCharging
        case 1...450: return .slow
        case 451...1800: return .normal
        case 1801...: return .fast
        default: return .unknown
        }
    }
    
    private func calculatePowerUsage(voltage: Double?, current: Int?) -> Double? {
        guard let voltage = voltage, let current = current else { return nil }
        return voltage * (Double(current) / 1000.0)
    }
    
    private func calculateBatteryHealth(designCapacity: Int?, maxCapacity: Int?) -> String {
        guard let designCap = designCapacity, let maxCap = maxCapacity, designCap > 0 else { return "Unknown" }
        let healthPercent = (Double(maxCap) / Double(designCap)) * 100
        let percentString = String(format: "%.0f%%", healthPercent)
        switch healthPercent {
        case 95...: return "Excellent (\(percentString))"
        case 90..<95: return "Good (\(percentString))"
        case 80..<90: return "Fair (\(percentString))"
        default: return "Poor (\(percentString))"
        }
    }
    
    @objc private func batteryStateChanged() {
        updateBatteryInfo()
    }
    
    deinit {
        stopMonitoring()
        NotificationCenter.default.removeObserver(self)
    }
}
