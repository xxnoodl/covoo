import SwiftUI

@main
struct PhoneMicApp: App {
    @StateObject private var capture = CaptureModel()
    @StateObject private var discovery = ReceiverDiscovery()
    @State private var scanning = false
    private var productName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "covoo"
    }

    private var accent: Color {
        Color(uiColor: .systemTeal)
    }

    private var peakLabel: String {
        guard capture.state.recording, capture.state.frames > 0 else { return "No live input" }
        return String(format: "%.1f dBFS peak", capture.state.peakDB)
    }

    private var meterLevel: Double {
        guard capture.state.recording, capture.state.frames > 0 else { return 0 }
        return min(1, max(0, (Double(capture.state.peakDB) + 60) / 60))
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                List {
                    Section {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Input level", systemImage: "waveform")
                                .font(.headline)
                            ProgressView(value: meterLevel)
                                .tint(capture.state.peakDB >= -1 ? .orange : accent)
                                .accessibilityLabel("Peak input level")
                                .accessibilityValue(peakLabel)
                            Text(peakLabel)
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                            Text(capture.state.status)
                                .font(.subheadline)
                        }
                        .padding(.vertical, 8)
                        .listRowBackground(accent.opacity(0.10))
                        if capture.state.recording {
                            Button("Stop recording", role: .destructive) { capture.stop() }
                                .buttonStyle(.borderless)
                        } else {
                            Button("Stream to PC") { capture.start(streamToPC: true) }
                                .buttonStyle(.borderedProminent)
                                .disabled(capture.requesting || !capture.streamState.connected)
                            Button("Record microphone") { capture.start() }
                                .buttonStyle(.borderless)
                                .disabled(capture.requesting)
                        }
                    }
                    Section("Windows receiver") {
                        HStack {
                            Image(systemName: capture.streamState.connected ? "checkmark.circle.fill" : "circle.dotted")
                                .foregroundStyle(capture.streamState.connected ? accent : Color.secondary)
                                .accessibilityHidden(true)
                            Text(capture.streamState.status)
                                .accessibilityIdentifier("receiver.status")
                        }
                        if capture.streamState.connected {
                            Button("Disconnect") { capture.disconnectReceiver() }
                                .buttonStyle(.borderless)
                                .disabled(capture.state.recording || capture.requesting)
                        } else {
                            Button("Connect") { capture.connectReceiver() }
                                .buttonStyle(.borderless)
                                .disabled(capture.state.recording || capture.requesting)
                        }
                        Button("Scan QR code") { scanning = true }
                            .buttonStyle(.borderless)
                            .accessibilityIdentifier("pairing.scan")
                            .disabled(capture.state.recording || capture.requesting)
                        SecureField("Pairing link from receiver", text: $capture.pairingLink)
                            .accessibilityIdentifier("pairing.link")
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .disabled(capture.state.recording || capture.requesting)
                        Text("Scan the QR here, optionally remember the receiver, then tap Connect.").font(.caption)
                        Toggle("Remember receiver", isOn: Binding(
                            get: { capture.receiverRemembered },
                            set: { capture.setReceiverRemembered($0) }))
                            .toggleStyle(.switch)
                            .accessibilityIdentifier("pairing.remember")
                            .disabled(capture.state.recording || capture.requesting)
                        if let error = capture.pairingSaveError {
                            Text(error).font(.caption)
                                .accessibilityIdentifier("pairing.saveError")
                        }
                        Button("Forget receiver", role: .destructive) { capture.forgetReceiver() }
                            .buttonStyle(.borderless)
                            .accessibilityIdentifier("pairing.forget")
                            .disabled(capture.state.recording || capture.requesting)
                        DisclosureGroup("Receiver options") {
                            Button("Find receivers") { discovery.start() }
                                .buttonStyle(.borderless)
                            Text(discovery.status).font(.caption)
                            ForEach(discovery.names, id: \.self) { Text($0) }
                            Toggle("Packet protection", isOn: $capture.packetProtection)
                                .disabled(capture.streamState.connected || capture.state.recording || capture.requesting)
                            Text("Sends a backup copy to reduce brief audio gaps. Uses about twice the network traffic. Choose before connecting.").font(.caption)
                            Toggle("Low latency", isOn: $capture.lowLatency)
                                .disabled(capture.streamState.connected || capture.state.recording || capture.requesting)
                            Text("Experimental. Use with the fast PC receiver. May increase battery use or audio dropouts.").font(.caption)
                        }
                    }
                    Section("Connection details") {
                        DisclosureGroup("Network diagnostics") {
                            LabeledContent("Receiver", value: capture.streamState.receiver)
                            LabeledContent("Transport", value: capture.streamState.transport)
                            LabeledContent("Control path", value: capture.streamState.controlPath)
                            LabeledContent("Last audio path", value: capture.streamState.audioPath)
                            Text("OS-reported interfaces. A wired label alone does not verify USB transport.").font(.caption)
                            LabeledContent("Session", value: String(format: "%.0f s", capture.streamState.sessionSeconds))
                            LabeledContent("Control RTT", value: capture.streamState.rttMS.map { String(format: "%.2f ms", $0) } ?? "Not measured")
                            LabeledContent("Sent packets", value: "\(capture.streamState.packets)")
                            LabeledContent("Backup packets", value: "\(capture.streamState.redundantPackets)")
                            LabeledContent("Skipped backups", value: "\(capture.streamState.skippedCopies)")
                            LabeledContent("Network queue drops", value: "\(capture.streamState.droppedFrames) frames")
                            LabeledContent("Send errors", value: "\(capture.streamState.sendErrors)")
                            LabeledContent("Reconnects", value: "\(capture.streamState.reconnects)")
                        }
                    }
                    Section("Recordings") {
                        Toggle("Save", isOn: $capture.keepRecordingOnPhone)
                            .disabled(capture.state.recording || capture.requesting)
                        Text("Streaming takes are discarded from this phone after stopping unless enabled. PC and DAW copies are separate. Local-only recordings are kept.").font(.caption)
                        if !capture.state.files.isEmpty {
                            ShareLink(items: capture.state.files) { Text("Share recording and report") }
                                .disabled(capture.requesting)
                        }
                    }
                    Section("Audio") {
                        LabeledContent("Input", value: capture.state.input)
                        LabeledContent("Actual rate", value: capture.state.sampleRate > 0 ? String(format: "%.0f Hz", capture.state.sampleRate) : "Not queried")
                        LabeledContent("Actual I/O buffer", value: capture.state.bufferMS > 0 ? String(format: "%.2f ms", capture.state.bufferMS) : "Not queried")
                        LabeledContent("PCM", value: "Mono Float32 WAV")
                        LabeledContent("RMS", value: capture.state.frames > 0 ? String(format: "%.1f dBFS", capture.state.rmsDB) : "No samples")
                        LabeledContent("Peak", value: capture.state.frames > 0 ? String(format: "%.1f dBFS", capture.state.peakDB) : "No samples")
                        Text("Device format: \(capture.state.deviceFormat)").font(.caption)
                        LabeledContent("Phone monitoring", value: capture.state.monitorStatus)
                    }
                    Section("Listen on phone") {
                        Toggle("Listen on phone", isOn: $capture.localMonitor)
                            .disabled(capture.state.recording || capture.requesting)
                        Text("Experimental dry monitoring through wired phone headphones. Choose before recording. Start with low phone volume.").font(.caption)
                        if capture.localMonitor {
                            Toggle("Mute", isOn: $capture.monitorMuted)
                                .onChange(of: capture.monitorMuted) { _, _ in capture.updateMonitorLevel() }
                            Slider(value: $capture.monitorGain, in: 0...1)
                                .accessibilityLabel("Phone monitoring volume")
                                .onChange(of: capture.monitorGain) { _, _ in capture.updateMonitorLevel() }
                            LabeledContent("Volume", value: String(format: "%.0f%%", capture.monitorGain * 100))
                            Text("Volume and mute affect only these headphones. Your saved and streamed audio stays unchanged. Route changes pause listening; restart the take after checking the headphones.").font(.caption)
                            Text("Bluetooth can add significant delay and is not enabled here. Using wired headphones and Lightning USB together requires compatible hardware; it is not verified.").font(.caption)
                            LabeledContent("Phone output", value: capture.state.monitorOutput)
                        }
                    }
                    Section("Capture diagnostics") {
                        LabeledContent("Written frames", value: "\(capture.state.frames)")
                        LabeledContent("Callbacks", value: "\(capture.state.callbacks)")
                        LabeledContent("Dropped frames", value: "\(capture.state.droppedFrames)")
                        LabeledContent("Queue blocks", value: "\(capture.state.queueBlocks) / 64")
                        LabeledContent("Queue high water", value: "\(capture.state.highWater)")
                        LabeledContent("Render errors", value: "\(capture.state.renderErrors)")
                        LabeledContent("Discontinuities", value: "\(capture.state.discontinuities)")
                        LabeledContent("Max callback work", value: capture.state.callbacks > 0 ? String(format: "%.3f ms", capture.state.maxCallbackMS) : "Not measured")
                        Text("Callback work is software timing, not input latency.")
                        Text("Recording can continue with the screen locked. Calls and audio interruptions can still stop a take.")
                        Text("The PC saves a WAV. The DAW can monitor through the selected Windows audio route.")
                    }
                    Section("About") {
                        LabeledContent("App version", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown")
                        LabeledContent("App build", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "Unknown")
                        LabeledContent("iOS", value: ProcessInfo.processInfo.operatingSystemVersionString)
                    }
                }
                .listStyle(.insetGrouped)
                .tint(accent)
                .navigationTitle(productName)
                .navigationBarTitleDisplayMode(.inline)
                .onOpenURL { capture.acceptPairingURL($0) }
                .sheet(isPresented: $scanning) { PairingScanner { capture.acceptPairingURL($0) } }
            }
        }
    }
}
