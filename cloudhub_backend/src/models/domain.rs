use chrono::{DateTime, NaiveDate, Utc};
use serde::{Deserialize, Serialize};
use uuid::Uuid;
use validator::Validate;

#[derive(Debug, Serialize, Deserialize, sqlx::FromRow, Clone)]
pub struct Domain {
    pub id: Uuid,
    pub user_id: Uuid,
    pub name: String,
    pub expiration_date: NaiveDate,
    pub dns_status: String,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize, Validate)]
pub struct CreateDomainRequest {
    #[validate(length(min = 1, max = 253))]
    pub name: String,
    pub expiration_date: NaiveDate,
    pub dns_status: Option<String>,
}

#[derive(Debug, Deserialize, Validate)]
pub struct UpdateDomainRequest {
    pub expiration_date: Option<NaiveDate>,
    pub dns_status: Option<String>,
}
