import SwiftUI

struct ContentView: View {
    @State private var manager = TrainingManager()
    @State private var showSettings = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                Spacer()
                
                // Current Direction Display
                ZStack {
                    Circle()
                        .fill(manager.isRunning ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 250, height: 250)
                    
                    if let direction = manager.currentDirection {
                        Text(direction.rawValue)
                            .font(.system(size: 80, weight: .bold))
                            .foregroundStyle(.primary)
                            .transition(.scale.combined(with: .opacity))
                            .id(direction)
                    } else {
                        Text("准备")
                            .font(.system(size: 40, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
                .animation(.spring(duration: 0.3), value: manager.currentDirection)
                
                // Stats
                if manager.isRunning || manager.elapsedSeconds > 0 {
                    VStack(spacing: 8) {
                        Text(timeString(manager.remainingSeconds))
                            .font(.system(size: 48, weight: .light, design: .monospaced))
                        
                        Text("已完成 \(manager.directionsCount) 个方向")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                // Control Buttons
                HStack(spacing: 30) {
                    if manager.isRunning {
                        Button {
                            manager.pause()
                        } label: {
                            Image(systemName: "pause.fill")
                                .font(.title)
                                .frame(width: 70, height: 70)
                                .background(Color.orange)
                                .foregroundStyle(.white)
                                .clipShape(Circle())
                        }
                        
                        Button {
                            manager.stop()
                        } label: {
                            Image(systemName: "stop.fill")
                                .font(.title)
                                .frame(width: 70, height: 70)
                                .background(Color.red)
                                .foregroundStyle(.white)
                                .clipShape(Circle())
                        }
                    } else if manager.elapsedSeconds > 0 && manager.remainingSeconds > 0 {
                        Button {
                            manager.resume()
                        } label: {
                            Image(systemName: "play.fill")
                                .font(.title)
                                .frame(width: 70, height: 70)
                                .background(Color.green)
                                .foregroundStyle(.white)
                                .clipShape(Circle())
                        }
                        
                        Button {
                            manager.stop()
                        } label: {
                            Image(systemName: "stop.fill")
                                .font(.title)
                                .frame(width: 70, height: 70)
                                .background(Color.red)
                                .foregroundStyle(.white)
                                .clipShape(Circle())
                        }
                    } else {
                        Button {
                            manager.start()
                        } label: {
                            Image(systemName: "play.fill")
                                .font(.largeTitle)
                                .frame(width: 100, height: 100)
                                .background(Color.green)
                                .foregroundStyle(.white)
                                .clipShape(Circle())
                        }
                    }
                }
                .padding(.bottom, 50)
            }
            .navigationTitle("步伐训练")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .disabled(manager.isRunning)
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(manager: manager)
            }
        }
    }
    
    private func timeString(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

struct SettingsView: View {
    @Bindable var manager: TrainingManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("时间设置") {
                    VStack(alignment: .leading) {
                        Text("方向间隔: \(String(format: "%.1f", manager.intervalSeconds)) 秒")
                        Slider(value: $manager.intervalSeconds, in: 0.5...5.0, step: 0.5)
                    }
                    
                    Picker("训练时长", selection: $manager.totalDurationMinutes) {
                        Text("1 分钟").tag(1)
                        Text("3 分钟").tag(3)
                        Text("5 分钟").tag(5)
                        Text("10 分钟").tag(10)
                        Text("15 分钟").tag(15)
                    }
                }
                
                Section("方向设置") {
                    Toggle("使用 8 方向", isOn: $manager.useExtendedDirections)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("当前方向：")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 8) {
                            ForEach(manager.availableDirections) { direction in
                                Text(direction.rawValue)
                                    .font(.headline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
