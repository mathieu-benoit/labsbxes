# The sbx CLI in a sandbox

This Labspace runs **inside a Docker Sandbox**, and the sandbox has the Docker Sandboxes CLI, `sbx`, installed. This lab checks how far `sbx` gets from in there.

Click **Run** to send a command to the IDE terminal:

```bash
sbx version
```

The CLI comes from the `docker-sbx` package of the Docker Hardened Images package repository: the sandbox is Debian based, so that is where its package lives.

## What the sandbox can do

`sbx diagnose` checks the installation and the platform:

```bash
sbx diagnose
```

Look at the **Virtualization** line under **PLATFORM**:

- **✓**: the sandbox sees `/dev/kvm`, so `sbx` can start local sandboxes from in here, nested in this one.
- **✗ no hypervisor present**: this sandbox has no nested virtualization, so local sandboxes can't start from in here. Cloud sandboxes still can.

Nested virtualization is off unless this sandbox was created with `sbx run --nested`, an experimental flag that only works on macOS with Apple Silicon M3 or later. On other machines, `--nested` fails with `nested virtualization is not available`.

The **Daemon** line reports `not reachable` until a command needs it: that's expected.
