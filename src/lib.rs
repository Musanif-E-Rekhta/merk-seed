//! Musanif development seed runner.
//!
//! Runs `merk-migrations` to head, then seeds 7 personas (Argon2id-hashed
//! passwords + AES-GCM-encrypted TOTP secrets via `merk-auth`/`merk-totp`),
//! then applies static `content.surql` and `pipeline.surql` fixtures.
//!
//! Library API: call [`run`] with a [`SeedConfig`] you've built however
//! you like. The `merk-seed` binary parses one from the environment;
//! callers in tests can construct it directly.
//!
//! Refuses to wipe in non-`local` environments unless `MERK_ENV=local`,
//! protecting prod from accidental `--reset`.

pub mod config;
mod personas;

use rust_embed::RustEmbed;
use thiserror::Error;

pub use config::SeedConfig;

#[derive(RustEmbed)]
#[folder = "seeds/"]
struct SeedFiles;

#[derive(Debug, Error)]
pub enum SeedError {
    #[error("refusing to --reset with MERK_ENV={env}; only `local` may reset")]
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
    let env = std::env::var("MERK_ENV").unwrap_or_else(|_| "local".into());
    if reset && env != "local" {
        return Err(SeedError::ResetNotAllowed { env });
    }

    tracing::info!("connecting to SurrealDB at {}", config.surrealdb_url);
    let db = config.connect().await?;

    if reset {
        tracing::warn!("--reset: wiping data tables");
        for table in WIPE_TABLES {
            let _ = db.query(format!("REMOVE TABLE IF EXISTS {table};")).await;
        }
    }

    tracing::info!("running migrations to head");
    merk_migrations::Migrator::up(&db, None).await?;

    personas::seed(&db, &config).await?;

    for name in ["content.surql", "pipeline.surql"] {
        match SeedFiles::get(name) {
            Some(file) => {
                let sql = std::str::from_utf8(file.data.as_ref())
                    .map_err(|_| SeedError::SeedFileNotUtf8(name.to_string()))?;
                tracing::info!(seed = name, "applying");
                db.query(sql).await?;
            }
            None => tracing::warn!(seed = name, "missing — skipping"),
        }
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

const WIPE_TABLES: &[&str] = &[
    "reading_session",
    "bookmark",
    "highlight",
    "comment",
    "comment_vote",
    "book_review",
    "book_review_vote",
    "chapter_review",
    "chapter_review_vote",
    "review_flag",
    "word_translation",
    "translation_vote",
    "collection_book",
    "collection",
    "follows",
    "assigned_role",
    "profile",
    "user",
    "chapter",
    "book",
    "author",
    "publisher",
    "category",
    "tag",
    "ingestion_job",
    "uploaded_asset",
    "pipeline_step",
    "job_log_entry",
    "chapter_draft",
    "pdf_page",
    "cover_variant",
    "ai_model",
];
