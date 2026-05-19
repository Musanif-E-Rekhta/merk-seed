//! `merk-seed` CLI.
//!
//! Walks up from the cwd looking for `.env.local` (so a single
//! workspace-root file is shared with `merk`), then reads the same env
//! vars merk uses for its SurrealDB connection + JWT secret. Run from
//! anywhere with the env populated:
//!
//! ```bash
//! merk-seed --reset                  # wipe + re-seed (only when MERK_ENV=development)
//! merk-seed                          # idempotent re-seed
//! ```

use clap::Parser;
use merk_seed::{run, SeedConfig};
use tracing_subscriber::{EnvFilter, fmt::format::FmtSpan};

#[derive(Parser)]
#[command(name = "merk-seed", version, about = "Seed the Musanif dev database")]
struct Cli {
    /// Wipe data tables before seeding. Only allowed when MERK_ENV=development.
    #[arg(long)]
    reset: bool,
}

fn load_dotenv() {
    let mut dir = std::env::current_dir().ok();
    while let Some(d) = dir {
        let f = d.join(".env.local");
        if f.exists() {
            dotenvy::from_path(&f).ok();
            return;
        }
        dir = d.parent().map(std::path::Path::to_path_buf);
    }
}

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    load_dotenv();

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
