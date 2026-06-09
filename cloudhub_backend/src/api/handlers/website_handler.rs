use actix_web::{web, HttpRequest, HttpResponse};
use uuid::Uuid;
use validator::Validate;

use crate::api::middleware::auth::extract_claims;
use crate::errors::AppError;
use crate::models::website::{CreateWebsiteRequest, UpdateWebsiteRequest};
use crate::services::website_service::WebsiteService;

pub async fn list(
    svc: web::Data<WebsiteService>,
    req: HttpRequest,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let websites = svc.list(user_id).await?;
    Ok(HttpResponse::Ok().json(websites))
}

pub async fn get(
    svc: web::Data<WebsiteService>,
    req: HttpRequest,
    path: web::Path<Uuid>,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let website = svc.get(*path, user_id).await?;
    Ok(HttpResponse::Ok().json(website))
}

pub async fn create(
    svc: web::Data<WebsiteService>,
    req: HttpRequest,
    body: web::Json<CreateWebsiteRequest>,
) -> Result<HttpResponse, AppError> {
    body.validate().map_err(|e| AppError::BadRequest(e.to_string()))?;
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let website = svc.create(user_id, body.into_inner()).await?;
    Ok(HttpResponse::Created().json(website))
}

pub async fn update(
    svc: web::Data<WebsiteService>,
    req: HttpRequest,
    path: web::Path<Uuid>,
    body: web::Json<UpdateWebsiteRequest>,
) -> Result<HttpResponse, AppError> {
    body.validate().map_err(|e| AppError::BadRequest(e.to_string()))?;
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let website = svc.update(*path, user_id, body.into_inner()).await?;
    Ok(HttpResponse::Ok().json(website))
}

pub async fn delete(
    svc: web::Data<WebsiteService>,
    req: HttpRequest,
    path: web::Path<Uuid>,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    svc.delete(*path, user_id).await?;
    Ok(HttpResponse::NoContent().finish())
}
