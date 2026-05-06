//! `merk-seed` CLI.
//!
//! Loads `.env.local` from the cwd if present, then reads the same env
//! vars merk uses for its SurrealDB connection + JWT secret. Run from
//! anywhere with the env populated:
//!
//! ```bash
//! merk-seed --reset                  # wipe + re-seed (only when MERK_ENV=local)
//! merk-seed                          # idempotent re-seed
//! ```

use clap::Parser;
use merk_seed::{run, SeedConfig};
use tracing_subscriber::{EnvFilter, fmt::format::FmtSpan};

#[derive(Parser)]
#[command(name = "merk-seed", version, about = "Seed the Musanif dev database")]
struct Cli {
    /// Wipe data tables before seeding. Only allowed when MERK_ENV=local.
    #[arg(long)]
    reset: bool,
}

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    dotenvy::from_filename(".env.local").ok();

    tracing_subscriber::fmt()
        .with_env_filter(
            EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| EnvFilter::new("merk_seed=info,info")),
        )
        .with_span_events(FmtSpan::CLOSE)
        .init();

    let cli = Cli::parse();
    let config = SeedConfig::from_env()?;
    run(config, cli.reset).await?;
    Ok(())
}
