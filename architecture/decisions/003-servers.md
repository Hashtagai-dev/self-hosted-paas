# 003: Talking to servers

**Status:** accepted

- **SSH mode** (default):
  - the platform stores a key pair per server (the private key encrypted);
  - `ssh2` connections pooled per server;
  - every operation is a typed function that builds a command from validated parameters
    (quoted with a safe shell-quoting helper; never string-concatenated user input);
  - the outputs streamed.
- **Agent mode** (optional, for servers behind NAT or with no SSH):
  - a small Go binary installed on the server;
  - connects outbound to the control plane over WebSocket with mTLS;
  - exposes the same typed operations via the local Docker API;
  - streams the metrics and logs.
- **Validation and install:**
  1. Connect.
  2. Check the OS, the architecture, the disk, the ports 80/443 free.
  3. Install Docker (the official script pinned to a version) + create the network `paas`.
  4. Run Traefik with the ACME config.
  5. Mark `ready`.
  Re-runnable.
- **Health:**
  - every minute: reachable, Docker up, disk < 85 %, memory, Traefik up;
  - `unreachable` after 3 failures → alert.
- **Multi-server:** Docker Swarm (manager = the first server) for the replicas across nodes;
  the apps pinned to servers otherwise.
