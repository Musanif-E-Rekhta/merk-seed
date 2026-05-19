# merk-seed

Development seed runner for Musanif: connects to SurrealDB, runs migrations to head, populates 7 personas with real Argon2id hashes + AES-GCM-encrypted TOTP secrets, then applies static catalogue and Sarab pipeline fixtures.

## Usage

```bash
# CLI — reads .env.local + env vars
cargo run --bin merk-seed -- --reset

# Library — embed in your own tooling
use merk_seed::{run, SeedConfig};
let config = SeedConfig::from_env()?;
run(config, /* reset = */ true).await?;
```

Refuses to wipe unless `MERK_ENV=development`.

## Personas (all passwords: `Password!23`)

| Username | Role | Plan | 2FA | Activity |
|---|---|---|---|---|
| `aaliya_admin` | admin | patron | on | full RBAC |
| `bilal_editor` | editor | patron | on | `admin:jobs` only |
| `fatima_patron` | reader | patron | on | high engagement |
| `hassan_free` | reader | free | off | casual |
| `mariam_lapsed` | reader | free | off | soft-deactivated |
| `omar_unverified` | reader | free | off | new signup, unverified |
| `zainab_power` | reader | patron | on | power user |

## Env vars

Same as `merk` reads:

```
SURREALDB_URL=ws://127.0.0.1:8000
SURREALDB_USER=root
SURREALDB_PASS=root
SURREALDB_NS=merk
SURREALDB_DB=merk
JWT_SECRET=...               # must match merk's so TOTP blobs decrypt at login
```

## License

CC0-1.0
