# A sandbox from a sandbox

## In the cloud

A cloud sandbox runs on Docker's infrastructure, not on this machine, so it works even without nested virtualization. Cloud sandboxes are billed to your account by size (2 CPUs and 4 GiB by default), so remove it when you are done.

Create a `shell` sandbox, without attaching to it:

```bash
sbx --cloud run --detach --name hello-cloud shell
```

List your cloud sandboxes, then run a command in the new one:

```bash
sbx --cloud ls
```

```bash
sbx --cloud exec hello-cloud uname -a
```

Remove it:

```bash
sbx --cloud rm hello-cloud
```

## Nested, on this machine

Only if `sbx diagnose` reported **Virtualization ✓** on the first page, which takes a Mac with Apple Silicon M3 or later and this sandbox created with `sbx run --nested`. Start a `shell` sandbox inside this one:

```bash
sbx run --detach --name nested shell
```

```bash
sbx ls
```

```bash
sbx exec nested uname -a
```

```bash
sbx rm -f nested
```

Without nested virtualization, `sbx run` fails here with the same `/dev/kvm` error as `sbx diagnose`.

## Done

`sbx` works inside a sandbox: it signs in, and it starts sandboxes in the cloud, or nested when the machine allows it. When you remove this lab's sandbox (`sbx rm` on your machine), its sign-in goes with it.
