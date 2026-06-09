use sqlx::PgPool;
use uuid::Uuid;
use anyhow::Result;
use crate::models::domain::{Domain, CreateDomainRequest, UpdateDomainRequest};

pub struct DomainRepository {
    pool: PgPool,
}

impl DomainRepository {
    pub fn new(pool: PgPool) -> Self {
        Self { pool }
    }

    pub async fn find_all_by_user(&self, user_id: Uuid) -> Result<Vec<Domain>> {
        let domains = sqlx::query_as::<_, Domain>(
            "SELECT id, user_id, name, expiration_date, dns_status, created_at, updated_at
             FROM domains WHERE user_id = $1 ORDER BY created_at DESC"
        )
        .bind(user_id)
        .fetch_all(&self.pool)
        .await?;
        Ok(domains)
    }

    pub async fn create(&self, user_id: Uuid, req: &CreateDomainRequest) -> Result<Domain> {
        let domain = sqlx::query_as::<_, Domain>(
            "INSERT INTO domains (id, user_id, name, expiration_date, dns_status, created_at, updated_at)
             VALUES ($1, $2, $3, $4, $5, NOW(), NOW())
             RETURNING id, user_id, name, expiration_date, dns_status, created_at, updated_at"
        )
        .bind(Uuid::new_v4())
        .bind(user_id)
        .bind(&req.name)
        .bind(req.expiration_date)
        .bind(req.dns_status.as_deref().unwrap_or("pending"))
        .fetch_one(&self.pool)
        .await?;
        Ok(domain)
    }

    pub async fn update(&self, id: Uuid, user_id: Uuid, req: &UpdateDomainRequest) -> Result<Option<Domain>> {
        let domain = sqlx::query_as::<_, Domain>(
            "UPDATE domains SET
               expiration_date = COALESCE($1, expiration_date),
               dns_status = COALESCE($2, dns_status),
               updated_at = NOW()
             WHERE id = $3 AND user_id = $4
             RETURNING id, user_id, name, expiration_date, dns_status, created_at, updated_at"
        )
        .bind(req.expiration_date)
        .bind(&req.dns_status)
        .bind(id)
        .bind(user_id)
        .fetch_optional(&self.pool)
        .await?;
        Ok(domain)
    }

    pub async fn delete(&self, id: Uuid, user_id: Uuid) -> Result<bool> {
        let result = sqlx::query("DELETE FROM domains WHERE id = $1 AND user_id = $2")
            .bind(id)
            .bind(user_id)
            .execute(&self.pool)
            .await?;
        Ok(result.rows_affected() > 0)
    }

    pub async fn count_all(&self) -> Result<i64> {
        let count: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM domains")
            .fetch_one(&self.pool)
            .await?;
        Ok(count)
    }
}
