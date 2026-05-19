//! Reference-data bootstrap.
//!
//! Inserts the rows that used to live inside migration files:
//!   - the RBAC catalog (admin/editor/user roles, their permissions)
//!   - the AI provider catalog (Sonnet 4.6, Opus 4.7, GPT-5, Vertex embedding)
//!   - the singleton `org_setting:singleton` row
//!
//! Schema migrations are now pure DDL (per the plan agreed 2026-05-11);
//! this module owns the corresponding DML. Everything here is idempotent:
//! records use `UPSERT`, and the RBAC edge tables in `0002_rbac` carry
//! `(in, out) UNIQUE` indexes so repeat RELATEs are silent no-ops.

use surrealdb::Surreal;
use surrealdb::engine::any::Any;

use crate::SeedError;

/// (role-id, display name)
const ROLES: &[(&str, &str)] = &[
    ("admin", "Administrator"),
    ("editor", "Editor"),
    ("user", "Standard User"),
];

/// (permission-id, display name)
const PERMISSIONS: &[(&str, &str)] = &[
    // Original three from the early RBAC schema.
    ("manage_users", "Manage Users"),
    ("read_content", "Read Content"),
    ("write_content", "Write Content"),
    // Admin-pipeline gates used by /api/v1/admin/* + the admin GraphQL surface.
    ("admin_jobs", "admin:jobs"),
    ("admin_drafts", "admin:drafts"),
    ("admin_publish", "admin:publish"),
    ("admin_library", "admin:library"),
    ("admin_authors", "admin:authors"),
    ("admin_ai", "admin:ai"),
    ("admin_uploads", "admin:uploads"),
];

/// (role-id, permission-id)
const ROLE_PERMISSIONS: &[(&str, &str)] = &[
    // Basic roles.
    ("admin", "manage_users"),
    ("admin", "read_content"),
    ("admin", "write_content"),
    ("user", "read_content"),
    ("user", "write_content"),
    // Editor gets every admin-pipeline permission.
    ("editor", "admin_jobs"),
    ("editor", "admin_drafts"),
    ("editor", "admin_publish"),
    ("editor", "admin_library"),
    ("editor", "admin_authors"),
    ("editor", "admin_ai"),
    ("editor", "admin_uploads"),
    // Admin inherits everything the editor has plus future admin-only perms.
    ("admin", "admin_jobs"),
    ("admin", "admin_drafts"),
    ("admin", "admin_publish"),
    ("admin", "admin_library"),
    ("admin", "admin_authors"),
    ("admin", "admin_ai"),
    ("admin", "admin_uploads"),
];

struct AiModel {
    id: &'static str,
    provider: &'static str,
    name: &'static str,
    label: &'static str,
    note: &'static str,
    input_cost: f64,
    output_cost: f64,
}

const AI_MODELS: &[AiModel] = &[
    AiModel {
        id: "claude_sonnet_46",
        provider: "claude",
        name: "claude-sonnet-4-6",
        label: "Claude Sonnet 4.6",
        note: "Balanced quality/cost; default for chapter detection + summarization.",
        input_cost: 3.0,
        output_cost: 15.0,
    },
    AiModel {
        id: "claude_opus_47",
        provider: "claude",
        name: "claude-opus-4-7",
        label: "Claude Opus 4.7",
        note: "Highest quality for hard texts; ~5x cost of Sonnet.",
        input_cost: 15.0,
        output_cost: 75.0,
    },
    AiModel {
        id: "openai_gpt5",
        provider: "openai",
        name: "gpt-5",
        label: "OpenAI GPT-5",
        note: "Strong general-purpose alternative.",
        input_cost: 5.0,
        output_cost: 15.0,
    },
    AiModel {
        id: "embed_multilingual",
        provider: "google",
        name: "text-multilingual-embedding-002",
        label: "Vertex multilingual embedding",
        note: "1536-dim; default for chapter_chunk embeddings.",
        input_cost: 0.025,
        output_cost: 0.0,
    },
];

pub async fn run(db: &Surreal<Any>) -> Result<(), SeedError> {
    tracing::info!("bootstrapping reference data (roles, permissions, AI models)");

    for (id, name) in ROLES {
        db.query("UPSERT type::record('role', $id) MERGE { name: $name }")
            .bind(("id", id.to_string()))
            .bind(("name", name.to_string()))
            .await?
            .check()?;
    }

    for (id, name) in PERMISSIONS {
        db.query("UPSERT type::record('permission', $id) MERGE { name: $name }")
            .bind(("id", id.to_string()))
            .bind(("name", name.to_string()))
            .await?
            .check()?;
    }

    // Edges: UNIQUE on (in, out) means a second RELATE would error,
    // so guard with an existence check. Note `SELECT count() FROM x
    // WHERE …` returns `[]` (not `[{count: 0}]`) when nothing matches,
    // so we use `array::len(SELECT id …)` instead — that one returns 0
    // cleanly.
    for (role, perm) in ROLE_PERMISSIONS {
        db.query(
            "LET $r = type::record('role', $role); \
             LET $p = type::record('permission', $perm); \
             IF array::len(SELECT id FROM has_permission WHERE in = $r AND out = $p) = 0 { \
                 RELATE $r->has_permission->$p \
             };",
        )
        .bind(("role", role.to_string()))
        .bind(("perm", perm.to_string()))
        .await?
        .check()?;
    }

    for m in AI_MODELS {
        db.query(
            "UPSERT type::record('ai_model', $id) MERGE { \
                 provider: $provider, \
                 name: $name, \
                 label: $label, \
                 note: $note, \
                 input_cost_per_million: $input_cost, \
                 output_cost_per_million: $output_cost \
             }",
        )
        .bind(("id", m.id.to_string()))
        .bind(("provider", m.provider.to_string()))
        .bind(("name", m.name.to_string()))
        .bind(("label", m.label.to_string()))
        .bind(("note", m.note.to_string()))
        .bind(("input_cost", m.input_cost))
        .bind(("output_cost", m.output_cost))
        .await?
        .check()?;
    }

    db.query("UPSERT org_setting:singleton MERGE { monthly_budget_usd: 100.0 }")
        .await?
        .check()?;

    tracing::info!(
        roles = ROLES.len(),
        permissions = PERMISSIONS.len(),
        role_permission_edges = ROLE_PERMISSIONS.len(),
        ai_models = AI_MODELS.len(),
        "reference data bootstrapped"
    );

    Ok(())
}
