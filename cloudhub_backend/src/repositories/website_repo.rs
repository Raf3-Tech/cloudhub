use sqlx::PgPool;
use uuid::Uuid;
use anyhow::Result;
use crate::models::website::{Website, CreateWebsiteRequest, UpdateWebsiteRequest};

pub struct WebsiteRepository {
    pool: PgPool,
}

impl WebsiteRepository {
    pub fn new(pool: PgPool) -> Self {
        Self { pool }
    }

    pub async fn find_all_by_user(&self, user_id: Uuid) -> Result<Vec<Website>> {
        let websites = sqlx::query_as::<_, Website>(
            "SELECT id, user_id, name, domain, status, ssl_enabled, created_at, updated_at
             FROM websites WHERE user_id = $1 ORDER BY created_at DESC"
        )
        .bind(user_id)
        .fetch_all(&self.pool)
        .await?;
        Ok(websites)
    }

    pub async fn find_by_id(&self, id: Uuid) -> Result<Option<Website>> {
        let website = sqlx::query_as::<_, Website>(
            "SELECT id, user_id, name, domain, status, ssl_enabled, created_at, updated_at
             FROM websites WHERE id = $1"
        )
        .bind(id)
        .fetch_optional(&self.pool)
        .await?;
        Ok(website)
    }

    pub async fn create(&self, user_id: Uuid, req: &CreateWebsiteRequest) -> Result<Website> {
        let website = sqlx::query_as::<_, Website>(
            "INSERT INTO websites (id, user_id, name, domain, status, ssl_enabled, created_at, updated_at)
             VALUES ($1, $2, $3, $4, 'active', $5, NOW(), NOW())
             RETURNING id, user_id, name, domain, status, ssl_enabled, created_at, updated_at"
        )
        .bind(Uuid::new_v4())
        .bind(user_id)
        .bind(&req.name)
        .bind(&req.domain)
        .bind(req.ssl_enabled.unwrap_or(false))
        .fetch_one(&self.pool)
        .await?;
        Ok(website)
    }

    pub async fn update(&self, id: Uuid, user_id: Uuid, req: &UpdateWebsiteRequest) -> Result<Option<Website>> {
        let website = sqlx::query_as::<_, Website>(
            "UPDATE websites SET
               name = COALESCE($1, name),
               domain = COALESCE($2, domain),
               status = COALESCE($3, status),
               ssl_enabled = COALESCE($4, ssl_enabled),
               updated_at = NOW()
             WHERE id = $5 AND user_id = $6
             RETURNING id, user_id, name, domain, status, ssl_enabled, created_at, updated_at"
        )
        .bind(&req.name)
        .bind(&req.domain)
        .bind(&req.status)
        .bind(req.ssl_enabled)
        .bind(id)
        .bind(user_id)
        .fetch_optional(&self.pool)
        .await?;
        Ok(website)
    }

    pub async fn delete(&self, id: Uuid, user_id: Uuid) -> Result<bool> {
        let result = sqlx::query("DELETE FROM websites WHERE id = $1 AND user_id = $2")
            .bind(id)
            .bind(user_id)
            .execute(&self.pool)
            .await?;
        Ok(result.rows_affected() > 0)
    }

    pub async fn count_all(&self) -> Result<i64> {
        let count: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM websites")
            .fetch_one(&self.pool)
            .await?;
        Ok(count)
    }

    pub async fn count_active(&self) -> Result<i64> {
        let count: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM websites WHERE status = 'active'")
            .fetch_one(&self.pool)
            .await?;
        Ok(count)
    }
}
