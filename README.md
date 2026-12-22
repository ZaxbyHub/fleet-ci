# fleet-ci

Reusable Windows container job for GitHub-hosted `windows-2022`. Pin `.github/workflows/windows.yml` by full commit SHA in a `jobs.<job>.uses` caller on pull requests and default branch pushes. Grant only `contents: read`. No secrets are required.

- `base`: LTSC 2022 image reference with tag and SHA-256 digest.
- `floor`: positive integer minimum pass count from complete test discovery.

The caller supplies `ci/Dockerfile` with `ARG BASE_IMAGE` and a single `FROM ${BASE_IMAGE}`. Build from repository root with locked dependencies and exclude secrets from the build context. Grant ContainerUser write access to `C:\results`. Run the full suite as the image default command, propagate its exit and write `C:\results\fleet-result.json` from its actual report. Numeric `passed` and `skipped` fields are required. Zero skips permitted. The caller must enforce suite membership and fail on unexpected exclusions or failures.

The job clears preloaded images and build cache on a fresh hosted VM, pulls the pinned base, builds without cache, and runs under process isolation. It does not run on self-hosted machines. Windows process isolation is not an independent security boundary. Only run reviewed inputs on disposable hosts.
