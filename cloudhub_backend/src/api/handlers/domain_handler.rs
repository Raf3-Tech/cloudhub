use actix_web::{web, HttpRequest, HttpResponse};
use uuid::Uuid;
use validator::Validate;

use crate::api::middleware::auth::extract_claims;
use crate::errors::AppError;
use crate::models::domain::{CreateDomainRequest, UpdateDomainRequest};
use crate::services::domain_service::DomainService;

pub async fn list(
    svc: web::Data<DomainService>,
    req: HttpRequest,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let domains = svc.list(user_id).await?;
    Ok(HttpResponse::Ok().json(domains))
}

pub async fn create(
    svc: web::Data<DomainService>,
    req: HttpRequest,
    body: web::Json<CreateDomainRequest>,
) -> Result<HttpResponse, AppError> {
    body.validate().map_err(|e| AppError::BadRequest(e.to_string()))?;
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let domain = svc.create(user_id, body.into_inner()).await?;
    Ok(HttpResponse::Created().json(domain))
}

pub async fn update(
    svc: web::Data<DomainService>,
    req: HttpRequest,
    path: web::Path<Uuid>,
    body: web::Json<UpdateDomainRequest>,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let domain = svc.update(*path, user_id, body.into_inner()).await?;
    Ok(HttpResponse::Ok().json(domain))
}

pub async fn delete(
    svc: web::Data<DomainService>,
    req: HttpRequest,
    path: web::Path<Uuid>,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    svc.delete(*path, user_id).await?;
    Ok(HttpResponse::NoContent().finish())
}
