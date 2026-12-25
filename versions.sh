# Everything the build takes from outside, pinned.
HPENGINE_URL=https://github.com/artemnikonov/hpengine.git
HPENGINE_COMMIT=c8d8ab9f9ac60433b11e67fc790f216d8f0e4d00   # v1.5.0
# .NET SDK 11.0.101. NuGet packages (ppy.SDL3-CS and its native SDL3) are pinned by HPEngine.csproj.
DOTNET_IMAGE=mcr.microsoft.com/dotnet/sdk@sha256:d50f6bd1a60bcc7a16eb0ea542e5663a7ddba5308a35f106c53e5c4465873831
