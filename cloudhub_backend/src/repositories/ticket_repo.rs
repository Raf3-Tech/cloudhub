use sqlx::PgPool;
use uuid::Uuid;
use anyhow::Result;
use crate::models::ticket::{Ticket, CreateTicketRequest, UpdateTicketRequest};

pub struct TicketRepository {
    pool: PgPool,
}

impl TicketRepository {
    pub fn new(pool: PgPool) -> Self {
        Self { pool }
    }

    pub async fn find_all_by_user(&self, user_id: Uuid) -> Result<Vec<Ticket>> {
        let tickets = sqlx::query_as::<_, Ticket>(
            "SELECT id, user_id, subject, description, status, priority, created_at, updated_at
             FROM tickets WHERE user_id = $1 ORDER BY created_at DESC"
        )
        .bind(user_id)
        .fetch_all(&self.pool)
        .await?;
        Ok(tickets)
    }

    pub async fn find_by_id(&self, id: Uuid) -> Result<Option<Ticket>> {
        let ticket = sqlx::query_as::<_, Ticket>(
            "SELECT id, user_id, subject, description, status, priority, created_at, updated_at
             FROM tickets WHERE id = $1"
        )
        .bind(id)
        .fetch_optional(&self.pool)
        .await?;
        Ok(ticket)
    }

    pub async fn create(&self, user_id: Uuid, req: &CreateTicketRequest) -> Result<Ticket> {
        let ticket = sqlx::query_as::<_, Ticket>(
            "INSERT INTO tickets (id, user_id, subject, description, status, priority, created_at, updated_at)
             VALUES ($1, $2, $3, $4, 'open', $5, NOW(), NOW())
             RETURNING id, user_id, subject, description, status, priority, created_at, updated_at"
        )
        .bind(Uuid::new_v4())
        .bind(user_id)
        .bind(&req.subject)
        .bind(&req.description)
        .bind(req.priority.as_deref().unwrap_or("medium"))
        .fetch_one(&self.pool)
        .await?;
        Ok(ticket)
    }

    pub async fn update(&self, id: Uuid, req: &UpdateTicketRequest) -> Result<Option<Ticket>> {
        let ticket = sqlx::query_as::<_, Ticket>(
            "UPDATE tickets SET
               subject = COALESCE($1, subject),
               status = COALESCE($2, status),
               priority = COALESCE($3, priority),
               updated_at = NOW()
             WHERE id = $4
             RETURNING id, user_id, subject, description, status, priority, created_at, updated_at"
        )
        .bind(&req.subject)
        .bind(&req.status)
        .bind(&req.priority)
        .bind(id)
        .fetch_optional(&self.pool)
        .await?;
        Ok(ticket)
    }

    pub async fn count_open(&self) -> Result<i64> {
        let count: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM tickets WHERE status = 'open'")
            .fetch_one(&self.pool)
            .await?;
        Ok(count)
    }
}
