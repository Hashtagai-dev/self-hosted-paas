# env-vars module

**Owns:** `env_vars`.

- **Encryption:** AES-256-GCM with the master key from the environment/KMS; a random nonce per value.
- **Resolution at deploy:** environment-level, then app-level (the app wins); the snapshot hash stored on the deployment.
- **Masking:** the deploy and log services get the set of the secret values and replace them with `••••` in every streamed line.
