import SwiftUI

struct BatteryTestView: View {
    @StateObject private var batteryMonitor = BatteryMonitor()
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "1a4d5c"), Color(hex: "2d6a7a")]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                Text("BATTERY & CHARGER TEST")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 20)
                
                // Top Section - Battery Icon and Speedometer
                HStack(spacing: 30) {
                    // Battery Icon with Level
                    batteryIconView
                    
                    // Speedometer Gauge
                    speedometerView
                }
                .padding(.horizontal)
                
                // Battery Information Card
                batteryInfoCard
                
                // Rate Us Button
                Button(action: {
                    // Rate action
                }) {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text("RATE US!")
                            .fontWeight(.bold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.orange, Color.yellow]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(10)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 20)
                
                Spacer()
            }
        }
        .onAppear {
            batteryMonitor.startMonitoring()
        }
        .onDisappear {
            batteryMonitor.stopMonitoring()
        }
    }
    
    // MARK: - Battery Icon View
    private var batteryIconView: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .bottom) {
                // Battery outline
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white, lineWidth: 3)
                        .frame(width: 70, height: 110)
                    
                    // Battery terminal
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white)
                        .frame(width: 30, height: 8)
                        .offset(y: -59)
                    
                    // Battery level gradient
                    VStack(spacing: 0) {
                        Spacer()
                        
                        LinearGradient(
                            gradient: Gradient(colors: batteryGradientColors),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 110 * CGFloat(batteryMonitor.batteryInfo.level))
                        .cornerRadius(5)
                        .padding(5)
                    }
                    .frame(width: 70, height: 110)
                    .clipped()
                }
                
                // Battery segments overlay
                VStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { index in
                        Rectangle()
                            .fill(Color.white.opacity(0.3))
                            .frame(height: 1)
                    }
                }
                .frame(width: 60, height: 90)
                .offset(y: -5)
            }
            
            Text("\(Int(batteryMonitor.batteryInfo.level * 100)) %")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
        }
    }
    
    // MARK: - Speedometer View
    private var speedometerView: some View {
        ZStack {
            // Outer circle
            Circle()
                .stroke(Color.white.opacity(0.3), lineWidth: 8)
                .frame(width: 120, height: 120)
            
            // Speedometer arc
            Circle()
                .trim(from: 0, to: 0.75)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [.red, .yellow, .green]),
                        center: .center,
                        startAngle: .degrees(135),
                        endAngle: .degrees(405)
                    ),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .frame(width: 120, height: 120)
                .rotationEffect(.degrees(135))
            
            // Inner content
            VStack(spacing: 4) {
                // Speed indicator
                Text("\(getChargingSpeed())")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                
                // Max label
                Text("← MAH →")
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.7))
                
                // User name or brand
                Text("Akransh")
                    .font(.system(size: 12))
                    .foregroundColor(.green)
                
                // Charging status
                Text(getChargingStatusText())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(5)
            }
        }
    }
    
    // MARK: - Battery Info Card
    private var batteryInfoCard: some View {
        VStack(spacing: 0) {
            // Header section
            VStack(spacing: 8) {
                HStack {
                    Text("Battery health:")
                        .foregroundColor(Color(hex: "4a90e2"))
                    Spacer()
                    Text(batteryMonitor.batteryInfo.batteryHealth)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                }
                
                HStack {
                    Text("Charger Quality:")
                        .foregroundColor(Color(hex: "4a90e2"))
                    Spacer()
                    Text(getChargerQualityText())
                        .font(.system(size: 12))
                        .foregroundColor(.green)
                }
            }
            .padding()
            .background(Color.white)
            
            Divider()
            
            // Details grid
            VStack(spacing: 12) {
                detailRow(
                    leftTitle: "Plug status:",
                    leftValue: batteryMonitor.batteryInfo.isCharging ? "🔌 Plugged AC" : "❌ Unplugged",
                    rightTitle: "Battery level:",
                    rightValue: "\(Int(batteryMonitor.batteryInfo.level * 100)) %"
                )
                
                detailRow(
                    leftTitle: "Technology:",
                    leftValue: "Li-poly",
                    rightTitle: "Voltage:",
                    rightValue: String(format: "%.1f Volts", batteryMonitor.batteryInfo.voltage ?? 3.8)
                )
                
                detailRow(
                    leftTitle: "Temp:",
                    leftValue: getTemperatureText(),
                    rightTitle: "Current avg:",
                    rightValue: getCurrentAvg()
                )
                
                detailRow(
                    leftTitle: "Current now:",
                    leftValue: getCurrentNow(),
                    rightTitle: "Charger amps:",
                    rightValue: "N/D"
                )
            }
            .padding()
            .background(Color.white)
        }
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
        .padding(.horizontal, 20)
    }
    
    // MARK: - Detail Row
    private func detailRow(leftTitle: String, leftValue: String, rightTitle: String, rightValue: String) -> some View {
        HStack(spacing: 20) {
            // Left side
            VStack(alignment: .leading, spacing: 4) {
                Text(leftTitle)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "4a90e2"))
                Text(leftValue)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Right side
            VStack(alignment: .leading, spacing: 4) {
                Text(rightTitle)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "4a90e2"))
                Text(rightValue)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    // MARK: - Helper Methods
    private var batteryGradientColors: [Color] {
        let level = batteryMonitor.batteryInfo.level
        if level > 0.5 {
            return [.green, .yellow]
        } else if level > 0.2 {
            return [.yellow, .orange]
        } else {
            return [.orange, .red]
        }
    }
    
    private func getChargingSpeed() -> String {
        if !batteryMonitor.batteryInfo.isCharging {
            return "0"
        }
        
        switch batteryMonitor.batteryInfo.chargingSpeed {
        case .fast:
            return "1500"
        case .normal:
            return "1000"
        case .slow:
            return "500"
        default:
            return "0"
        }
    }
    
    private func getChargingStatusText() -> String {
        if !batteryMonitor.batteryInfo.isCharging {
            return "NOT CHARGING"
        }
        
        switch batteryMonitor.batteryInfo.chargingSpeed {
        case .fast:
            return "CHARGING FAST"
        case .normal:
            return "CHARGING NORMAL"
        case .slow:
            return "CHARGING SLOW"
        default:
            return "CHARGING"
        }
    }
    
    private func getChargerQualityText() -> String {
        if !batteryMonitor.batteryInfo.isCharging {
            return "Not charging"
        }
        
        let speed = getChargingSpeed()
        return "Charging at +\(speed) mAh"
    }
    
    private func getTemperatureText() -> String {
        if let temp = batteryMonitor.batteryInfo.temperature {
            return String(format: "%.0f °C", temp)
        }
        return "N/D"
    }
    
    private func getCurrentAvg() -> String {
        return "0 mAh"
    }
    
    private func getCurrentNow() -> String {
        if batteryMonitor.batteryInfo.isCharging {
            let speed = getChargingSpeed()
            return "\(speed) mAh"
        }
        return "0 mAh"
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    BatteryTestView()
}
