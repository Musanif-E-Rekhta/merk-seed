//! Musanif development seed runner.
//!
//! Runs `merk-migrations` to head, then seeds 7 personas (Argon2id-hashed
//! passwords + AES-GCM-encrypted TOTP secrets via `merk-auth`/`merk-totp`),
//! then applies the static `content.surql` fixture (the merged content +
//! pipeline seed — previously split into two files that duplicated each
//! other and silently fought over the same record IDs).
//!
//! Library API: call [`run`] with a [`SeedConfig`] you've built however
//! you like. The `merk-seed` binary parses one from the environment;
//! callers in tests can construct it directly.
//!
//! Refuses to wipe unless `MERK_ENV=development`, protecting prod from
//! accidental `--reset`.

pub mod config;
mod bootstrap;
mod personas;

use rust_embed::RustEmbed;
use thiserror::Error;

pub use config::SeedConfig;

#[derive(RustEmbed)]
#[folder = "seeds/"]
struct SeedFiles;

#[derive(Debug, Error)]
pub enum SeedError {
    #[error("refusing to --reset with MERK_ENV={env}; only `development` may reset")]
    ResetNotAllowed { env: String },
    #[error("surrealdb: {0}")]
    Surreal(#[from] surrealdb::Error),
    #[error("migrations: {0}")]
    Migrations(#[from] merk_migrations::MigrationError),
    #[error("totp: {0}")]
    Totp(#[from] merk_totp::TotpError),
    #[error("io: {0}")]
    Io(#[from] std::io::Error),
    #[error("seed file missing: {0}")]
    SeedFileMissing(String),
    #[error("seed file not utf-8: {0}")]
    SeedFileNotUtf8(String),
}

/// Run the full seed: connect → migrate → personas → content → pipeline.
pub async fn run(config: SeedConfig, reset: bool) -> Result<(), SeedError> {
    let env = std::env::var("MERK_ENV").unwrap_or_else(|_| "development".into());
    if reset && env != "development" {
        return Err(SeedError::ResetNotAllowed { env });
    }

    tracing::info!("connecting to SurrealDB at {}", config.surrealdb_url);
    let db = config.connect().await?;

    if reset {
        tracing::warn!("--reset: dropping every table and re-applying migrations");
        // Migrator::fresh drops every table, clears _migrations, and re-runs
        // every up file. This is stricter than the old "REMOVE TABLE per
        // name in WIPE_TABLES" loop, which couldn't recreate the schema
        // afterwards because Migrator::up only applies migrations whose
        // _migrations row is missing.
        merk_migrations::Migrator::fresh(&db).await?;
    } else {
        tracing::info!("running migrations to head");
        merk_migrations::Migrator::up(&db, None).await?;
    }

    // Reference data (roles, permissions, AI catalog, org_setting:singleton)
    // used to live inside migrations 0002/0009/0015; now it lives here so
    // schema migrations are pure DDL.
    bootstrap::run(&db).await?;

    personas::seed(&db, &config).await?;

    let name = "content.surql";
    match SeedFiles::get(name) {
        Some(file) => {
            let sql = std::str::from_utf8(file.data.as_ref())
                .map_err(|_| SeedError::SeedFileNotUtf8(name.to_string()))?;
            tracing::info!(seed = name, "applying");
            // .check() surfaces per-statement errors that would otherwise
            // be hidden inside the Response — the old code swallowed them
            // and that's how schema mismatches (chapter.n vs .number, the
            // 'anthropic' ai_provider, etc.) were able to live for so long.
            db.query(sql).await?.check()?;
        }
        None => tracing::warn!(seed = name, "missing — skipping"),
    }

    println!();
    println!("Seed complete. All passwords: Password!23");
    println!("  aaliya_admin     — admin role, 2FA on");
    println!("  bilal_editor     — editor role, 2FA on");
    println!("  fatima_patron    — reader, patron, 2FA on, high engagement");
    println!("  hassan_free      — reader, free tier");
    println!("  mariam_lapsed    — reader, soft-deactivated");
    println!("  omar_unverified  — reader, unverified email");
    println!("  zainab_power     — reader, patron, 2FA on, power user");
    Ok(())
}

