# Native microphone readiness

November 19 read-only local inventory:
build/native-prerequisites-2026-11-19.json.

Registered Visual Studio Build Tools is 2026, version 18.6.11819.183.
The checked Windows Kits root contains SDK 10.0.26100.0 user-mode headers
and libraries, but lacks ntddk.h, portcls.h, ntoskrnl.lib, portcls.lib and
WindowsDriver.Common.targets at the versioned paths checked by the script.
No kernel layout candidate was found. This does not search every possible
custom/EWDK/NuGet location or establish current Microsoft toolchain support.

No driver build, tool installation, endpoint installation, signing or Windows
security change was performed. Native microphone integration remains blocked
locally by build prerequisites and the unresolved feeder identity/deployment
design in ADR 0006. The existing ingress codec/model is not a microphone driver.

Next native work: verify and select a compatible pinned build toolchain for an
isolated build-only environment; settle feeder identity and ingress permissions;
then implement/compile the minimal capture endpoint and feeder. Prepare rollback
before requesting any physical driver installation. Keep existing VST/endpoint
routing available. No physical native acceptance is claimed.

Separately, user confirms the updated iOS/Live workflow started without device
toggles. This accepts one startup observation, not repeated cold starts or
long stability. See testing/results/ios-2026-11-18.md.
