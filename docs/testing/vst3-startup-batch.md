# Ableton startup test

Physical acceptance is pending. Use one setup for the whole batch.

## Test setup

- iPhone 16 Pro, covoo 0.1.0/build 2 from revision `663cac2`. The
  [build report](results/ios-2026-11-18.md) identifies the unsigned IPA and
  records the installed-device observation. Confirm the version in About.
- Windows VST3 candidate `build/covoo-vst3-burst-handoff-nov16.zip`, revision
  `9c2ea4c`, SHA-256
  `198466b11ffaeae6fe480b5b02f458d28a97466755c4c0f1692d6198a3926f00`.
  Use the receiver bundled inside the VST3. Follow the
  [quick start](vst3-quick-start.md) for setup when testing resumes.
  On December 22 the installed receiver was replaced with the pinned receiver
  while Live was closed. All 17 installed bundle files match
  `test-manifest.json`. The previous bundle was backed up and hash-checked
  under `build/vst3-startup-rollback-20261222-070229`.
- Use the explicit Windows Wi-Fi interface and the same saved Live project
  throughout. Record the Live version, audio driver, output device, sample
  rate and buffer size. Use one covoo MIDI track with reverb and one armed
  audio track taking its Post FX output. Keep the standalone receiver closed.
  Pair once and save the project with receiver startup enabled.

## Eight attempts

1. For five cold starts, exit Live fully between attempts, then launch Live
   and open the saved project. For three project reopens, close the set by
   opening an empty set, then reopen the saved set without exiting Live.
2. End the previous phone take before each attempt. Check that the receiver
   starts from the saved project. Tap Connect and Stream to PC on the phone.
   Check for a moving source track meter and audible monitoring. Record and
   play a short Post FX clip with audible reverb.
3. Log attempt number and type, time from Stream to PC to meter activity,
   monitoring and Post FX outcome, and any workaround. Pass this setup only
   if all eight work without toggling devices, rescanning or manually
   starting the receiver. The startup timing is an observation. Monitoring
   latency requires a separate measurement.

## If an attempt opens silent

While speaking and before toggling anything, note the phone state and copy the
editor status as text. Use **Recordings** in the editor to find the current run.
Save two copies of its `status.json` a few seconds apart while the take is
active. Check that the snapshot timestamp is advancing. Stop the phone take
normally after collecting the snapshots and retain the matching final receiver
report and `covoo-<session>.plugin.json` if present. Keep QR codes, pairing
files and audio out of shared diagnostics unless separately needed.

| Question | Evidence |
| --- | --- |
| Is phone audio arriving? | `Authenticated datagrams` should rise. Check `Last accepted packet age` and `Last packet peak` while speaking. |
| Is the feeder delivering frames? | Check `VST3 live state`, `VST3 start error` and `VST3 queue drops`. The finalized plug-in report has `sent_host_frames_including_silence`, which may include silence. |
| Is Live calling the processor? | Compare the editor callback frame count across observations and note its last block size or wait/pause message. The plug-in report records `host_clock_frames` and `host_block_frames` when host feedback is available. A single positive count may be historical. |

Incoming packets with no callback progress point toward the Live/processor
startup path. Advancing callbacks with absent feeder output point toward the
bridge or its readiness state. Advancing counters through both stages and a
silent track require checking the signal and Live routing. A missing snapshot
or report leaves that stage unknown.

## Automated preflight

December 14, 2026. Verified the VST ZIP integrity and all 57 manifest hashes.
The bundled receiver passed synthetic authenticated TLS/UDP bridge checks at
44.1, 48 and 96 kHz, including exact dry archives and feeder report assertions.
The local unsigned iOS IPA hash matched the build report. Live startup and
monitoring remain pending.

December 22, 2026. Rechecked all 57 package manifest hashes. The pinned
receiver again passed the synthetic bridge at 44.1, 48 and 96 kHz with exact
dry archives. The installed bundle matches the pinned manifest. The physical
Live attempts are still pending.
