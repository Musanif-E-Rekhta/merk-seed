//! Seven persona records covering every meaningful axis:
//!   role × plan tier × 2FA × verification × activity profile.
//!
//! Hashes are computed at seed time so Argon2id salts are real and TOTP
//! blobs are encrypted with the configured master secret. Recovery codes
//! for 2FA-enabled personas are deterministic strings (in real signups
//! they're random; here we want them reproducible for tests).

use crate::config::SeedConfig;
use crate::SeedError;
use surrealdb::engine::any::Any;
use surrealdb::Surreal;

const PASSWORD: &str = "Password!23";

/// One persona to seed. `role` is null for plain readers.
struct Persona {
    id: &'static str,
    username: &'static str,
    email: &'static str,
    plan_tier: &'static str,
    is_active: bool,
    is_verified: bool,
    role: Option<&'static str>,
    enable_2fa: bool,
}

const PERSONAS: &[Persona] = &[
    Persona {
        id: "aaliya_admin",
        username: "aaliya_admin",
        email: "aaliya@musanif.test",
        plan_tier: "patron",
        is_active: true,
        is_verified: true,
        role: Some("admin"),
        enable_2fa: true,
    },
    Persona {
        id: "bilal_editor",
        username: "bilal_editor",
        email: "bilal@musanif.test",
        plan_tier: "patron",
        is_active: true,
        is_verified: true,
        role: Some("editor"),
        enable_2fa: true,
    },
    Persona {
        id: "fatima_patron",
        username: "fatima_patron",
        email: "fatima@musanif.test",
        plan_tier: "patron",
        is_active: true,
        is_verified: true,
        role: None,
        enable_2fa: true,
    },
    Persona {
        id: "hassan_free",
        username: "hassan_free",
        email: "hassan@musanif.test",
        plan_tier: "free",
        is_active: true,
        is_verified: true,
        role: None,
        enable_2fa: false,
    },
    Persona {
        id: "mariam_lapsed",
        username: "mariam_lapsed",
        email: "mariam@musanif.test",
        plan_tier: "free",
        is_active: false, // soft-deactivated
        is_verified: true,
        role: None,
        enable_2fa: false,
    },
    Persona {
        id: "omar_unverified",
        username: "omar_unverified",
        email: "omar@musanif.test",
        plan_tier: "free",
        is_active: true,
        is_verified: false, // never confirmed email
        role: None,
        enable_2fa: false,
    },
    Persona {
        id: "zainab_power",
        username: "zainab_power",
        email: "zainab@musanif.test",
        plan_tier: "patron",
        is_active: true,
        is_verified: true,
        role: None,
        enable_2fa: true,
    },
];

pub async fn seed(db: &Surreal<Any>, config: &SeedConfig) -> Result<(), SeedError> {
    let password_hash = merk_auth::hash_password(PASSWORD);

    for p in PERSONAS {
        let (totp_secret_enc, totp_recovery_codes, totp_enabled_at): (
            Option<String>,
            Option<Vec<String>>,
            Option<chrono::DateTime<chrono::Utc>>,
        ) = if p.enable_2fa {
            let secret = merk_totp::generate_secret();
            let enc = merk_totp::encrypt_secret(&secret, &config.jwt_secret)?;
            // Deterministic recovery code set for reproducibility — in
            // production these are random per signup.
            let codes: Vec<String> = (1..=10)
                .map(|i| format!("AAAAA-{:0>5}", i))
                .map(|c| merk_totp::hash_recovery_code(&c))
                .collect();
            (Some(enc), Some(codes), Some(chrono::Utc::now()))
        } else {
            (None, None, None)
        };

        db.query(
            "CREATE type::record('user', $id) SET \
             username = $username, \
             email = $email, \
             password_hash = $password_hash, \
             plan_tier = $plan_tier, \
             is_active = $is_active, \
             is_verified = $is_verified, \
             totp_secret_enc = $totp_secret_enc, \
             totp_recovery_codes = $totp_recovery_codes, \
             totp_enabled_at = $totp_enabled_at, \
             created_at = time::now(), \
             updated_at = time::now();",
        )
        .bind(("id", p.id.to_string()))
        .bind(("username", p.username.to_string()))
        .bind(("email", p.email.to_string()))
        .bind(("password_hash", password_hash.clone()))
        .bind(("plan_tier", p.plan_tier.to_string()))
        .bind(("is_active", p.is_active))
        .bind(("is_verified", p.is_verified))
        .bind(("totp_secret_enc", totp_secret_enc))
        .bind(("totp_recovery_codes", totp_recovery_codes))
        .bind(("totp_enabled_at", totp_enabled_at))
        .await?;

        // Attach role if any. Roles + permissions land in migration 0002 +
        // 0009 so we just RELATE assigned_role here.
        if let Some(role) = p.role {
            db.query(
                "RELATE (type::record('user', $u))->assigned_role->(type::record('role', $r));",
            )
            .bind(("u", p.id.to_string()))
            .bind(("r", role.to_string()))
            .await?;
        }

        tracing::info!(persona = p.id, "seeded");
    }

    Ok(())
}
