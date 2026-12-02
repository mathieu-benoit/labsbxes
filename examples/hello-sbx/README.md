# Hello sbx in sbx

`ghcr.io/mathieu-benoit/labsbxes/hello-sbx` (kit set, ready to run) and `ghcr.io/mathieu-benoit/labsbxes/hello-sbx-mixin` (content kit)

A minimal lab, packaged as a content kit for the [Labspace kit](../../kit), that checks the Docker Sandboxes CLI works **inside** a Docker Sandbox: `sbx version` and `sbx diagnose`, `sbx login`, then a sandbox started from the sandbox, in the cloud or, where the machine allows nested virtualization, nested on it.

The lab is instructions only, with no project. The kit also carries the `sbx` CLI: the `shell` kits are Debian (Docker Hardened Images), so it comes from the `docker-sbx` package of the DHI package repository. `get.docker.com` sets up Ubuntu repositories instead, where `apt install docker-sbx` can't find the package.

## Run it

Allow the registry namespace once (by default `sbx` only installs kits from `docker.io/` and `dhi.io/`):

```bash
sbx settings set kit.allowedSources '["docker.io/","dhi.io/","ghcr.io/mathieu-benoit/"]'
```

Start from a dedicated, empty folder, never from your home directory: the folder you start in is mounted into the sandbox.

```bash
mkdir -p ~/sbx-lab && cd ~/sbx-lab
```

```bash
sbx run shell --kit ghcr.io/mathieu-benoit/labsbxes/labspace:0.1.14 --kit ghcr.io/mathieu-benoit/labsbxes/hello-sbx-mixin:0.1.14 -p 8085:8085 --name hello-sbx
```

Or, as a single reference, its kit set (`ghcr.io/mathieu-benoit/labsbxes/hello-sbx`), which merges the `shell` sandbox, the Labspace kit and this kit into one workload:

```bash
sbx run ghcr.io/mathieu-benoit/labsbxes/hello-sbx:0.1.14 -p 8085:8085 --name hello-sbx
```

Then run `sbx port ls hello-sbx` and open `http://127.0.0.1:<HOST PORT>/`, with the host port listed for sandbox port 3030, or add `-p 3030:3030` to open http://localhost:3030.

On a Mac with Apple Silicon M3 or later, add `--nested` right after `sbx run` to try the lab's nested local sandbox too, for example `sbx run --nested shell --kit ...`. It's experimental, hidden from `sbx run --help`, and needs the `platform.allowExperimentalFeatures` setting, which is on by default. On any other machine it fails with `nested virtualization is not available`; leave it out, and the rest of the lab still works.

## What's inside

| Section | |
|---|---|
| The sbx CLI in a sandbox | `sbx version`, and `sbx diagnose` to see whether the sandbox has `/dev/kvm` for nested sandboxes |
| Sign in | `sbx login` from the sandbox, a sign-in of its own |
| A sandbox from a sandbox | A cloud sandbox (`sbx --cloud run`, `exec`, `rm`), and a nested local one when the lab's sandbox was started with `--nested` |

Local sandboxes need a hypervisor. Inside a sandbox there is one only if the sandbox was created with `sbx run --nested`, on macOS Apple Silicon M3+; otherwise `sbx diagnose` reports `no hypervisor present`, and only cloud sandboxes start. Cloud sandboxes are billed to the account signed in.

## Source

- [labspace/](labspace): the lab's instructions, in the labspace-infra layout
- [hello-sbx.yaml](hello-sbx.yaml): the descriptor, a mixin that `requires` the Labspace kit and `provides` `labspace-content`. Its `sbxVersion` arg pins the `docker-sbx` package version, and its network policy allows Docker sign-in and the Cloud Sandboxes API, which the sandbox's proxy otherwise holds for approval
- [hello-sbx.dockerfile](hello-sbx.dockerfile): installs `docker-sbx` on the `shell` base at build time and copies out the files of the packages it added, plus the instructions to `/opt/labspace/content`
- [set/hello-sbx-set.yaml](set/hello-sbx-set.yaml): the kit set, `shell` + the Labspace kit + this kit, published as `hello-sbx`

From a clone of the repository, run it from source with `sbx run shell --kit ./kit --kit ./examples/hello-sbx -p 8085:8085 --name hello-sbx`.
