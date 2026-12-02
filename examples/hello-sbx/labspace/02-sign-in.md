# Sign in

`sbx` needs a Docker account, the same as on your machine. Signing in from this sandbox is separate from your machine's sign-in: the sandbox can't see it.

```bash
sbx login
```

The command prints a link and a one-time code. Open the link in your web browser, check the code matches, and approve. The terminal then reports that you are signed in.

The kit allows the hosts this needs (`login.docker.com` and the Docker APIs) in the sandbox's network policy, so the sign-in isn't held for approval.

To sign in without a browser, for example in a script, pipe a personal access token instead:

```bash no-run-button
echo "$DOCKER_PAT" | sbx login --username <your Docker ID> --password-stdin
```

Check the sign-in:

```bash
sbx diagnose
```

The **Authentication** line under **CONNECTION** now names your account.
