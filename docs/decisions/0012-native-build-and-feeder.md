# Native build environment and feeder boundary

Status: proposed November 19; build and deployment not verified.

## Build-only candidate

Use an isolated Windows build environment with the Microsoft EWDK 28000.2526
distribution. Microsoft currently pairs that kit family with VS 2026; the EWDK
includes its own compiler/build tools, SDK and WDK. Do not assume the existing
local VS 18.6 plus SDK 26100 is this environment. Before compilation, retain the
download URL, published version, ISO hash and observed compiler/SDK/WDK versions
in a build manifest. The local ISO size and SHA-256 are recorded in
[EWDK acquisition](../milestones/ewdk-acquisition.md).

Initial workflow is manual and build-only. It must compile the capture project,
retain compiler output and unsigned artifacts, and fail on missing prerequisites.
No device install, signing, certificate trust, boot/security setting change or
deployment step belongs in that workflow. A header probe or sample build cannot
be reported as a covoo endpoint build. No workflow is enabled before an actual
project and a validated toolchain exist.

## Feeder boundary candidate

Keep receiver networking, authentication, reorder, ASRC and archive writing in
user mode. Keep endpoint consumption and bounded ingress validation in kernel
mode. The ingress generation counter is not authorization.

Do not expose a writable device to all interactive users or choose LocalSystem
merely to simplify access. A future installer must provision a dedicated feeder
identity and device ACL permitting only that identity plus required system
administration. The app-to-feeder channel must authorize the requesting user,
reject remote clients and bind one active producer to its handle and epoch.
AppContainer/service-SID feasibility and deployment choice remain open; a
same-user SID alone does not distinguish the feeder from other same-user apps.

Handle cleanup invalidates its epoch, flushes queued voice and relinquishes
ownership. Stop/restart must require fresh ownership and prime new audio.
Full queues reject whole blocks with explicit accounting, never overwrite unread
frames. Invalid lengths, nonfinite PCM, overflow, wrong epoch or source position
are rejected before publication. Capture callbacks may not wait for the feeder.

## Exit evidence

Before implementation claims: reproducible pinned build environment, reviewed
identity/ACL design and actual driver compilation. Before installation: rollback,
isolated target, signing plan and explicit user approval. Before native acceptance:
real enumeration/capture, lifecycle/fault checks and controlled audio comparison.

Sources checked November 19:
- https://learn.microsoft.com/windows-hardware/drivers/download-the-wdk
- https://learn.microsoft.com/windows-hardware/drivers/other-wdk-downloads
- https://learn.microsoft.com/en-us/windows-hardware/drivers/install-the-wdk-using-nuget

The NuGet documentation also describes project-scoped WDK/SDK dependencies, but
still requires compatible VS integration. It does not make the current SDK-only
installation a verified driver environment.
