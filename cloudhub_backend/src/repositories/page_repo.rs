use sqlx::PgPool;
use uuid::Uuid;
use anyhow::Result;
use crate::models::page::{Page, CreatePageRequest, UpdatePageRequest};

pub struct PageRepository {
    pool: PgPool,
}

impl PageRepository {
    pub fn new(pool: PgPool) -> Self {
        Self { pool }
    }

    pub async fn find_all(&self, user_id: Uuid) -> Result<Vec<Page>> {
        let pages = sqlx::query_as::<_, Page>(
            "SELECT p.id, p.website_id, p.title, p.slug, p.content, p.published, p.created_at, p.updated_at
             FROM pages p
             JOIN websites w ON p.website_id = w.id
             WHERE w.user_id = $1
             ORDER BY p.created_at DESC"
        )
        .bind(user_id)
        .fetch_all(&self.pool)
        .await?;
        Ok(pages)
    }

    pub async fn find_by_id(&self, id: Uuid) -> Result<Option<Page>> {
        let page = sqlx::query_as::<_, Page>(
            "SELECT id, website_id, title, slug, content, published, created_at, updated_at
             FROM pages WHERE id = $1"
        )
        .bind(id)
        .fetch_optional(&self.pool)
        .await?;
        Ok(page)
    }

    pub async fn create(&self, req: &CreatePageRequest) -> Result<Page> {
        let page = sqlx::query_as::<_, Page>(
            "INSERT INTO pages (id, website_id, title, slug, content, published, created_at, updated_at)
             VALUES ($1, $2, $3, $4, $5, $6, NOW(), NOW())
             RETURNING id, website_id, title, slug, content, published, created_at, updated_at"
        )
        .bind(Uuid::new_v4())
        .bind(req.website_id)
        .bind(&req.title)
        .bind(&req.slug)
        .bind(&req.content)
        .bind(req.published.unwrap_or(false))
        .fetch_one(&self.pool)
        .await?;
        Ok(page)
    }

    pub async fn update(&self, id: Uuid, req: &UpdatePageRequest) -> Result<Option<Page>> {
        let page = sqlx::query_as::<_, Page>(
            "UPDATE pages SET
               title = COALESCE($1, title),
               content = COALESCE($2, content),
               published = COALESCE($3, published),
               updated_at = NOW()
             WHERE id = $4
             RETURNING id, website_id, title, slug, content, published, created_at, updated_at"
        )
        .bind(&req.title)
        .bind(&req.content)
        .bind(req.published)
        .bind(id)
        .fetch_optional(&self.pool)
        .await?;
        Ok(page)
    }

    pub async fn delete(&self, id: Uuid) -> Result<bool> {
        let result = sqlx::query("DELETE FROM pages WHERE id = $1")
            .bind(id)
            .execute(&self.pool)
            .await?;
        Ok(result.rows_affected() > 0)
    }
}
