use actix_web::{web, HttpRequest, HttpResponse};
use uuid::Uuid;
use validator::Validate;

use crate::api::middleware::auth::extract_claims;
use crate::errors::AppError;
use crate::models::ticket::{CreateTicketRequest, UpdateTicketRequest};
use crate::services::ticket_service::TicketService;

pub async fn list(
    svc: web::Data<TicketService>,
    req: HttpRequest,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let tickets = svc.list(user_id).await?;
    Ok(HttpResponse::Ok().json(tickets))
}

pub async fn get(
    svc: web::Data<TicketService>,
    req: HttpRequest,
    path: web::Path<Uuid>,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let ticket = svc.get(*path, user_id).await?;
    Ok(HttpResponse::Ok().json(ticket))
}

pub async fn create(
    svc: web::Data<TicketService>,
    req: HttpRequest,
    body: web::Json<CreateTicketRequest>,
) -> Result<HttpResponse, AppError> {
    body.validate().map_err(|e| AppError::BadRequest(e.to_string()))?;
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let ticket = svc.create(user_id, body.into_inner()).await?;
    Ok(HttpResponse::Created().json(ticket))
}

pub async fn update(
    svc: web::Data<TicketService>,
    path: web::Path<Uuid>,
    body: web::Json<UpdateTicketRequest>,
) -> Result<HttpResponse, AppError> {
    body.validate().map_err(|e| AppError::BadRequest(e.to_string()))?;
    let ticket = svc.update(*path, body.into_inner()).await?;
    Ok(HttpResponse::Ok().json(ticket))
}
