//! Minimal config — only the fields the seeder actually needs.
//!
//! Mirrors the env-var surface that `merk` reads, so an existing
//! `.env.local` works for both. Defining our own struct keeps merk-seed
//! independent of merk.

use serde::Deserialize;
use surrealdb::engine::any::{Any, connect};
use surrealdb::Surreal;

#[derive(Clone, Debug, Deserialize)]
pub struct SeedConfig {
    #[serde(default = "default_db_url")]
    pub surrealdb_url: String,
    #[serde(default = "default_db_user")]
    pub surrealdb_user: String,
    #[serde(default = "default_db_pass")]
    pub surrealdb_pass: String,
    #[serde(default = "default_db_ns")]
    pub surrealdb_ns: String,
    #[serde(default = "default_db_db")]
    pub surrealdb_db: String,
    /// Master secret used to derive the AES-GCM key for TOTP secret
    /// encryption. Must match the running merk's `JWT_SECRET` so the
    /// seeded TOTP blobs decrypt at login time.
    #[serde(default = "default_jwt_secret")]
    pub jwt_secret: String,
}

fn default_db_url() -> String {
    "ws://127.0.0.1:8000".into()
}
fn default_db_user() -> String {
    "root".into()
}
fn default_db_pass() -> String {
    "root".into()
}
fn default_db_ns() -> String {
    "merk".into()
}
fn default_db_db() -> String {
    "merk".into()
}
fn default_jwt_secret() -> String {
    "super-secret-local-dev-key-change-me".into()
}

impl SeedConfig {
    /// Parse from the process environment via `envy`.
    pub fn from_env() -> Result<Self, envy::Error> {
        envy::from_env::<Self>()
    }

    /// Connect, sign in (when WebSocket + creds present), select ns/db.
    pub async fn connect(&self) -> Result<Surreal<Any>, surrealdb::Error> {
        let db = connect(&self.surrealdb_url).await?;
        if self.surrealdb_url.starts_with("ws") && !self.surrealdb_user.is_empty() {
            db.signin(surrealdb::opt::auth::Root {
                username: self.surrealdb_user.to_string(),
                password: self.surrealdb_pass.to_string(),
            })
            .await?;
        }
        db.use_ns(&self.surrealdb_ns)
            .use_db(&self.surrealdb_db)
            .await?;
        Ok(db)
    }
}
