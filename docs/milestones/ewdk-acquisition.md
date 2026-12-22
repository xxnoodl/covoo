# EWDK acquisition

The official ISO download began November 19. On December 22 the local file
matched the expected 19,560,370,176 bytes.

Local SHA-256:
`cc193f9c38930f56b12bd9c17f9ff62472b0733c3f33fa2a6b90ffec16fbd3d6`.

Source page: https://learn.microsoft.com/windows-hardware/drivers/download-the-wdk
License/download page:
https://learn.microsoft.com/en-us/legal/windows/hardware/enterprise-wdk-license-2026
Official download redirect: https://go.microsoft.com/fwlink/?LinkId=2388321
Resolved URL:
https://download.microsoft.com/download/42228203-843f-451a-ad05-6d00871ce61f/EWDK_br_release_svc_prod1_28000_261009-2239.iso

HTTP HEAD returned 200, Content-Length 19560370176 bytes, Last-Modified
November 9, 2026. Local destination:
build/EWDK_br_release_svc_prod1_28000_261009-2239.iso.
Transfer supports resume. Partial file presence does not establish integrity.

The local SHA-256 identifies the acquired artifact. Publisher authenticity
still needs separate evidence.

December 22 read-only ISO inspection found image version
`br_release_svc_prod1.28000.3231`, bundled Visual Studio 18.8.3, and
MSVC `14.51.36231`. The Windows Kits `10.0.28000.0` layout contains
`ntddk.h`, `portcls.h`, the x64 `ntoskrnl.lib` and `portcls.lib`, and
`WindowsDriver.Common.targets`. These are ISO contents. Compiler execution
and driver compilation remain unverified.

Next, validate the bundled environment with a build-only x64 WDK smoke test
and record its results. No ISO mount, bundled tool execution, driver
installation or Windows security change occurred.
